# Art request: Dawnhearth houses (Antigravity)

> [!WARNING]
> **PAUSED (2026-11-26): this is a 64 px brief.** The game is moving to 16 px tiles and a 32×32 chibi Neo (`docs/reboot_plan.md`). Don't start Order #2. The building list, references and room ideas below still stand, but sizes, outlines and the `#181822` colour don't. The brief will be re-issued at 16 px in reboot step R3.

Six buildings for Dawnhearth Village, starting with Arthur's cottage (it replaces
`arthurs_cottage_large.png`, which is the right size but too soft).

## References (`art_raw/references/houses/`, git-ignored)

| File | Use it for | Don't copy |
|---|---|---|
| `ref_A_gable_cottage.jpg` | **Main style reference.** Crisp blocky clusters, warm palette, chunky timber frame, the clay-tile roof shapes, the stone chimney, the arched door with iron fittings, the glowing windows and the flower box. | Its pixel size (about 8 image px per art pixel, so the house is only about 135 art px wide), the big cobblestone path and the grass base. |
| `ref_C_topdown_cottage.jpg` | **Camera angle.** The roof is seen from above, so its ridge and top read clearly, and the house sits in a 3/4 top-down view like the yard. | The blur, the stone platform under the house and the dark hole in the gable. |
| `ref_B_dormer_cottage.jpg` | Ideas only: a gable dormer window and the double-gable roof line. | The muddy roof texture, the flower box floating mid-wall, the near-black background. |

The references are JPGs drawn at a much coarser pixel size than the game. Take the
design from them, then redraw at Neo's pixel density.

## Hard rules (every building)

1. **Native 1:1 pixel art at Neo's density.** One art pixel = one game pixel.
   Neo's body is 32×59 px inside his 64×64 cell (`neo_idle_64x64.png`). The final PNG
   is the sprite at its true size, not an upscale: no 2×2 (or larger) blocks.
2. **Crisp.** No anti-aliasing, blur, soft gradients or painterly smoothing. Use
   flat clusters with 2–4 tone steps per material, at most about 48 colours. Edge
   contrast should match the yard props (`arthurs_yard_props.png`), not the soft
   `arthurs_cottage_large.png`.
3. **Outline:** a 1 px `#181822` outline around the silhouette and the major shapes
   (roof edge, walls, door, windows, chimney), like Neo.
4. **View:** 3/4 top-down (Zelda: The Minish Cap / Eastward), with light from the
   upper left. Lit faces on the left, shaded faces on the right.
5. **Ground:** no grass base, platform or path. The yard's terrain tiles draw the
   ground. Allowed: a cobblestone doorstep up to 14 px deep, plus a few grass tufts
   touching the wall base.
6. **Doors:** a standard door is about **46 px wide × 68 px tall**, a little taller
   than Neo.
7. **Delivery:** transparent RGBA PNG with no semi-transparent pixels and no
   magenta fringe. Run the native-grid extraction and defringe steps from the
   Locked-Master pipeline, and add the building to `docs/phase1_assets_manifest.md`
   with:
   - the PNG size,
   - **door centre x** and **door width** (sprite px),
   - **foot line y**: the bottom of the walls, just above the doorstep,
   - **wall rect**: x, y, w, h of the solid walls in sprite px (Claude uses it for collision).
8. QA it as usual (5/5) and save previews to `art_raw/previews/`.

Files go in `assets/tilesets/buildings/` as `dawnhearth_<kind>.png`.

## Prompts

Each prompt below starts with this shared block:

