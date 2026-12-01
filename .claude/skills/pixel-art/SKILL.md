---
name: pixel-art
description: Make or fix Neo's Quest 16 px pixel art (sprites, tiles, animated tiles, props) the same way Antigravity does — palette-locked Python build scripts with ASCII pixel maps, QA, 8x previews and the no-copy check. Use when the user asks Claude to draw, redraw, fix or animate any game art, or when Antigravity is unavailable.
---

# Pixel art for Neo's Quest

Claude Code builds art the same way Antigravity does: **a deterministic Python build script per deliverable** that paints exact pixels from the master palette, then checks and previews it. Never hand-wave art: every pixel comes from a script you can re-run and tweak.

## 0. Read first (every time)

- `docs/reboot_plan.md` sections 3, 11–15: size, outline, colour, animation, ground and QA rules.
- `docs/overworld_terrain_architecture.md`: tile slot tables and layers (it wins on structure).
- `PROGRESS.md`: what's approved; the latest notes for the asset you are touching.
- The existing asset **and its builder** in `art_raw/scripts/build_*.py`. Match its grid, cell size, frame count, slot positions and palette handles exactly, so the new file drops in.
- `art_raw/style_refs/README.md`, only to compare craft. **Never copy pixels, poses, tiles or colours** from the references.

## 1. Plan before drawing (write it down in your reply)

1. What exactly is wrong or wanted. Name it in pixels: "the face texture uses 1 px dark lines, so it reads as cracks".
2. The target: size and grid, frame count and timing, the 3-tone ramp per material (pick hexes from `assets/palette/neos_quest_16px.hex`), and where the light comes from (always top-left).
3. For animation: how it loops. A scrolling pattern's period must equal frames × step, e.g. a 16 px period at 4 px per frame = 4 seamless frames.

## 2. Write the build script

Put it in `art_raw/scripts/build_<asset>_claude.py`. Use the shared helpers:

```python
from pathlib import Path
import sys
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / ".claude" / "skills" / "pixel-art"))
from pixkit import *   # C, canvas, paint_rows, rect, hline, vline, outline, scroll, strip, cells, qa, no_copy_check, save_preview, save_gif, compare, CAND_DIR
```

**Drawing conventions:**
- **Palette:** `X = C("hex")` handles at the top, grouped by material ramp (light → dark). `C()` refuses off-palette colours.
- **Sprites, props and anything with a shape: ASCII maps with `paint_rows()`**, one character per pixel, with a legend dict. This is the most controllable way to draw exact pixels. Draw the base frame as a map, then make other frames by moving pixel blocks or editing a few rows, never by redrawing from scratch.
- **Repeating textures (water, falls, grass fields):** design one tile-sized pattern, then animate it with `scroll()` so it loops seamlessly.
- **Random variation** is only allowed through `random.Random(<fixed seed>)`, so reruns give identical pixels.
- **Outlines:** characters and props get `outline(img, C("1b1926"), selout=...)`. Terrain gets **no** #1b1926, only its own darkest material tone.

**Craft rules** (the ones that most often go wrong):
- **Shapes are clusters, not lines.** Texture inside a surface uses 2–4 px clusters with a lit top edge and a dark bottom edge. A lone 1 px dark line on a face reads as a crack.
- **3 tones per material** (highlight, base, shadow), plus at most 1 accent. No dithering, no gradients, no single stray pixels.
- **Every raised thing = lit rim + darker face + cast shadow** on the south and east sides.
- **Depth on steps, boxes and chests:** show the top surface (lightest) and the front face (darker), plus the side cheeks or walls where they exist.
- **Timing:** uneven holds for actions (fast wind-up, held impact, long recovery); a steady fps only for loops.
- **Budgets:** characters ≤ 20 colours; ground median 5 per 16×16 tile and max 10 (water foam excepted); ambient sprites ≤ 6.

## 3. Look at it, critique, iterate

After each run, **open the 8× preview with the Read tool and actually look at it**, plus a 1× in-context mock if the asset sits in the world. Check against the plan:

- Does it read at 1×? Is the silhouette clear?
- Any lines that look like cracks, noise or banding?
- Does the animation loop without a jump? Make a GIF and look at the first and last frames.
- Does it match the neighbouring approved art (palette, outline rule, light direction)?

Fix and re-run. Expect 2–4 iterations. Don't deliver the first draft unexamined.

## 4. QA and deliver

- `qa(img, name, cell=16, ground=True/False, max_per_cell=10)` must pass (no off-palette or semi-alpha; no #1b1926 on terrain).
- `no_copy_check(path)` must print PASS. It compares against the reference sprites and the animated reference tiles.
- **"Make my own version of <reference>":** first describe the reference's *design language* in words (shapes, motion, values). Then draw it from scratch in Neo's palette with different shapes, counts and sizes. Never sample, trace or re-time its frames.
- **Unapproved work goes to `art_raw/candidates/<same file name>`.** Never overwrite a file in `assets/` before the user approves.
- Previews go to `art_raw/previews/`: an 8× sheet, a GIF for animations, a before/after `compare()` board when fixing an existing asset, and a 1× mock when it lives in the world.
- Show the user the before/after preview (SendUserFile), list what changed in pixel terms, and add a `PROGRESS.md` entry: "(Claude Code, date) — candidate, waiting for approval".
- **Stop and wait for approval.** On approval, copy the candidate over the asset (same name, grid and frames), move the old file to `art_raw/backups/`, update any manifest or JSON, and note it in `PROGRESS.md`.

## Recipes

**Waterfall (2 tiles wide, loops):**
- 4–5 vertical streak columns; edges darker, centre lighter.
- One 16 px pattern scrolled down 4 px per frame (4 frames).
- A curved 2–3 px white crest where it pours over the lip.
- Spray pixels at the edges that move with the scroll.
- A foam band at the bottom that churns sideways 1 px per frame.
- The splash overlay is a separate sprite: a foam ring plus mist puffs.

**Cliff face (no cracks):**
- Horizontal rock shelves, 4–6 px tall.
- Each shelf: a 1 px lit top edge, a base fill, a 1–2 px shadow underside.
- Vary the shelf lengths and their vertical joints every 8–14 px; never a regular brick grid or thin zig-zag lines.
- Darkest band at the foot, then a cast shadow on the ground.

**A cracked or bombable wall:**
- Only as a deliberate secret.
- One bold 2 px crack with a lighter chipped rim, plus 2–3 rubble pebbles at the base.
- Placed once per screen at most.

**Stairs carved into a cliff:**
- Side cheek walls in the cliff's own texture, with a 1 px dark inner edge.
- Each step: a 2 px lit tread on top of a 2–3 px shadowed riser.
- The left cheek casts a 1–2 px shadow onto the steps (light from the top-left).
- A worn lighter centre, moss tufts at the step ends, and the top step merging into the grass lip.

**Chest (top-down 3/4):**
- The lid shows its top surface (light) and a front band.
- A dark 1 px seam between lid and body.
- A darker body front.
- 2 vertical metal straps and corner caps; a centred lock plate with a 1 px keyhole.
- Opening frames: the lid rotates back (its front band shrinks and the lid's darker underside shows), the dark interior appears, then a gold glow rises.
