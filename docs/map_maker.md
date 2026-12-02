# Map Maker

A paint tool for building 16 px overworld maps from the game's own tiles and every sprite in the project. **Updated 2026-12-02.**

## How to use it

**Start it:** open `scenes/tools/map_maker.tscn` in Godot and press **F6**. If the window is cramped inside the editor, turn off *Embed Game on Next Play* in the Game tab. Or run this from the project folder:

```powershell
& "$HOME\OneDrive\Desktop\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe" --path . res://scenes/tools/map_maker.tscn
```

**First map, in six steps:**
1. **New**, then pick a size. One game screen is 20 × 11 tiles.
2. **1 Land:** press **R** and drag out cliff level 1 or 2, or use **Tools > Frame the map...** for a forest or cliff border. Leave at least 2 rows of lower ground under each south cliff edge.
3. **3 Features:** pick carved stairs (`S1`–`S3`), waterfalls (`W2`–`W3`, which also paint a stream above them), caves, cracked walls, or bridges (`3 × 4` front / `4 × 3` side).
4. **2 Ground:** paint dirt paths (`d`), water (`~`, on any level including terraces), cobble (`c`), and tilled soil (`t`).
5. **5 Objects:** pick any sprite from the searchable sprite browser (with Favorites, Recent, thumbnail slider 48–160 px, and animated 6× preview). Use **Place** (`B`) to drop one (dragging fences or crops lays unbroken lines), **Paint** (`P`) to scatter a sprite or multi-sprite brush set, and **Select** (`M`) to move, nudge, or edit fields in the Inspector (chest flag & Sols, sign text, building locked-door note).
6. **F5** walks the map from Neo's start marker; **F6** (*Play here*) drops Neo right under the mouse. **Esc** returns to the editor with your undo history intact.

To start from the field draft, choose **File > Open** and pick `dawnhearth_field_v2.gd`. It opens as an unsaved copy so the draft file stays untouched.

## Modes & features

| Mode (Key) | What you paint | Notes |
|---|---|---|
| **1 Land** | Grass (`0`), Cliff 1 (`1`), Cliff 2 (`2`), Forest (`T`) | Autotiles cliffs, rims, corners, shadows, collision, ledge hops, and v3 planted trees on a dark forest floor |
| **2 Ground** | Grass (`.`), Dirt (`d`), Water (`~`), Cobble (`c`), Tilled Soil (`t`) | 16-corner smooth edges; water works on levels 0, 1, and 2 |
| **3 Features** | Stairs (`S1`–`S3`), Waterfalls (`W2`–`W3`), Cave (`G`), Cracked (`X`), Front Bridge (`BV` `3×4`), Side Bridge (`BH` `4×3`) | Click a south cliff face and it snaps to the lip; green fits, red shows why it won't build; `W` auto-paints a 2-row stream above |
| **4 Decals** | Clover, pebbles, dig spot, daisy, blossom | Ground detail stamps |
| **5 Objects** | All 256+ project sprites across 19 groups (buildings, trees, nature, 12 crops, auto-joining Moonstone-style fence, v3 gates, props, characters, enemies, items, water life, ambient, legacy 64 px) | Sub-tools: **Place** (`B`), **Paint** scatter brush (`P` with radius/spacing/density/jitter & right-drag erase), **Select** (`M` + Inspector), **Erase** (`T`) |
| **6 Tiles** | Any tile or dragged rectangle from any 16 px tileset | Stamps to **Under Neo**, **Solid**, or **Over Neo** |
| **7 Prefabs** | Saved regions from `data/maps/prefabs/*.gd` | Select tiles (`M`) -> `Ctrl+Shift+P` to save a prefab; click one to arm and stamp |

### Panels, tools & menus
- **Resizable left sidebar:** drag its right edge (`300–680 px`).
- **Right column:** live aspect-correct **Minimap** (click or drag to pan the camera), **Inspector** (position + schema fields for selected objects, Delete/Duplicate), and **Layers** (show/hide and lock Terrain, Details/Shadows, Stamped tiles, Sprites, plus Grid, Screen guides, Height tints, Warnings).
- **Clipboard:** `Ctrl+C` / `Ctrl+X` / `Ctrl+V` works on both tile regions and selected sprites, with a *Blank cells see-through* toggle when stamping.
- **Tools menu:** **Frame the map** (forest, level-2 cliff, or water border with thickness & wobbly edge), **Scatter sprites** (across selection or whole map), **Smooth edges** (clears 1-tile spikes), **Add streams behind waterfalls**, **Clear selected area**, **Clear every sprite**.
- **View menu:** toggle layers/locks, switch **New art (`v3`)** vs **Classic art (`v2`)**, zoom presets / Zoom to selection / Fit, and **Interface 100% / 125% / 150%** scaling.
- **File menu:** New, Open, Open recent (8), Save / Save as, Resize, **Export image** (`1×` or `2×` PNG into `docs/previews/`), Play (`F5`), Play here (`F6`).