> Crisp 16-bit top-down 3/4-perspective pixel art building sprite in the style of
> The Legend of Zelda: The Minish Cap / Eastward, for a 2D action-adventure game.
> Pure flat #FF00FF magenta background with no gradient and no ground plane, and
> no magenta or pink anywhere in the building. Native pixel density matching the
> attached 64×64 hero sprite (hero body 32×59 px). Every art pixel is one solid
> colour with no anti-aliasing, no blur and no soft gradients. Limited palette of
> about 48 colours, flat 2–4 step shading clusters, and a crisp 1 px #181822
> outline on the silhouette and major shapes. Light from the upper left. The roof
> is seen from slightly above, like the camera-angle reference. Only the building:
> no characters, text, UI, path, grass base or platform; at most a small
> cobblestone doorstep and a few grass tufts at the wall base. Use the attached
> style reference for the clay-tile roof, chunky dark-oak timber frame, cream
> plaster, stone chimney, arched iron-fitted door and glowing windows, but at
> this finer pixel density.

### 1. Arthur's cottage (hero home; replaces the current one)

`dawnhearth_arthurs_cottage.png`, about **320 × 280** px.

> Arthur the blacksmith's cozy half-timbered cottage. Wide front wall (about 300
> px) with a steep terracotta clay-tile roof. A front gable over the LEFT half
> holds the arched dark-oak front door (46×68 px) with black iron hinges and a
> ring handle. The RIGHT half has a warm glowing four-pane window with a wooden
> flower box of red and yellow flowers. A tall grey stone chimney rises from the
> right side of the roof with a faint warm glow in its mouth, because the forge
> is inside. Small moss patches on the roof tiles, a dark stone foundation row
> and a small cobblestone doorstep. A tiny iron anvil-shaped sign hangs from a
> bracket beside the door.

### 2. Villager cottage (small, 2 colour variants)

`dawnhearth_cottage_small_a.png` / `_b.png`, about **224 × 208** px.

> A small one-room villager cottage with a single front gable, the door centred
> (46×68 px) and one small shuttered window beside it. Variant A: golden straw
> thatch roof with a rounded, layered thatch edge, and a wooden water barrel by
> the wall. Variant B: slate-blue stone-tile roof with green-painted shutters and
> a potted plant by the door. Simple timber frame and cream plaster, and a
> stubby stone chimney.

### 3. Two-storey townhouse

`dawnhearth_townhouse.png`, about **256 × 320** px.

> A narrow two-storey half-timbered townhouse with a jettied upper floor that
> overhangs the ground floor by a few pixels. Ground floor: a door on the left
> (46×68 px) and a window on the right. Upper floor: two windows, one with a
> small wooden balcony box of flowers. Steep terracotta roof with a gable dormer
> window (idea from the dormer reference, but tidy and correct), and a stone
> chimney on the left.

### 4. General store

`dawnhearth_general_store.png`, about **288 × 256** px.

> A village general store. A half-timbered front with a wide shop window of
> small panes showing jars and bread. A striped cream-and-green cloth awning
> over the window, and a hanging wooden sign with a painted coin-pouch icon (no
> letters). Crates and a sack of grain stacked by the wall. The door is on the
> right (46×68 px) with a small bell above it. Terracotta roof and a side
> chimney.

### 5. Inn and tavern ("The Lantern Dawn")

`dawnhearth_inn.png`, about **384 × 320** px.

> A large, welcoming two-storey inn and the village's biggest building. A wide
> double door in the centre (about 64×72 px) with lanterns on both sides. A row
> of warm glowing windows on both floors. A hanging sign shaped like a lantern
> with a small sunrise (no letters). Long terracotta roof with two chimneys, one
> at each end, plus moss and a few flower boxes. A bench by the front wall.

### 6. Barn and stable

`dawnhearth_barn.png`, about **320 × 256** px.

> A red-brown wooden plank barn with a tall gambrel roof of dark wood shingles.
> Big double barn doors in the centre (about 72×80 px) with white X-bracing, a
> hay loft opening above them with straw poking out, a small side door (46×68
> px), and a hay bale and a wooden cart wheel leaning against the wall. No
> animals.

## Order

1. Arthur's cottage first. Deliver it alone, so Claude can wire it in and check
   it in game before the rest.
2. Then the villager cottage (A and B), townhouse, general store, inn and barn,
   all with the same rules.
