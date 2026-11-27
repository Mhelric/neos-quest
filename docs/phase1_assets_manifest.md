# Phase 1 Assets Manifest

> [!NOTE]
> **Legacy 64 px demo (tag `legacy-64px-demo`).** These grids, cell sizes and anchors are for the 64 px assets. The 16 px reboot (`docs/reboot_plan.md`, master plan section 7.B) uses new sizes. A 16 px manifest replaces this one in reboot step R3. Until then, the 16 px placeholders are listed in `docs/reboot_plan.md` section 10.

Exact paths, grid layouts, frame counts, and recommended FPS for every Phase 1 production asset currently in the repository.

> **Shared Directional Convention (All 3-Row Character & Enemy Sheets):**
> - **Row 0:** Facing **Down**
> - **Row 1:** Facing **Up**
> - **Row 2:** Facing **Right** *(mirror horizontally with `flip_h = true` for **Left**)*
> - Grounded feet align at `y = 61` inside every `64 × 64` cell.

---

## 1. Neo (Player — Layered Weapon-Socket Body Sheets)

| File | Sheet Size | Grid (`Cols × Rows`) | Cell Size | Recommended FPS | Notes |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `assets/sprites/characters/neo_idle_64x64.png` | `384 × 192` | `6 × 3` | `64 × 64` | `5–6` | Zero-shimmer breathing + eye blink |
| `assets/sprites/characters/neo_walk_64x64.png` | `512 × 192` | `8 × 3` | `64 × 64` | `9.5–10` | 8-frame articulated stride + cape wave |
| `assets/sprites/characters/neo_run_64x64.png` | `512 × 192` | `8 × 3` | `64 × 64` | `13–14` | 8-frame sprint with arm swing & traveling cape flutter |
| `assets/sprites/characters/neo_swing_64x64.png` | `320 × 192` | `5 × 3` | `64 × 64` | `14–16` | Full-body twisting/lunging weaponless slash |
| `assets/sprites/characters/neo_block_64x64.png` | `128 × 192` | `2 × 3` | `64 × 64` | — | Col 0 = Guard hold, Col 1 = Parry thrust |
| `assets/sprites/characters/neo_shield_walk_64x64.png` | `512 × 192` | `8 × 3` | `64 × 64` | `7–8` | Guard upper body locked + 8-frame stepping legs (for slow `SHIELD_HOLD` movement) |
| `assets/sprites/characters/neo_roll_64x64.png` | `640 × 192` | `10 × 3` | `64 × 64` | `18–20` | Grounded 360° dodge roll (zero floating) |
| `assets/sprites/characters/neo_sit_64x64.png` | `128 × 192` | `2 × 3` | `64 × 64` | `3` | Bent-knee seated breathing idle (Down/Up/Right) |
| `assets/sprites/characters/neo_sleep_64x64.png` | `128 × 64` | `2 × 1` | `64 × 64` | `2` | Peaceful closed-eye sleeping breathing idle |
| `assets/sprites/portraits/ari_portrait_64x64.png` | `384 × 64` | `6 × 1` | `64 × 64` | — | 6 dialogue moods: `neutral, happy, angry, surprised, sad, embarrassed` *(NPCs/companions only; Neo uses no mood portrait sheet)* |

### Socket Anchors & Standalone Weapons / VFX
- **Anchors JSON:** `data/neo_socket_anchors.json` (`cell_size`, `pivot_foot`, `sword_pivot`, `shield_pivot`, `walk_back_socket`, `swing_hand_socket`, `block_shield_socket`)
- `assets/sprites/weapons/sword_starlight_tier1.png` — `32 × 32` (`1 × 1`, hilt pivot `16, 25`)
- `assets/sprites/weapons/sword_sheathed_back.png` — `32 × 32` (`1 × 1`, diagonal scabbard for `BackSocket`)
- `assets/sprites/weapons/shield_winged_star.png` — `96 × 32` (`3 × 1`: Col 0 = Front, Col 1 = Back, Col 2 = Side)
- `assets/vfx/vfx_slash_arc.png` — `256 × 64` (`4 × 1`, `64 × 64` frames, pale-blue Starlight crescent)
- `assets/vfx/vfx_parry_ring.png` — `192 × 48` (`4 × 1`, `48 × 48` frames, golden-white parry shockwave)

