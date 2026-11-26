# Art requests: Blacksmith Yard fixes (for Antigravity)

> [!WARNING]
> **PAUSED (2026-11-26): this is a 64 px brief** (32 px tiles, a 64×64 Neo). The game is moving to 16 px (`docs/reboot_plan.md`). Don't make new art from it. The Blacksmith Yard is rebuilt at 16 px in reboot step R3, and its art requests will be re-issued then.

These come from the user's bug review of the Blacksmith Yard (step 5). The code already uses placeholders, so each piece can land on its own. Match the existing Arthur's Yard palette, the 1 px `#181822` outline, and the 3/4 top-down view. Every prop's **foot** is its bottom-centre (that's where `AtlasProp` puts its origin). Add every new rect to `docs/phase1_assets_manifest.md`.

Scale reference: Neo is about 48 px tall inside his 64×64 cell, and tiles are 32×32.

## 1. Bigger cottage

- **Why:** the current `arthurs_cottage.png` (156×138) has a door barely taller than Neo. The code scales it 1.6× as a placeholder (`COTTAGE_SCALE` in `scripts/levels/blacksmith_yard.gd`), which makes its pixels chunkier than everything else.
- **Want:** `assets/tilesets/arthurs_cottage_large.png`, about 250×220, drawn at native pixel density (no upscaling). Keep the same design: timber frame, red tile roof, chimney, lit window, cobble doorstep.
- **Proportions:** the door should be about 40×58 so Neo fits through it with headroom. The walls should be at least 2 tiles tall above the foot line.
- **Tell me:** the door centre x and the foot line y (the bottom of the walls) inside the PNG. I'll set `COTTAGE_SCALE` back to 1.0 and update the door and collision.

## 2. Dirt path terrain set

- **Why:** paths are built from the 3×3 dirt-island tiles, so bends and junctions get square, cut-off corners.
- **Want:** a 32×32 path terrain block in `arthurs_yard_tileset_32x32.png`. The empty rows 4–7 are free.
  - A 3×3 block: outer corners, edges and centre, with feathered grass fringe on transparent outer margins like the island.
  - A 2×2 block of **inner corners**, where grass pokes into the dirt at L-bends and T-junctions.
- **Rules:** the edges must tile seamlessly in both directions so paths can be any length. Paths will be at least 2 tiles wide.
- **I'll do:** set them up as a Godot terrain (match corners and sides) in `scripts/tools/build_yard_tileset.gd`, then repaint the yard's clearing and road as one connected shape.

## 3. Full-size pine tree

- **Why:** `pine_sapling` (38×58) reads as a shrub next to Neo.
- **Want:** a mature pine, about 64×128 (2.5× Neo's height), with base grass tufts and its foot at the bottom centre. A second variant (a slightly different silhouette or a spruce) would break up the tree line.
- **Sway:** the wind shader bends the top more than the bottom, so keep the trunk base clean.
- **Where:** the free space in `arthurs_yard_props.png` (right of the stump, x 390–448, is too narrow, so extend the sheet downwards or add `arthurs_yard_trees.png`).

## 4. Fence pieces that join

- **Why:** the side fences are just stacked posts with no rails, and runs can't turn corners cleanly. The code now snaps the existing pieces so runs meet at posts, but corners still look plain.
- **Want:** for both the **rail** and the **picket** fence, grid-aligned 32-px pieces:
  - A horizontal piece (post on the left, rails to the right edge) and an end post.
  - A vertical side piece in 3/4 view (post plus rails running down the screen), 32 px per tile.
  - Four corner pieces (NW, NE, SW, SE).
  - Optional: a T-junction, and a gate (closed and open).
- **Rules:** a run of any length must join seamlessly on the 32-px grid.

## Already in progress (seen uncommitted)

These look in progress (`neo_sit_64x64.png`, `neo_sleep_64x64.png`, `assets/sprites/portraits/`). Commit them together with the `player.gd`, `sprite_sheet_loader.gd` and `neo_animations.json` edits when they're ready.
