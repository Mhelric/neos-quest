"""pixkit: shared helpers for Neo's Quest pixel-art build scripts.

Import from any build script:
    import sys; sys.path.insert(0, str(ROOT / ".claude" / "skills" / "pixel-art"))
    from pixkit import *

Everything is deterministic (no unseeded randomness), palette-locked and
grid-exact. It matches the conventions of Antigravity's art_raw/scripts/build_*.py.
"""
from __future__ import annotations

import json
import statistics
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
PAL_PATH = ROOT / "assets" / "palette" / "neos_quest_16px.hex"
PREV_DIR = ROOT / "art_raw" / "previews"
CAND_DIR = ROOT / "art_raw" / "candidates"
CLEAR = (0, 0, 0, 0)
OUTLINE = "1b1926"          # characters / props only; never on ground tiles

PAL_HEX = [l.strip().lower().lstrip("#") for l in PAL_PATH.read_text(encoding="utf-8").splitlines() if l.strip()]
PAL_SET = {(int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)) for h in PAL_HEX}


# --------------------------------------------------------------------- colour
def C(hx: str) -> tuple[int, int, int, int]:
    """Palette colour by hex. Asserts it is in the master palette."""
    hx = hx.lstrip("#").lower()
    col = (int(hx[0:2], 16), int(hx[2:4], 16), int(hx[4:6], 16))
    assert col in PAL_SET, f"#{hx} is not in {PAL_PATH.name}"
    return (*col, 255)


def snap(rgb) -> tuple[int, int, int, int]:
    """Nearest master-palette colour (for converting a sketch)."""
    r, g, b = rgb[:3]
    best = min(PAL_SET, key=lambda c: (c[0] - r) ** 2 * 3 + (c[1] - g) ** 2 * 4 + (c[2] - b) ** 2 * 2)
    return (*best, 255)


def ramp_info():
    """Print the palette sorted by luminance (helps pick 3-tone ramps)."""
    for h in sorted(PAL_HEX, key=lambda h: int(h[0:2], 16) * 299 + int(h[2:4], 16) * 587 + int(h[4:6], 16) * 114):
        print("#" + h)


# --------------------------------------------------------------------- drawing
def canvas(w: int, h: int, fill=CLEAR) -> Image.Image:
    return Image.new("RGBA", (w, h), fill)


def paint_rows(img: Image.Image, rows: list[str], cmap: dict, ox: int = 0, oy: int = 0) -> None:
    """Paint an ASCII pixel map. '.' and ' ' are skipped (transparent / untouched)."""
    px = img.load()
    for j, row in enumerate(rows):
        for i, ch in enumerate(row):
            if ch in ". ":
                continue
            x, y = ox + i, oy + j
            if 0 <= x < img.width and 0 <= y < img.height:
                px[x, y] = cmap[ch]


def rect(img, x0, y0, x1, y1, col):
    """Filled rect, inclusive corners."""
    ImageDraw.Draw(img).rectangle([x0, y0, x1, y1], fill=col)


def hline(img, x0, x1, y, col):
    rect(img, x0, y, x1, y, col)


def vline(img, x, y0, y1, col):
    rect(img, x, y0, x, y1, col)


def outline(img: Image.Image, col, selout: dict | None = None) -> Image.Image:
    """Add a 1 px 4-connected outline around opaque pixels.

    selout: {"on": {(r, g, b), ...}, "col": C("...")}. Outline pixels that sit
    above or left of the sprite and border a pixel whose RGB is in selout["on"]
    get selout["col"] instead (lit-edge sel-out, reboot plan 11.2).
    """
    a = np.array(img); al = a[..., 3] > 0; H, W = al.shape
    out = a.copy()
    for y in range(H):
        for x in range(W):
            if al[y, x]:
                continue
            nb = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + dx < W and 0 <= y + dy < H and al[y + dy, x + dx]]
            if not nb:
                continue
            c = col
            if selout:
                lit = [(nx, ny) for nx, ny in nb if nx > x or ny > y]  # we are above/left of it
                if lit and any(tuple(a[ny, nx][:3]) in selout["on"] for nx, ny in lit):
                    c = selout["col"]
            out[y, x] = c
    return Image.fromarray(out)


def mirror(img: Image.Image) -> Image.Image:
    return img.transpose(Image.FLIP_LEFT_RIGHT)


def scroll(img: Image.Image, dx: int = 0, dy: int = 0) -> Image.Image:
    """Wrap-around scroll: the basis of seamless animated tiles (water, falls)."""
    return Image.fromarray(np.roll(np.roll(np.array(img), dy, axis=0), dx, axis=1))


def strip(frames: list[Image.Image]) -> Image.Image:
    w, h = frames[0].size
    s = canvas(w * len(frames), h)
    for i, f in enumerate(frames):
        s.alpha_composite(f, (i * w, 0))
    return s


def cells(sheet: Image.Image, cw: int, ch: int) -> list[Image.Image]:
    return [sheet.crop((x, y, x + cw, y + ch)) for y in range(0, sheet.height, ch) for x in range(0, sheet.width, cw)]


