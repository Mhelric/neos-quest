# Neo's Quest — Overworld Terrain & Cliff-Wall Architecture Spec (16 px)

> **Purpose:** Reusable overworld environment architecture, 16 px wall art kit specification, 2D terrain-grid authoring format, and redesigned **Dawnhearth Field** cliff-valley blueprint for *Neo's Quest* (blending **Moonshire**'s carved-valley cliff walls with **The Legend of Zelda: A Link to the Past** & **The Minish Cap**'s interconnected "outdoor dungeon rooms").
> **Applies to:** Dawnhearth Field (first template rebuild) and all 6 overworld regions in `docs/neos_quest_master_plan.md`.
> **Palette & Grid:** Strict `16 × 16` px tile grid, `320 × 180` viewport (`zoom = 1`, integer scale), locked to the 45-colour Option A Master Palette (`assets/palette/neos_quest_16px.hex`).

---

## 1. Architectural Philosophy: *Moonshire* × *ALttP* / *Minish Cap*

Every overworld zone is composed as a sequence of **interconnected "outdoor rooms"**—cozy valleys, clearings, terraces, and water basins carved by natural terrain walls—rather than a flat rectangular field ringed by a single row of trees.

### Core Environment Rules
1. **Cliffs ARE the Walls (Carved-Valley Grammar):**
   - Cliffs wrap around map perimeters, back villages from the north, jut inward to form natural chokepoints, and hug lakes/streams.
   - Because cliff tops are walkable terraces, the same cliff that forms an impassable wall from below doubles as an elevated path, lookout, or enemy perch from above.
2. **Organic 90°-Stepped Silhouettes (Strict Orthogonal Grid):**
   - All terrain stays strictly orthogonal on the `16 × 16` tile grid (no diagonal cliffs, no 45° stairs).
   - Edges jog inward/outward every **2–5 tiles** using both **convex (outer)** and **concave (inner)** corners so no wall reads like a ruler-straight box.
3. **Mixed Natural Boundary Grammar:**
   - **North / Backdrops:** 2-tier stepped cliffs (Tier 2 mountain wall backing Tier 1 terraces) with embedded **waterfalls** and **cliff-face cave mouths**.
   - **Sides / Wild Borders:** **Solid overlapping forest-canopy walls** (*ALttP* / *Minish Cap* style, 2–4 tiles deep with jagged edges) paired with cliff spurs and deep water.
   - **Individual Animated Trees** (`anim_oak_*`, `anim_blossom_tree_4f`, `anim_pine_tree_4f`) act as interior landmarks, shade groves, and terrace accents—not a single-file perimeter picket fence.
4. **Height Loops & One-Way Shortcuts:**
   - Climbing a front-facing staircase onto a Tier 1 ridge rewards Neo with a scenic overlook, treasure, or shortcut, and lets him **ledge-hop (`[E]`)** cleanly back down to the main road without backtracking.
5. **Camera Flow:**
   - **Smooth continuous scrolling** inside each named overworld zone (`Level._fit_camera()` clamped to `room_rect`), matching *Minish Cap* and *Moonshire*.
   - Fade transitions (`SceneTransition`) are used only for **buildings**, **cliff-face caves**, and **major region borders**.

---

## 2. Elevation Tiers & Vertical Traversal Rules

### Three Logical Height Levels (`0`, `1`, `2`)
| Height | Role | Walkable? | Typical Usage |
| :---: | :--- | :---: | :--- |
| **`0`** | **Valley Floor** | Yes | Village lanes, homestead, meadows, lake shores, woods road, cave bases |
| **`1`** | **Mid Terrace / Cliff Rim** | Yes | Climbable overlooks, cliff walls framing lower clearings, upper shortcuts, waterfall lips |
| **`2`** | **High Cliff Wall / Backdrop** | Usually scenic wall *(climbable in highland regions like Cloudcrest)* | Dramatic mountain backdrop behind villages, tall 4-row stacked cliff walls, upper waterfall source |

### Vertical Traversal Kit (Standardized Across All 6 Regions)
- **Climbing Up — Front-Facing (North–South) Carved Stairs ONLY:**
  - All stairs are carved strictly vertically into south-facing 2-row cliff faces (`3` tiles wide on main routes; `2` tiles wide on side/secret trails; `1` tile wide for tight dungeon/ruin steps).
  - **Diagonal `StairSlope` hillside steps are retired** from the standard overworld architecture. Keeping all climbs strictly orthogonal front-facing eliminates diagonal collision/clipping edge cases and lets stairs snap cleanly into any stepped cliff wall.