---

## 2. Peapod Enemy & Pea Projectile

| File | Sheet Size | Grid (`Cols × Rows`) | Cell Size | Recommended FPS | Notes |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `assets/sprites/enemies/peapod_idle_64x64.png` | `384 × 192` | `6 × 3` | `64 × 64` | `6` | Consistent 4-leg spider-vine Peapod breathing + eye glint on Col 4 |
| `assets/sprites/enemies/peapod_scuttle_64x64.png` | `384 × 192` | `6 × 3` | `64 × 64` | `11–12` | 4-leg alternating diagonal spider-vine gait |
| `assets/sprites/enemies/peapod_spit_64x64.png` | `320 × 192` | `5 × 3` | `64 × 64` | `10–12` | 0: Inhale/Brace, 1: Peak Puff (parry cue), 2: Spit Burst (zero edge clip), 3: Recoil, 4: Settle |
| `assets/sprites/enemies/peapod_stunned_64x64.png` | `384 × 192` | `6 × 3` | `64 × 64` | `9` | Slumped 4-leg splayed dizzy wobble + 3D orbiting yellow stars |
| `assets/sprites/enemies/pea_projectile_16x16.png` | `64 × 32` | `4 × 2` | `16 × 16` | `12` | Row 0 = Normal lime-gold seed; Row 1 = Parried Starlight blue seed |

---

## 3. Arthur's Yard Terrain TileSet (`32 × 32`)

- **File:** `assets/tilesets/arthurs_yard_tileset_32x32.png` (`384 × 256`, `12 × 8` tiles of `32 × 32`)
- **Layering Design:** Paint Meadow Grass on `TileMapLayer 0 (Ground)`, and paint Dirt Path, 4-Sided Cliff Plateau, and Lotus Pond on `TileMapLayer 1 (Features)` — all feature outer margins are transparent so painterly meadow grass shows cleanly underneath with zero tile seams.

| Atlas Coords (`Cols, Rows`) | Contents |
| :--- | :--- |
| `Cols 0–2, Rows 0–2` | Seamless `3 × 3` Painterly Meadow Grass (`96 × 96` toroidal tileable macro-block) |
| `Cols 3–5, Rows 0–2` | Transparent-edge `3 × 3` Feathery Warm Dirt Path Island |
| `Cols 6–8, Rows 0–2` | Transparent-edge `3 × 3` Complete 4-Sided Rooted Elevated Cliff Plateau (NW/N/NE/W/Center/E/SW/S/SE) |
| `Cols 9–11, Rows 0–2` | Transparent-edge `3 × 3` Crystal-Clear Sunlit Lotus Pond |
| `Cols 0–3, Row 3` | 4-Frame Animated Sparkling Turquoise Water Center (`4 FPS`) |
| `Col 4, Row 3` | Horizontal 1-Tile Dirt Road |
| `Col 5, Row 3` | Vertical 1-Tile Dirt Road |
| `Col 6, Row 3` | Dirt Clearing Bottom-Open Connector |
| `Col 7, Row 3` | Dirt Clearing Top-Open Connector |
| `Col 8, Row 3` | Pure Warm Ochre Dirt Filler |
| `Cols 0–2, Rows 4–6` | **Seamless `3 × 3` Dirt Path Terrain Block** (`NW/N/NE`, `W/Center/E`, `SW/S/SE`) with feathered grass fringe on transparent outer margins — tiles seamlessly in both axes for paths `≥ 2` tiles wide |
| `Cols 3–4, Rows 4–5` | **Seamless `2 × 2` Dirt Path Inner Corners** for Godot Terrain L-bends & T-junctions: `(3,4)` = inner SE (grass at bottom-right), `(4,4)` = inner SW (grass at bottom-left), `(3,5)` = inner NE (grass at top-right), `(4,5)` = inner NW (grass at top-left) |

---

## 4. Arthur's Cottage & Interactive Yard Props (`assets/tilesets/`)