# --------------------------------------------------------------------- QA
def qa(img: Image.Image, name: str, *, cell: int | None = None, ground: bool = False,
       max_colours: int | None = None, max_per_cell: int | None = None) -> dict:
    """Print and return QA numbers. Raises AssertionError on hard failures."""
    a = np.array(img.convert("RGBA")); op = a[..., 3] > 0
    semi = int(((a[..., 3] > 0) & (a[..., 3] < 255)).sum())
    cols = {tuple(c) for c in a[op][:, :3]}
    off = [c for c in cols if c not in PAL_SET]
    dark = int(np.all(a[..., :3] == (27, 25, 38), axis=-1)[op].sum())
    r = {"name": name, "size": img.size, "colours": len(cols), "off_palette": len(off), "semi_alpha": semi, "outline_px": dark}
    if cell:
        per = []
        for y in range(0, a.shape[0] - cell + 1, cell):
            for x in range(0, a.shape[1] - cell + 1, cell):
                b = a[y:y + cell, x:x + cell]; m = b[..., 3] > 0
                if m.any():
                    per.append(len({tuple(c) for c in b[m][:, :3]}))
        if per:
            r["per_cell_median"] = statistics.median(per); r["per_cell_max"] = max(per)
    print("QA", json.dumps(r))
    assert not off, f"{name}: off-palette colours {off[:5]}"
    assert semi == 0, f"{name}: {semi} semi-transparent pixels"
    if ground:
        assert dark == 0, f"{name}: #1b1926 used on ground/terrain ({dark} px)"
    if max_colours:
        assert len(cols) <= max_colours, f"{name}: {len(cols)} colours > {max_colours}"
    if max_per_cell and cell:
        assert r["per_cell_max"] <= max_per_cell, f"{name}: a cell has {r['per_cell_max']} colours > {max_per_cell}"
    return r


def no_copy_check(*paths, tiles: bool = True) -> bool:
    """Run art_raw/scripts/style_ref_check.py (must PASS). tiles=True also compares
    against the animated reference tiles (water, falls, flowers)."""
    chk = ROOT / "art_raw" / "scripts" / "style_ref_check.py"
    if not chk.exists():
        print("style_ref_check.py missing: skipped"); return True
    args = (["--tiles"] if tiles else []) + list(map(str, paths))
    res = subprocess.run([sys.executable, str(chk), *args], capture_output=True, text=True)
    print(res.stdout.strip())
    return res.returncode == 0


# --------------------------------------------------------------------- previews
GRASS_BG = (109, 163, 94, 255)   # #6da35e meadow grass
DARK_BG = (32, 30, 40, 255)


def upscale(img: Image.Image, s: int, bg=GRASS_BG, grid: bool = False) -> Image.Image:
    base = canvas(*img.size, bg); base.alpha_composite(img)
    big = base.resize((img.width * s, img.height * s), Image.NEAREST)
    if grid and s >= 4:
        d = ImageDraw.Draw(big, "RGBA")
        for x in range(0, big.width, s): d.line([(x, 0), (x, big.height)], fill=(0, 0, 0, 28))
        for y in range(0, big.height, s): d.line([(0, y), (big.width, y)], fill=(0, 0, 0, 28))
    return big


def save_preview(img: Image.Image, name: str, s: int = 8, bg=GRASS_BG, grid: bool = True, folder: Path = PREV_DIR) -> Path:
    folder.mkdir(parents=True, exist_ok=True)
    p = folder / f"{name}_{s}x.png"; upscale(img, s, bg, grid).save(p); return p


def save_gif(frames: list[Image.Image], name: str, s: int = 6, durations_ms=100, bg=GRASS_BG, folder: Path = PREV_DIR) -> Path:
    folder.mkdir(parents=True, exist_ok=True)
    ims = [upscale(f, s, bg).convert("RGB") for f in frames]
    d = durations_ms if isinstance(durations_ms, list) else [durations_ms] * len(ims)
    p = folder / f"{name}_{s}x.gif"
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=d, loop=0, disposal=1)
    return p


def compare(pairs: list[tuple[str, Image.Image]], name: str, s: int = 6, bg=GRASS_BG, folder: Path = PREV_DIR) -> Path:
    """Side-by-side labelled board (e.g. old vs new)."""
    pad = 4
    W = sum(i.width for _, i in pairs) + pad * (len(pairs) + 1); H = max(i.height for _, i in pairs) + pad * 2 + 6
    c = canvas(W, H, DARK_BG); x = pad
    for _, im in pairs:
        bgc = canvas(*im.size, bg); bgc.alpha_composite(im); c.alpha_composite(bgc, (x, pad + 6)); x += im.width + pad
    big = c.resize((W * s, H * s), Image.NEAREST); d = ImageDraw.Draw(big); x = pad
    for label, im in pairs:
        d.text((x * s, 4), label, fill=(255, 255, 255)); x += im.width + pad
    folder.mkdir(parents=True, exist_ok=True)
    p = folder / f"{name}_{s}x.png"; big.save(p); return p