- **Dropping Down — Contextual `[E]` One-Way Ledge Hop (`LedgeEdge`):**
  - Any unobstructed south-facing cliff rim (`h = 1 → 0`, or `h = 2 → 1` onto walkable ground) automatically gets a `LedgeEdge` trigger.
  - Standing at the rim facing down shows the `[E]` hop prompt; pressing `interact` hops Neo cleanly over the 2-row cliff face with a parabolic jump arc and ground shadow. (Never triggers over water, solid canopies, buildings, or a 4-row stacked `2 → 0` sheer drop.)
- **Height Isolation (`terrain_height(pos)`):**
  - Returns `0`, `1`, or `2` on walkable land, and `-1` on transition/blocked cells (stairs, cliff faces, water, solid canopies).
  - Neo holds his last valid `ground_height` while walking up/down carved stairs (`-1` cells) until stepping onto the destination height.
  - Enemies and projectiles interact only with targets on the same height level; cliff faces and rims (group `&"cliff"`, Layer 1) block projectiles and enemy sight lines.

---

## 3. 16 px Overworld Wall Art Kit Specification

All new terrain sheets live in `assets/tilesets/overworld_16px/`, indexed in `assets/tilesets/overworld_16px/manifest.json`, and must pass full QA:
- **Palette:** 100% locked to `assets/palette/neos_quest_16px.hex` (45-colour Option A palette, `0` off-palette pixels).
- **Alpha & Grid:** `0` stray semi-transparent pixels (except intentional soft cast shadows where specified), crisp `16 × 16` tile seams, top-left lighting.
- **Outline Rule:** Ground/grass/dirt/water tiles have **no black outlines** (soft tonal rims only); cliff ledges and overhanging forest canopy lips use crisp dark-material borders so walls read unmistakably at `320 × 180`.
- **v3 Art Kit (`OverworldTerrain.art = "v3"`, default; `"v2"` selects classic):** Updates ground grass (`overworld_ground_v3_16px.png`), cliffs with carved stone stairs (`overworld_cliffs_v3_16px.png`), 16-corner tilled soil (`overworld_soil_v3_16px.png`), lively water (`overworld_water_v3_16px.png`), dark leafy forest floor (`overworld_canopy_v3_16px.png`) planted with real animated trees, and matched `3×4` front / `4×3` side bridges (`bridges_v3_16px.png`).

### A. Full Organic 2-Tier Cliff Autotile Sheet — `overworld_cliffs_16px.png`
- **Size:** `192 × 128` px (`12 × 8` tiles @ `16 × 16`). Supersedes the rectangular-only `cliff_stairs_16px.png` (`13 × 5`).
- **Tile Layout:**

| Rows | Cols | Region Name | Purpose & Autotile Role |
| :---: | :---: | :--- | :--- |
| `0–2` | `0–2` | **Outer Rim `3×3`** (`NW, N, NE / W, Fill, E / SW, S, SE`) | Standard convex plateau top rim & seamless grass fill (matching `overworld_meadow_16.png` ground value) |
| `3–4` | `0–2` | **Cliff Face `3×2`** (`Face_W, Face_M1, Face_E` × `top_row, base_row`) | 2-row (`32 px`) south-facing layered stone cliff wall with dark grass overhang lip at top and grounded root shadow at base |
| `0–1` | `3–4` | **Inner Rim Corners `2×2`** (`In_NW, In_NE / In_SW, In_SE`) | **Concave L-turn corners** on cliff tops so cliffs wrap around valleys, coves, and map edges continuously |
| `2` | `3–5` | **Face Variations (`Face_M2`, `Face_M3`, `Face_Moss`)** | Subtle stone-seam & moss variants hashed across long cliff walls to prevent tiling repetition |
| `3–4` | `3–4` | **Inner-Turn Cliff Face Joints `2×2`** (`Face_In_L`, `Face_In_R` × `top, base`) | Seamless vertical rock seam where a south-facing cliff face jogs inward into an east/west return wall |
| `0–2` | `5–8` | **Front Carved Stairs `4×3`** (`Stair_L, Stair_M, Stair_R, Stair_Single` × `lip, upper, lower`) | Orthogonal north–south wooden/stone carved steps covering the plateau's last top row (`lip`) + both cliff face rows (`upper`, `lower`) |
| `3–4` | `5–7` | **2-Tier Stacked Face `3×2`** (`Stack_W, Stack_M, Stack_E` × `upper_join, lower_join`) | Seamless mid-cliff rock seam when a **Tier 2** cliff drops straight onto a **Tier 1** cliff face (forming an unbroken 4-row / `64 px` sheer mountain wall) |
| `5` | `0–2` | **Tier-2 Base Shadow on Grass (`Shadow_W, Shadow_M, Shadow_E`)** | Subtle grounding contact edge when a Tier 2 cliff face rests directly on a walkable Tier 1 grass terrace |
| `5` | `3–5` | **Cliff Base Foliage / Pebbles (`Base_1, Base_2, Base_3`)** | Optional decorative root tufts/rocks stamped sparsely along cliff bases for organic grounding |
| `6–7` | `0–11` | **Reserved for Regional Accents / Narrow 1-Tile Ridges** | End-caps (`U_N, U_S, U_W, U_E`) and thin cliff-bridge piers if needed in highland regions |