- **Standalone Cottage (Legacy Small):** `assets/tilesets/arthurs_cottage.png` (`156 × 138` RGBA)
- **Standalone Large Cottage (Superseded Soft v1):** `assets/tilesets/arthurs_cottage_large.png` (`254 × 211` RGBA, replaced by crisp 1:1 `assets/tilesets/buildings/dawnhearth_arthurs_cottage.png` below)

### Dawnhearth Village Buildings (`assets/tilesets/buildings/`)
Native 1:1 pixel art at Neo's density (`<= 48` colors, crisp `1 px #181822` outlines, upper-left lighting, `<= 14 px` cobblestone doorstep, zero anti-aliasing or magenta fringe — brief: `docs/art_requests_houses.md`).

| File | PNG Size | Door Centre X | Door Width | Foot Line Y | Wall Rect (`x, y, w, h`) | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `assets/tilesets/buildings/dawnhearth_arthurs_cottage.png` | `304 × 231` | `86` | `46` | `215` | `(15, 130, 281, 86)` | Replaces `arthurs_cottage_large.png`. `34` colors, 5/5 QA (`dark_border=100%`). Inner door `46 × 71`, doorstep `13 px` deep (`y=216..228`). Roof rect `(2, 2, 300, 128)`. Left porch wing `(15, 130, 146, 86)`; right recessed wing `(161, 130, 135, 78)` (bottom `y=207`). |
- **Mature Pine & Spruce Trees Atlas (Claude Yard Brief #3):** `assets/tilesets/arthurs_yard_trees.png` (`140 × 136` RGBA, `2.5×` Neo's height, foot at bottom-center):
  - `pine_mature`: `(4, 4, 61, 128)` (4-frame animated sway strip: `assets/tilesets/animated/pine_mature_sway_4f.png`, `268 × 128`, `4 × 1` of `67 × 128`, `3.8 FPS`)
  - `spruce_mature`: `(69, 4, 67, 128)` (4-frame animated sway strip: `assets/tilesets/animated/spruce_mature_sway_4f.png`, `292 × 128`, `4 × 1` of `73 × 128`, `3.8 FPS`)
- **Complete Props Atlas:** `assets/tilesets/arthurs_yard_props.png` (`448 × 320` RGBA — soft colored outlines, base grass tufts tucked around every grounded prop)

| Prop Name | Atlas Rect (`x, y, w, h`) | Notes |
| :--- | :---: | :--- |
| `arthurs_cottage` | `4, 6, 156, 138` | Also saved standalone as `arthurs_cottage.png` |
| `oak_tree` | `172, 24, 100, 118` | Warm-gold to cool-teal layered woodland oak |
| `pine_sapling` | `288, 80, 38, 58` | Young woodland pine with base grass |
| `mossy_stump` | `344, 106, 38, 32` | Rooted cut tree stump |
| `tall_grass` / `tall_grass_cut` | `8, 165, 38, 41` / `54, 189, 28, 17` | Slashable grass intact & cut stubble |
| `berry_bush` / `berry_bush_cut` | `96, 167, 40, 39` / `144, 170, 36, 36` | Slashable bush intact & cut stump |
| `wood_crate` / `wood_crate_broken` | `192, 168, 30, 38` / `230, 177, 37, 29` | Smashable crate intact & broken planks |
| `clay_pot` / `clay_pot_broken` | `280, 173, 27, 33` / `316, 180, 38, 26` | Smashable pot intact & ceramic shards |
| `fence_rail_horiz` | `8, 277, 56, 27` | Horizontal 2-rail ranch fence |
| `fence_picket_horiz` | `72, 277, 54, 27` | Horizontal wooden picket fence |
| `fence_post` | `134, 277, 15, 27` | Single fence post / junction |
| `fence_vert` | `156, 258, 15, 46` | Vertical orthogonal fence segment |
| `signpost` | `184, 255, 33, 49` | Readable yard wooden sign (`Layer 8` interactable) |
| `training_dummy` | `228, 248, 38, 56` | Slashable practice dummy in Arthur's yard |
| `boulder_tall` / `boulder_flat` / `boulder_small` | `278, 266, 38, 38` / `324, 272, 38, 32` / `370, 285, 23, 19` | 3 mossy boulders |
| `wildflower_cluster` | `402, 275, 28, 29` | Vibrant yard flower cluster |

### 32 × 32 Grid-Aligned Joining Fence Kit (`assets/tilesets/arthurs_yard_fences_32x32.png`)
- **Sheet Size:** `352 × 64` (`11 × 2` grid of `32 × 32` tiles; **Row 0 = Rail Fence**, **Row 1 = Picket Fence**)
- **Seamless Grid Join Convention:** Every piece aligns to the exact `32 px` tile center (`x = 16`, horizontal rails `y = 12..15` & `21..24`, vertical 3/4 side rails `x = 13..19` spanning `y = 0..31`, bottom-center foot at `(16, 31)`).

| Col | Piece Name | Connections | Atlas Rect (Rail / Picket) |
| :-: | :--- | :---: | :---: |
| `0` | `horiz` | W + E | `(0, 0, 32, 32)` / `(0, 32, 32, 32)` |
| `1` | `vert` | N + S (3/4 vertical side rail + mid post) | `(32, 0, 32, 32)` / `(32, 32, 32, 32)` |
| `2` | `end_post` | Standalone / terminal post | `(64, 0, 32, 32)` / `(64, 32, 32, 32)` |
| `3` | `corner_nw` | E + S | `(96, 0, 32, 32)` / `(96, 32, 32, 32)` |
| `4` | `corner_ne` | W + S | `(128, 0, 32, 32)` / `(128, 32, 32, 32)` |
| `5` | `corner_sw` | E + N | `(160, 0, 32, 32)` / `(160, 32, 32, 32)` |
| `6` | `corner_se` | W + N | `(192, 0, 32, 32)` / `(192, 32, 32, 32)` |
| `7` | `t_south` | W + E + S | `(224, 0, 32, 32)` / `(224, 32, 32, 32)` |
| `8` | `t_north` | W + E + N | `(256, 0, 32, 32)` / `(256, 32, 32, 32)` |
| `9` | `gate_closed` | W + E hinged closed wooden gate + iron latch | `(288, 0, 32, 32)` / `(288, 32, 32, 32)` |
| `10` | `gate_open` | W + E gate swung open inward (walkable center) | `(320, 0, 32, 32)` / `(320, 32, 32, 32)` |

### Animated Nature Sway Strips (`assets/tilesets/animated/`)
- `assets/tilesets/animated/oak_tree_sway_4f.png` (`416 × 118`, `4 × 1` of `104 × 118`, `3.6 FPS`)
- `assets/tilesets/animated/pine_mature_sway_4f.png` (`268 × 128`, `4 × 1` of `67 × 128`, `3.8 FPS`)
- `assets/tilesets/animated/spruce_mature_sway_4f.png` (`292 × 128`, `4 × 1` of `73 × 128`, `3.8 FPS`)
- `assets/tilesets/animated/pine_sapling_sway_4f.png` (`168 × 58`, `4 × 1` of `42 × 58`, `4.0 FPS`)
- `assets/tilesets/animated/tall_grass_sway_4f.png` (`168 × 41`, `4 × 1` of `42 × 41`, `4.4 FPS`)
- `assets/tilesets/animated/berry_bush_sway_4f.png` (`176 × 39`, `4 × 1` of `44 × 39`, `3.8 FPS`)
- `assets/tilesets/animated/wildflowers_sway_4f.png` (`128 × 29`, `4 × 1` of `32 × 29`, `4.6 FPS`)

---

## 5. Phase 1 HUD & UI Pack (`assets/ui/`)

| File | Sheet Size | Grid (`Cols × Rows`) | Cell Size | Contents |
| :--- | :---: | :---: | :---: | :--- |
| `assets/ui/hud_hearts_16x16.png` | `64 × 16` | `4 × 1` | `16 × 16` | Col 0: Full Ruby, Col 1: Half, Col 2: Empty Socket, Col 3: Golden Dawn Heart |
| `assets/ui/hud_energy_bar.png` | `96 × 48` | `1 × 3` | `96 × 16` | Row 0: Gold Frame + Prism Gem, Row 1: Starlight Blue Fill (`x=13..91`), Row 2: Low-Energy Amber Fill |
| `assets/ui/hud_sol_coin_16x16.png` | `64 × 16` | `4 × 1` | `16 × 16` | 4-frame spinning crystal-gold Sol gem (HUD counter & in-world drop, `8 FPS`) |
| `assets/ui/hud_item_slot_32x32.png` | `96 × 32` | `3 × 1` | `32 × 32` | Col 0: Standard Gold Slot, Col 1: Active Starlight Glow Slot, Col 2: Secondary Tool Slot |
| `assets/ui/hud_prompt_icons_16x16.png` | `64 × 16` | `4 × 1` | `16 × 16` | Col 0: `[E]` Key, Col 1: `(A)` Gamepad, Col 2: One-Way Ledge Hop Arrow, Col 3: `[!]` Inspect Bubble |

---

## 6. Arthur's Blacksmith House Interior (`assets/tilesets/`)

### Interior Terrain TileSet (`32 × 32`)
- **File:** `assets/tilesets/arthurs_interior_tileset_32x32.png` (`384 × 256`, `12 × 8` tiles of `32 × 32`)

| Atlas Coords (`Cols, Rows`) | Contents |
| :--- | :--- |
| `Cols 0–2, Rows 0–2` | Seamless `3 × 3` Honey-Oak Wooden Floorboards (`96 × 96` vignette-free toroidal planks) |
| `Cols 3–4, Rows 0–1` | North Interior Wall — Plain Timber & Cream Plaster Bay (`64 × 64`) |
| `Cols 5–6, Rows 0–1` | North Interior Wall — Plain Plaster Bay Variant (`64 × 64`) |
| `Cols 7–8, Rows 0–1` | North Interior Wall — Glowing Sunlit Window Bay (`64 × 64`) |
| `Cols 9–11, Rows 0–2` | Cobblestone Blacksmith Hearth Floor Pad (`96 × 96`, `3 × 3` bordered stone) |
| `Cols 0–10, Row 3` | Dark-Oak Interior Cutaway Room Borders: `0: NW`, `1: North Cap`, `2: NE`, `3: West`, `4: East`, `5: SW`, `6: South`, `7: SE`, `8: Exit Door Left Jamb`, `9: Exit Door Right Jamb`, `10: Room Void` |

### Interior Blacksmith Props & Equipment Chest Atlas
- **File:** `assets/tilesets/arthurs_interior_props.png` (`384 × 256` RGBA — soft colored outlines, zero pink halo)

| Prop Name | Atlas Rect (`x, y, w, h`) | Notes |
| :--- | :---: | :--- |
| `blacksmith_forge` | `6, 6, 86, 90` | Stone fireplace/forge with glowing embers & bellows (pair with `PointLight2D`) |
| `anvil_stump` | `100, 55, 39, 41` | Iron blacksmith anvil on oak stump |
| `quench_barrel` | `146, 60, 28, 36` | Wooden water quench barrel |
| `weapon_rack` | `182, 46, 58, 50` | Oak rack holding swords & blacksmith hammers |
| `chest_closed` | `250, 40, 48, 56` | Matched `48 × 56` cell — Dawn Star clasp closed state |
| `chest_open` | `302, 40, 48, 56` | Matched `48 × 56` cell — lid open with warm golden interior glow (zero position jitter!) |
| `neos_bed` | `8, 114, 52, 70` | Neo's oak bed with blue-and-cream quilt |
| `blueprint_table` | `70, 125, 48, 59` | Worktable with sword blueprint & glowing lantern |
| `stool_left` / `stool_right` | `126, 159, 20, 25` / `152, 159, 20, 25` | Standalone wooden stools |
| `bookshelf` | `182, 120, 46, 64` | Tall oak bookcase filled with scrolls & tomes |
| `nightstand` | `236, 148, 31, 36` | Small bedside oak dresser |
| `exit_doormat` | `278, 160, 42, 24` | Wooden doorway exit threshold (`Layer 8` scene door trigger) |
| `woven_rug` | `8, 198, 92, 50` | Warm red-and-gold fringed floor rug (draw on floor layer beneath Y-sorted characters) |

---

## Status: **Phase 1 Art Pack — 100% COMPLETE!**
All **25 production PNG assets** + `data/neo_socket_anchors.json` are verified and ready for Claude Code to build the playable Phase 1 Vertical Slice.