### Controls

| Action | Control |
|---|---|
| Paint / erase | Left button / right button |
| Pick up what's under the mouse | `Alt + click` |
| Modes | `1` to `7` |
| Brush/Place, Line, Rect, Oval, Fill, Swap | `B`, `L`, `R`, `E`, `F`, `X` |
| Select, Paint (objects), Erase (objects) | `M`, `P`, `T` |
| Search sprites | `Ctrl + F` |
| Brush size / thumbnail size | `[` and `]` / Slider or `Ctrl + wheel` |
| Multi-sprite brush set (Objects) | `Ctrl + click` or `Shift + click` in browser |
| Clipboard & Prefabs | `Ctrl + C / X / V`, `Ctrl + Shift + P` |
| Selection edits | `Ctrl + A`, `Ctrl + D` duplicate, `Ctrl + arrows` nudge, `Delete`, `Esc` |
| Pan | `WASD`, arrow keys, middle drag, or `Space + drag` |
| Zoom, fit the whole map | Mouse wheel, `Home` |
| Grid, screen guides, height tints, panels | `G`, `K`, `H`, `Tab` |
| Undo, redo, save, save as | `Ctrl + Z`, `Ctrl + Y`, `Ctrl + S`, `Ctrl + Shift + S` |
| Walk the map / Walk here | `F5` / `F6` |
| Shortcuts cheat sheet | `F1` |

### What the outlines mean
- **Red:** the feature can't be built where it is (e.g., stairs on flat ground). It stays in the map data, but isn't drawn.
- **Yellow:** it builds but has a shape warning (e.g., 1-wide cliff, 1-thick forest, dry waterfall with no water above it, or raised water touching a cliff edge without a fall). Hover it to see why in the status bar.

### Saving
- Maps go to `data/maps/<name>.gd`. The tool rewrites the whole file on each save.
- Generated/hand-written drafts without `const MAP_MAKER` (such as `dawnhearth_field_v2.gd`) open as an unsaved copy and are never overwritten.
- The working copy autosaves every 20 seconds and on exit, and reopens next time even if you never pressed Save.

## What play mode doesn't do
- House doors show their `locked_note` text (`Signpost`) instead of changing scenes, and the cave mouth is a picture only (`OverworldTerrain` doesn't build `G` interiors yet).
- Gates open as Neo walks up (`FenceGate`) or stay shut (`WoodsGate`); quest/Peapod unlock wiring belongs to the level scene.
- Chimney smoke and `Ambient` birds/butterflies aren't spawned automatically (WaterLife is spawned when the map has water).

## For developers
- Code lives in `scripts/tools/map_maker/`: `map_maker.gd` (controller), `maker_consts.gd`, `maker_ui.gd`, `maker_tools.gd`, `maker_clip.gd`, `maker_auto.gd`, `maker_overlay.gd`, `maker_icons.gd`, `map_data.gd`, `map_catalog.gd`, `map_builder.gd`, `preview_terrain.gd`, `map_play.gd`, `map_session.gd`, `sprite_browser.gd`, `minimap.gd`, `inspector.gd`, `help_overlay.gd`, `widget_style.gd`, `tile_picker.gd`.
- **Adding sprites:** add curated entries in `map_catalog.gd`, or add new static sheets under the scanned folders and run:
  ```bash
  godot --headless --path . -s res://scripts/tools/map_maker/slice_sheets.gd
  ```
  to regenerate `data/map_maker/sprites.json`. Frozen 64 px sheets appear in the **`Legacy 64 px`** group at the end of the catalog (named via `data/map_maker/legacy_names.json`).
- **Tests:** `bash tests/run_tests.sh verify_catalog`, `verify_map_data`, `verify_map_widgets`, `verify_map_maker`.