### B. Animated Cliff Waterfalls & Base Splashes
All falls are 4 frames at `10 FPS`, one 16 px pattern scrolled 4 px per frame (seamless). Each frame carries its own 4 px rock sides and grass lip, so it sits on the normal cliff-face tiles. Width comes from the run of `W` cells; height from the cliff the run sits on.

| File | Sheet | Frame (tiles) | Use |
|---|---|---|---|
| `anim_cliff_waterfall_v2_4f.png` | `128 × 32` | `32 × 32` (`2 × 2`) | `WW` over a 2-row face |
| `anim_cliff_waterfall_3w_v2_4f.png` | `192 × 32` | `48 × 32` (`3 × 2`) | `WWW` over a 2-row face |
| `anim_cliff_waterfall_tall_v2_4f.png` | `128 × 64` | `32 × 64` (`2 × 4`) | `WW` over a 4-row stacked face (stepped) |
| `anim_cliff_waterfall_3w_tall_v2_4f.png` | `192 × 64` | `48 × 64` (`3 × 4`) | `WWW` over a 4-row stacked face (stepped) |
| `anim_waterfall_splash_v2_4f.png` | `128 × 16` | `32 × 16` (`2 × 1`) | base mound for 2-wide falls |
| `anim_waterfall_splash_3w_v2_4f.png` | `192 × 16` | `48 × 16` (`3 × 1`) | base mound for 3-wide falls |

- **Stepped (tall) falls:** the upper tier is 8 px narrower (rock shows 4 px either side), lands on a rock step at the tier seam (frame rows `30–35`, lit `#c7b08e` ledge on the rock), boils in a full-width foam pool, then pours over a second crest as the full-width lower tier. The lower tier runs 2 frames out of phase so the tiers don't march in sync.
- **Splash:** a separate overlay, its top 4 px overlapping the fall's foot (`y = face_bottom − 4`), drawn over the water row below the face. It isn't solid.
- Built by `art_raw/scripts/build_waterfall_claude.py` (Claude Code); **approved 2026-11-29** and in `assets/tilesets/overworld_16px/`, with entries in `layout.json` and `data/animated_tiles.json`. `build_overworld_v2_tilekit.py` only loads them now. Never stack two 2-row frames to fake a tall fall.

### C. Cliff-Face Cave Mouths & Cracked Rock Wall — `cliff_caves_16px.png`
- **Size:** `144 × 32` (`3` stamps of `48 × 32` = `3 × 2` tiles each, embedded directly into any 2-row south cliff face):
  1. **Col `0–2` (`x = 0..47`):** **Open Dark Arched Grotto (`cave_open`)** — weathered Dawnhearth stone arch cut into the cliff face with deep dark `#1b1926` interior opening (`16 px` central doorway aligned to the middle tile for clean `DoorTrigger` entry).
  2. **Col `3–5` (`x = 48..95`):** **Cracked Cliff Wall (`cave_cracked`)** — solid rock face matching `Face_M` stonework with bold dark fissure cracks and loose pebbles at the base (teases Region 2 Axe / Ember Bomb-Censer).
  3. **Col `6–8` (`x = 96..143`):** **Blasted / Cleaved Cave Opening (`cave_opened`)** — jagged shattered rock opening with rubble around the threshold once broken.

### D. Solid Overlapping Forest Canopy Wall — `overworld_canopy_16px.png`
- **Size:** `128 × 96` (`8 × 6` tiles @ `16 × 16`), *ALttP* / *Minish Cap* overlapping treetop wall in Dawnhearth oak-green + subtle blossom-pink accent clusters:
  - **Cols `0–2`, Rows `0–2`:** Outer canopy silhouette (`NW, N, NE / W, Fill_1, E / SW, S, SE`) with lush scalloped leaf edges.
  - **Cols `3–4`, Rows `0–1`:** **4 Concave Inner Corners** (`In_NW, In_NE / In_SW, In_SE`) so dense forest borders wrap smoothly around clearings and carve winding woodland tunnels.
  - **Cols `5–7`, Rows `0–1`:** Interior crown fill variants (`Fill_2`, `Fill_3`, `Fill_Blossom`, `Fill_Pine_Mix`, `Fill_Dappled_1`, `Fill_Dappled_2`) for non-repetitive deep woods.
  - **Cols `0–2`, Row `3`:** **South Under-Canopy Trunk & Dark Shadow Skirt (`Skirt_W, Skirt_M, Skirt_E`)** — drawn beneath the south overhanging leaves (`SW, S, SE`) so Neo sees dark trunks and shaded forest floor grounding the wall.
  - **Layering Rule:** The south skirt and canopy body collide on Layer 1; the top 8 px of north-facing scalloped leaves render on an upper `CanopyOverlay` `TileMapLayer` (`z_index = 5`, above Neo) so walking right behind a southern tree-wall lets Neo's boots tuck naturally behind the treetops!

---

## 4. Readable 2D Terrain-Grid Format & Reusable `OverworldTerrain` Engine

To stop code-authored maps from defaulting to rigid `Rect2i` rectangles while still obeying the repo's **Code-First Godot** rule (no opaque binary TileMap byte arrays in `.tscn`), every overworld zone defines its terrain using **readable 2D character grids** parsed by a shared engine class: **`scripts/levels/overworld_terrain.gd`** (`class_name OverworldTerrain`).

### A. Multi-Layer 2D Grid Schema (`data/maps/<zone_id>.gd` or constants in the level script)
Every zone specifies `W × H` equal-length ASCII strings for 3 clean layers:

1. **`HEIGHT_MAP` (Elevation & Solid Canopy Mask):**
   - `0` = Valley floor (height `0`)
   - `1` = Walkable cliff terrace / rim (height `1`)
   - `2` = High cliff wall / mountain backdrop (height `2`)
   - `T` = Solid overlapping forest canopy wall (impassable; inherits adjacent ground height visually)
2. **`SURFACE_MAP` (Walkable Ground Material):**
   - `.` = Meadow grass (hashed variants + animated wildflowers)
   - `d` = Smooth rounded dirt path (`16-corner` vertex-matched)
   - `~` = Lively water (`16-corner` water + `WaterLife`). Works on **any height level (`0`, `1`, `2`)** so ponds and streams can sit on terraces and feed waterfalls; the lip cell of every `W` fall is also forced to `~` water.
   - `c` = Cobblestone plaza / village paving
   - `t` = Tilled soil (`16-corner` vertex-matched `overworld_soil_v3_16px.png`) for garden/crop plots
3. **`FEATURE_MAP` (Cliff-Face & Structural Stamps):**
   - `.` = None
   - `S` = Carved front-facing stairs (`1`–`3` consecutive `S` cells along a cliff's south lip auto-select `Single`, `L R`, or `L M R` and carve both face rows below; `overworld_cliffs_v3_16px.png` carves the steps directly into the stone face)
   - `W` = Waterfall source on a cliff's south lip. A run of `2` or `3` consecutive `W` cells spawns the matching-width fall (section 3.B) down the face + the matching splash at the water base, and leaves the lip open as flowing water so a stream above it feeds the fall cleanly. Over a 2-row face it uses the `2 × 2` / `3 × 2` fall; over a 4-row stacked face (`h = 2` straight onto `h = 0`) it uses the stepped `_tall` fall. A run of `1` or `4+` is a map error (`push_error`, no fall); wider rivers use two runs with a rock cell between them.
   - `G` = Open cliff-face cave grotto (center tile of a `3 × 2` south cliff face; auto-stamps `cave_open`, clears collision inside the 16 px doorway, and binds a `DoorTrigger` from the zone's `CAVES` dictionary)
   - `X` = Cracked cliff wall (center tile of a `3 × 2` south cliff face; stamps `cave_cracked` + interactable `[!]` hint / Region 2 breakable hook)
   - `B` = Bridge deck (walkable over `~` water; disables water collision on `B` cells; in `v3` builds `3 × 4` front or `4 × 3` side bridges with equal 34 px deck widths, and `5 × 2` / `3 × 4` in classic `v2`)

### B. Deterministic Autotiler & Collision Pipeline (`OverworldTerrain.build()`)
1. **Editor-Override Respect:** If the scene's `TileMapLayer` nodes already have hand-painted cells, `OverworldTerrain` skips painting tiles and only builds runtime collisions/features (matching `arthurs_house_16.gd`).
2. **Ground Pass (`Ground` layer, `z = -10`):** Paints grass, 16-corner smooth dirt, 16-corner tilled soil (`t`), 16-corner lively water (`~`, including on raised terraces and waterfall lips), and cobble plaza from `SURFACE_MAP`.
3. **Cliff & Face Pass (`Cliffs` layer, `z = -9`, `TerraceShadows` `z = -9`):**
   - Scans `HEIGHT_MAP` for every cell where `h > 0`, skipping the top rim on `W` waterfall lip cells so water pours over the edge cleanly.
   - Picks outer/inner top rim tiles automatically by inspecting all 8 neighbors (`neighbor_h >= h`).
   - Whenever `h(x, y) > h(x, y + 1)`, stamps the 2-row south cliff face on `(x, y + 1)` and `(x, y + 2)` (stacking 4 rows automatically where `h = 2` borders `h = 0` directly, or using `Tier-2 Base Shadow` on `TerraceShadows` where `h = 2` sits on `h = 1`).
   - Automatically selects `Face_In_L` / `Face_In_R` wherever an adjacent column steps inward.
4. **Feature Pass (`Features` / `YSort`):**
   - Carves `S` front stairs (replacing lip + 2 face rows).
   - Spawns `W` animated waterfalls + base splashes: group each lip row's `W` cells into runs, pick the sheet by run length (2/3) and face height (2/4 rows), place an `AnimatedSprite2D` at the run's left edge on the lip row, z just above `Cliffs`, and the splash on the first water row below. Collision: the fall's face cells stay solid like the rest of the face; no `LedgeEdge` along a `W` run.
   - Stamps `G` open cave arches (+ `DoorTrigger`) and `X` cracked cliff walls (+ `Signpost` / future `Breakable`).
   - Builds `B` bridges (`BridgeDeck` + `BridgeRails` collision + rails on `CanopyOverlay`).
5. **Forest Pass (`CanopyBase` `z = -8`, `CanopyOverlay` `z = 5` / `YSort`):**
   - In `v3` (`_forest_art()`), `T` cells paint the dark leafy floor (`overworld_canopy_v3_16px.png`) on `CanopyBase` and plant real animated tree sprites (`FOREST_TREES`) in staggered rows so trunks show along south borders (`static_forest = true` renders still sprites for editor previews).
   - In `v2`, resolves `T` cells via 8-neighbor convex+concave bitmask with shaded trunk skirts below south edges and northern leaf tips on `CanopyOverlay`.
6. **Automatic Collision, `LedgeEdge` & Height Query Generation:**
   - Merges horizontal/vertical runs of solid cliff faces, cliff rims (`CLIFF_GAP = 4 px`, `SIDE_GAP = 3 px`, `STEP_INSET = 10 px`), water banks (skipping `B` bridges), and canopy trunks into compact `StaticBody2D` rectangles (group `&"cliff"` on cliffs so peas and sight lines stop cleanly).
   - Auto-spawns `LedgeEdge` triggers along every unobstructed south-facing drop (`h = 1 → 0` or `h = 2 → 1`) that isn't covered by `S`, `W`, `G`, `X`, water, or buildings.
   - Exposes `terrain_height(world_pos: Vector2) -> int` directly from the grid + stair/face/water masks!

### C. 6-Region Biome Reuse Matrix
Every overworld region in Philadeia reuses `OverworldTerrain` unchanged—only swapping its regional tileset bundle:

| Region | Cliff Style | Solid Canopy / Wall Style | Water / Hazard Feature | Cliff-Face Features |
| :--- | :--- | :--- | :--- | :--- |
| **Prologue: Dawnhearth Field** | Sunlit warm-stone meadow cliffs | Lush Dawnhearth oak & blossom canopy | Mirror-Dawn Lake + north waterfall | Enterable Starter Grotto + cracked cliff wall |
| **1. Emerald Florawood** | Mossy root-draped forest cliffs | Deep emerald briar & giant-tree canopy | Forest streams & vine-chasm drops | Hollow-tree grottos + Overgrown Vine Shrine entrance |
| **2. Pyrecrag Caldera** | Terraced dark basalt & obsidian cliffs | Jagged volcanic crag ridges | Magma rivers & lavafalls | Star-Forge mine tunnels + axe-shatterable mineral walls |
| **3. Azureveil Loch** | Sea-carved coastal limestone cliffs | Coral-rock sea stacks & reed walls | Deep lakes, currents & tall waterfalls | Flooded sea grottos & behind-waterfall alcoves |
| **4. Cloudcrest & Howling Canyon** | Multi-tier red-rock canyon & cloud-spire cliffs | Sheer vertical sandstone mesas | Wind chasms & mountain cascades | High-altitude cave tunnels & cliffside eye-switches |
| **5. Eclipse Dual-Sanctum** | Ancient carved marble/moonstone terraces | Twilight cypress & temple walls | Reflective starlight pools | Day/Night hidden portals & Prism-lit alcoves |

---

## 5. Redesigned Dawnhearth Field — Cliff-Valley Blueprint (`68 × 44` Tiles)

This redesign preserves **every building, NPC, chest, Peapod encounter, and story beat** from [dawnhearth_field_blueprint.md](dawnhearth_field_blueprint.md) while transforming the map from a flat tree-bordered box into a **Moonshire × Minish Cap cliff-carved valley**.

### Key Structural Upgrades Over v1
1. **North 2-Tier Sunlit Cliff Backdrop (`rows 0–6`):** Tier 2 mountain walls step down to Tier 1 ledges directly behind Arthur's House, the Herbalist, the General Store, and the Rising Dawn Inn—anchoring Dawnhearth Village into a real valley.
2. **Dawn-Falls Waterfall feeding Mirror-Dawn Lake:** A 2-tile-wide waterfall (`W`) cascades down a north-central cliff spur into an organic, curved Mirror-Dawn Lake (with its bridged islet + Chest #3).
3. **Enterable Starter Cliff Grotto (`G`, NW Homestead Cove):** Carved directly into the north-west cliff face behind Arthur's yard/garden—leads into `scenes/levels/dawnhearth_cave_16.tscn`.
4. **Cracked Cliff Wall (`X`, SW Lookout Base):** Carved into the south-facing cliff face of Sunlit High Lookout, teasing Region 2's Axe / Ember Bomb-Censer (`[!]` flavor hint now).
5. **Organic Solid Forest Canopy Borders (`T`):** Jagged 2–4 tile deep canopy walls frame the west, south-west, south-east, and east borders, funneling cleanly into the **Whispering Woods East Gate** tunnel.
6. **Zero Diagonal Slopes — Pure Front-Facing Stairs + Ledge-Hop Loops:**
   - **Dawn-Blossom Overlook (NE Tier-1 Cliff Wall):** Wraps organically out of the north cliff backdrop (`cols 47–64`). Climb the 3-wide front steps from the village lane, battle the Blossom Peapod, open **Chest #1** (20 Sols), and **ledge-hop (`[E]`)** straight down onto the Whispering Woods approach!
   - **Sunlit High Lookout (SW Tier-1 Cliff Spur):** Wraps organically out of the western hillside (`cols 4–24`). Climb the 3-wide front steps on its east cove, fight the Sunband Peapod, claim **Chest #2** (30 Sols), and ledge-hop down to the southern trail (spotting the **Cracked Cliff Wall** right in its face!).
   - **Pine Ridge (SE Tier-1 Cliff Wall):** Frames the Whispering Woods approach from the south and curves into the eastern forest canopy—climb its 3-wide front steps from the Woodcutter's Hollow to scout the Acorn Peapod and shortcut back via ledge-hop.

### Master 2D Cliff-Valley Layout (`68 × 44` tiles — Schematic Macro Grid)
Legend: `2` = Tier-2 high cliff wall, `1` = Tier-1 walkable cliff terrace, `.` = Tier-0 valley grass, `d` = dirt road, `c` = village cobble square, `~` = Mirror-Dawn Lake/stream, `B` = wooden footbridge, `S` = 3-wide front carved stairs, `W` = animated waterfall, `G` = enterable cliff grotto, `X` = cracked cliff wall, `T` = solid forest canopy wall, `[H]` = buildings (`H1` Arthur, `H2` Herbalist, `H3` Store, `H4` Inn, `H5` Woodcutter).

```text
col: 00000000001111111111222222222233333333334444444444555555555566666666
     01234567890123456789012345678901234567890123456789012345678901234567
r00: TTTT222222222222222222222222222222222222222222222222222222222222TTTT
r01: TTT2222222222222222222222222222222222222222222222222222222222222TTTT
r02: TT222222111111111111122222222222222222222222111111111111111111222TTT
r03: TT222111111111111111111111111111111111111111111111111111111111122TTT
r04: TT111111111111111111111111111111111111111111111111111111111111112TTT
r05: TT111G11111111111111111111111111111111111111111111111111111111111TTT  <- G = Starter Cliff Grotto (cols 4-6)
r06: TT111...111...........1111111111111111111111111111111111111111111TTT  <- North cliff face behind village
r07: TT11..................[H1 Arthur]..[H2]..[H3 Store]..[H4 Inn]..111TT  <- Overlook Tier-1 terrace begins col 48
r08: TT11..[Grotto Cove]...[H1 Arthur]..[H2]..[H3 Store]..[H4 Inn]..111TT
r09: TT11..dddd.............[H1 Door]...[H2]..[H3 Store]..[H4 Inn]..111TT  <- Blossom Peapod + Chest #1 on Overlook
r10: TT11..d....ddddddddddddddddddddcccccccccccccccccdd.............111TT
r11: TT1...d...dddddddddddddddddddddcccccccccccccccccddd...SSS......111TT  <- Front steps up to Overlook (cols 54-56)
r12: TT....d...ddd..ddddd..........dcccccccccccccccccddd...SSS......111TT
r13: TT....ddddddd....dd...........dcccccccccccccccccdd....SSS..1111111TT  <- Overlook cliff face (ledge-hop down!)
r14: TT........dd.....dd..11111WW1111111...........dd......ddd...........  <- Waterfall (WW) pouring into Lake!
r15: TT..[Garden].....dd..11111WW1111111..ddd......dd......ddd...........
r16: TT..[Picket].....dd.....~~~~~~~~.....ddd.....dd......ddd............
r17: TT..[Box   ].....dd...~~~~~~~~~~~~...BBB.....dd......ddd............  <- Footbridge (BBB) to Islet
r18: TT..[Weeds ].....dd..~~~~~~~~~~~~~~..BBB.....dd......ddd............
r19: TT..[& Veg ].....dd..~~~~~~~~~~~~....BBB.....dd......ddd............
r20: TT..[Gate  ].....dd..~~~~~~~~..[Islet+Chest]~~dd.....ddddddddddddddd  <- Whispering Woods Road -> East Gate
r21: TT...............dd..~~~~~~~~..[Islet]~~~~~~~dd..[Peapods]dddddddddd  <- East Gate (col 63, canopy tunnel)
r22: TT...............dd..~~~~~~~~~~~~~~~~~~~~~~~~dd......ddddddddddddddd
r23: TT...............dd...~~~~~~~~~~~~~~~~~~~~~~.dd......ddd...[Paddock]
r24: TT111............dd....~~~~~~~~~~~~~~~~~~~~..dd......ddd..........TT
r25: TT11111..........dd......~~~~~~~~~~~~~~~~....dd......ddd.........TTT
r26: TT11111111.......dd........~~~~~~~~~~~~......dd......ddd........TTTT
r27: TT1111111111.....dddddddddddddddddddddddddddddd......ddd........TTTT
r28: TT111111111111...dd.......dd.............dd..........ddd...11111TTTT  <- Pine Ridge Tier-1 wall curves SE
r29: TT1111111111111..dd.......dd.............dd..........11111111111TTTT
r30: TT11111111111111111111....dd.............dd..........11111111111TTTT  <- Sunlit High Lookout (SW, cols 2-21)
r31: TT11111111111111111111....dd.............dd..........11111111111TTTT  <- Sunband Peapod + Chest #2 on Lookout
r32: TT11111111111111111111....dd.............dd..........11111111111TTTT
r33: TT11111111111111111111....dd.............dd..........11111111111TTTT
r34: TT11111111111111111111....dd.............dd..........1111SSS1111TTTT  <- Front steps to Pine Ridge
r35: TT11111111111111111111....dd.............dd..........1111SSS1111TTTT
r36: TT11111111X1111111SSS1....dd.............dd..[H5]....1111SSS1111TTTT  <- X = Cracked Cliff Wall; SSS = Lookout steps
r37: TT11111111X1111111SSS1....dd.............dd..[H5].........ddd....TTT  <- Woodcutter's Cottage (H5) in SE hollow
r38: TTT111111111111111SSS1....dd.............dd..[H5].........ddd....TTT  <- Acorn Peapod in Pine Hollow
r39: TTTT..............dddddddddd.............dddddddddddddddddddd....TTT
r40: TTTTT............................................................TTT
r41: TTTTTTT........................................................TTTTT
r42: TTTTTTTTTTT................................................TTTTTTTTT
r43: TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
```

### Zone Flow (Interconnected "Outdoor Rooms")
```mermaid
flowchart LR
    House["Arthur's House"] <--> Z1["1 Homestead Cove (North Cliff Backdrop)"]
    Z1 <-->|"NW Cliff Arch"| Cave["Starter Cliff Grotto (dawnhearth_cave_16.tscn)"]
    Z1 <--> Z2["2 Arthur's Weed Garden"]
    Z1 <--> Z3["3 Dawnhearth Village Square (Cliff-Backed Terrace)"]
    Z3 <-->|"3-wide Front Steps"| Z4["4 Dawn-Blossom Overlook (Tier 1 Ridge, Chest #1)"]
    Z4 -->|"One-Way Ledge Hop [E]"| Z6["6 Whispering Woods Approach"]
    Z3 <-->|"Waterfall & Footbridge"| Z5["5 Mirror-Dawn Lake & Islet (Chest #3)"]
    Z5 <--> Z6
    Z5 <-->|"3-wide Front Steps"| Z7["7 Sunlit High Lookout (Tier 1 Spur, Chest #2)"]
    Z7 -->|"One-Way Ledge Hop [E]"| Cracked["South Trail & Cracked Cliff Wall (Region 2 Teaser)"]
    Z5 <--> Z8["8 Woodcutter's Hollow & Pine Ridge (Front Steps + Ledge Hop)"]
    Z6 ==>|"Beat 2 Peapods -> Gate Opens"| Woods["Region 1: Emerald Florawood (Phase 2)"]
```

---

## 6. Starter Cliff Grotto Spec (`scenes/levels/dawnhearth_cave_16.tscn`)

Echoing the starter hidden caves of *A Link to the Past* and *Moonshire*, entering the NW cliff-face arch (`G`) transitions Neo into a cozy 1-screen subterranean grotto:
- **Size:** `14 × 10` interior tiles (`224 × 160` px + cutaway rock walls; fits on a single `320 × 180` screen framed by `#1b1926` dark void).
- **Atmosphere & Lighting:** Deep `CanvasModulate` (`Color(0.28, 0.26, 0.36, 1)`), illuminated primarily by **Ari's warm Whisp `PointLight2D`** (teaching players right away how Ari lights dark caves!) plus glowing dawn-crystal veins (`PointLight2D` soft ice-blue/gold shimmer) and a tiny underground puddle fed by the mountain spring.
- **Content & Payoff:**
  - 2–3 breakable cave pots/crates,
  - **1 Treasure Chest** (`&"dawnhearth_grotto_chest"`) granting **Star Ore ×1** (or 25 Sols + early lore tease for Arthur's forging) so exploring cliff faces is immediately rewarded,
  - Optional ancient **Phyllis Dawn Mural** plaque (`Signpost`) hinting at the Twin Dawn folklore before the main quest begins.
- **Exit:** South cave archway `DoorTrigger` returning Neo cleanly to `dawnhearth_field.tscn` (`from_grotto` spawn right outside the cliff arch, facing `down`).

---

## 7. Implementation Checklist (Next Phases)

1. **Art Kit (`assets/tilesets/overworld_16px/`):** Build & QA `overworld_cliffs_16px.png`, `anim_cliff_waterfall_4f.png`, `anim_waterfall_splash_4f.png`, `cliff_caves_16px.png`, and `overworld_canopy_16px.png` + update `manifest.json` and render a preview mockup.
2. **Engine (`scripts/levels/overworld_terrain.gd`):** Implement the reusable 2D grid parser, 8-neighbor convex/concave cliff & canopy autotiler, feature stamper (`S`, `W`, `G`, `X`, `B`), automatic collision/`LedgeEdge` builder, and multi-tier `terrain_height(pos)`.
3. **Dawnhearth Rebuild + Grotto (`scripts/levels/dawnhearth_field.gd`, `scenes/levels/dawnhearth_cave_16.tscn`):** Port Dawnhearth Field onto `OverworldTerrain` (retiring `StairSlope` from the field), wire the enterable starter cliff grotto and cracked wall teaser, update `tests/verify_field.gd`, and regenerate `docs/images/dawnhearth_field_map.png`.
