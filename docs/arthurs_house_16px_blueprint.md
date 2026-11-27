# Arthur's House (16 px) — L-Shaped Interior Blueprint

> **Purpose:** Implementation blueprint for Claude Code to build the 16 px version of Arthur's House (`arthurs_house`) using the finalized 16 px interior tileset, props, shared overworld breakables/chest, and Arthur Option B sprites.  
> **Viewport Fit:** `256 × 176` px total (including 1-tile cutaway borders) — fits natively inside the `320 × 180` viewport on a single screen with dark void framing (`#1b1926`) and zero camera clipping.

---

## 1. Exterior-to-Interior L-Shape Correspondence

Matches the twin-wing exterior sprite [`assets/tilesets/buildings_16px/arthurs_house_16px.png`](../assets/tilesets/buildings_16px/arthurs_house_16px.png) (`144 × 116`):

| Exterior Feature (`arthurs_house_16px.png`) | Interior Mapping (`TILE = 16 px`) |
| :--- | :--- |
| **West (Left) Deeper Gable Wing** with front arched doorway (`door_center_x = 44`) | **West Living & Entry Wing:** `cols 0..6`, `rows 0..8` (`7 × 9` tiles = `112 × 144` px). South front doorway at `cols 2..3, row 9`. |
| **East (Right) Recessed Forge Wing** with stone chimney on far right (`x = 104..128`) & front window | **East Blacksmith Forge Wing:** `cols 7..13`, `rows 0..5` (`7 × 6` tiles = `112 × 96` px). Recessed `3` tiles northward (`cols 7..13, rows 6..8` are dark `VOID`), forming the **L-shape**. |
| **Exterior Right-Side Stone Chimney** | **North-East Roof-Connected Forge & Chimney** (`anim_forge_chimney_full_4f.png`) anchored at `cols 11..13, rows -1..3`, locking flush into the north cutaway ceiling beam. |
| **Anvil Sign Beside Door** | **Equipment Chest + Anvil Workshop** directly visible from the entry foyer. |

---

## 2. Tile Grid & Coordinate System

- **Tile size:** `16 × 16` px (`TILE = 16`).
- **Interior coordinate origin:** `(0, 0)` = top-left of north wall in West Wing.
- **Walkable floor rows:**
  - **West Wing (`cols 0..6`):** `rows 2..8` (`y = 32..144`)
  - **East Wing (`cols 7..13`):** `rows 2..5` (`y = 32..96`)
- **North wall:** `rows 0..1` across `cols 0..13` (`y = 0..32`, player feet stop at `y = 34`).
- **Cutaway borders:** `row -1`, `col -1`, `col 14` (east wing), `row 6` (`cols 7..14` south wall of east wing), `col 7` (`rows 6..9` east wall of lower west wing), and `row 9` (`cols -1..7` south wall of west wing with doorway at `cols 2..3`).

### Master ASCII Layout (`x = -1..14`, `y = -1..9`)

```text
col:  -1  0  1  2  3  4  5  6  7  8  9 10 11 12 13 14
row
-1:   NW  N  N  N  N  N  N  N  N  N  N  N  R  R  R NE   <- R = Forge chimney top locks into N beam
 0:    W Wp Wp Ww Ww Wv Wv Wp Wp Wv Wv Wp Wp Wp Wp  E   <- North wall top row (7 bays of 2x2)
 1:    W Wp Wp Ww Ww Wv Wv Wp Wp Wv Wv Wp Wp Wp Wp  E   <- North wall bottom row (wainscoting)
 2:    W  .  .  .  .  .  .  .  .  .  .  H  H  H  h  E   <- Floor starts; H/h = cobblestone hearth
 3:    W  .  .  .  .  .  .  .  .  .  .  H  H  H  h  E   <- Main east-west walkway
 4:    W  .  .  .  .  .  .  .  .  .  .  H  H  H  h  E   <- Living rug (west) / Arthur + Anvil (east)
 5:    W  .  .  .  .  .  .  .  .  .  .  .  .  .  .  E   <- South walkable lane of East Forge Wing
 6:    W  .  .  .  .  .  .  . SE  S  S  S  S  S  S SE   <- L-shape inner cutout! (cols 7..14)
 7:    W  .  .  .  .  .  .  .  E  V  V  V  V  V  V  V   <- West Entry Wing continues south
 8:    W  .  .  .  .  .  .  .  E  V  V  V  V  V  V  V   <- Doormat at (2..3, 8); Chest at (5, 7)
 9:   SW  S  S DL DR  S  S  S SE  V  V  V  V  V  V  V   <- South Front Door at cols 2..3
```

### Tile Legend → `interior_tileset_16px.png` (`res://assets/tilesets/interior_16px/interior_tileset_16px.png`)

All atlas coordinates come from [`assets/tilesets/interior_16px/manifest.json`](../assets/tilesets/interior_16px/manifest.json):

| Symbol | Meaning | Atlas Coord(s) (`Vector2i`) | Layer |
| :---: | :--- | :--- | :--- |
| `.` | Smooth honey-oak floorboards | `Vector2i(x % 3, y % 3)` (`0..2, 0..2`) | `Floor` |
| `H` | Cobblestone hearth `3×3` pad (`cols 10..12, rows 2..4`) | `Vector2i(9 + (x - 10), y - 2)` (`9..11, 0..2`) | `Floor` |
| `h` | Hearth stone extension (`col 13, rows 2..4`) | `Vector2i(11, 3)` (`hearth_cobble_fill`) | `Floor` |
| `Wp` | North wall bay — plain plaster (`2×2`) | `Vector2i(3, 0)` origin (`3..4, 0..1`) | `Walls` |
| `Wv` | North wall bay — Tudor knee-brace + dried herbs (`2×2`) | `Vector2i(5, 0)` origin (`5..6, 0..1`) | `Walls` |
| `Ww` | North wall bay — glowing cottage window (`2×2`) | `Vector2i(7, 0)` origin (`7..8, 0..1`) | `Walls` |
| `NW/N/NE` | Top cutaway border | `(0,3)` / `(1,3)` / `(2,3)` | `Walls` |
| `W / E` | Side cutaway borders | `(3,3)` / `(4,3)` | `Walls` |
| `SW/S/SE` | Bottom cutaway borders | `(5,3)` / `(6,3)` / `(7,3)` | `Walls` |
| `DL / DR` | South doorway jambs (paint oak floor underneath on `Floor`!) | `(8,3)` / `(9,3)` | `Walls` |
| `V` | Dark room surround void (`#1b1926`) | `(10,3)` (also pad outer screen ring `-6..20, -6..15`) | `Walls` |
| `R` | Chimney roof-beam slot (`cols 11..13, row -1`) | Paint `border_n` `(1,3)` underneath; `anim_forge_chimney_full_4f.png` locks flush over it (or use `chimney_roof_connector_3x1` at `(6..8, 2)` if customizing height) | `Walls` / `YSort` |

> **Inner L-Corner Note at `(7, 6)`:** Tile `(7, 6)` joins `border_s` going east (`cols 8..13, row 6`) with `border_e` going south (`col 7, rows 7..8`). Place `border_se` `(7, 3)` at `(7, 6)` (top-left timber corner fills the exact `5×5` intersection pixel-for-pixel!).

### North Wall Bays (`WALL_BAYS`, 7 bays west → east covering `cols 0..13`)

```gdscript
const WALL_BAYS: Array[Vector2i] = [
    Vector2i(3, 0),  # cols 0..1  — Bedroom nook (plain, Bed headboard sits here)
    Vector2i(7, 0),  # cols 2..3  — Glowing cottage window above Nightstand & Clock
    Vector2i(5, 0),  # cols 4..5  — Tudor knee-brace + herbs behind Bookshelf
    Vector2i(3, 0),  # cols 6..7  — Plain bay for Wall Shelf / transition to Workshop
    Vector2i(5, 0),  # cols 8..9  — Tudor knee-brace behind Weapon Rack & Wall Sconce
    Vector2i(3, 0),  # cols 10..11 — Plain bay flanking Forge left side
    Vector2i(3, 0),  # cols 12..13 — Plain bay behind Roof-Connected Blacksmith Forge
]
```

---

## 3. Wall Collision Rects (`StaticBody2D`, pixel space)

All rects assume `TILE = 16`, room origin `(0, 0)`, door opening centered at `x = 48` (`x = 40..56`, matching `DL`/`DR` inner gap):

```gdscript
const WALL_COLLISION_RECTS: Array[Rect2] = [
    Rect2(-32, -32, 288, 66),   # North wall (cols 0..13; player feet stop at y = 34)
    Rect2(-32,   0,  34, 176),  # West outer wall (x <= 2)
    Rect2(222,   0,  34, 112),  # East outer wall of Forge Wing (x >= 222, rows 0..5)
    Rect2(110,  96, 146,  64),  # L-shape south-east cutout block (cols 7..13, rows 6..8; feet stop at y = 96 & x = 110)
    Rect2(-32, 144,  72,  32),  # South wall of West Wing, left of door (x = -32..40)
    Rect2( 56, 144,  88,  32),  # South wall of West Wing, right of door (x = 56..144)
    Rect2( 32, 160,  32,  16),  # Backstop behind south doorway trigger
]
```

---

## 4. Object, Fixture & Arthur NPC Placement Plan

Coordinate convention:
- **Floor-flat props (`z_index < 0`):** position = top-left or center as noted, no collision.
- **Y-sorted props & characters (`YSort` child, `y_sort_enabled = true`):** position = **bottom-center foot anchor `(foot_x, foot_y)`** so Neo walks cleanly behind and in front of every table, anvil, bed, barrel, and Arthur!
- **Wall-mounted props:** placed on `WallDecor` layer (`z_index = 0`, below Y-sorted characters), no collision.

### A. Architectural & Living Animated Fixtures

| Node Name | Asset Path | Size / Anim | Position `(x, y)` | Layer / Sort | Collision Box (local to pos) | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `Forge` | `res://assets/tilesets/interior_16px/anim_forge_chimney_full_4f.png` | `48×64`, `4f @ 8 FPS` loop | Foot `(200, 54)` *(top-left `176, -10`)* | `YSort` | `Rect2(-22, -22, 44, 22)` | Top collar (`y = -5..-1`) locks flush into `row -1` cutaway beam; chimney aligns with exterior right wing |
| `Cauldron` | `res://assets/tilesets/interior_16px/anim_cauldron_stew_4f.png` | `20×20`, `4f @ 6 FPS` loop | Foot `(166, 52)` | `YSort` | `Rect2(-8, -10, 16, 10)` | Bubbling hearth stew pot left of Forge |
| `QuenchTub` | `res://assets/tilesets/interior_16px/anim_quench_tub_4f.png` | `20×20`, `4f @ 5 FPS` loop | Foot `(206, 80)` | `YSort` | `Rect2(-8, -10, 16, 10)` | Steaming blacksmith quench water tub right of Anvil |
| `WallSconce` | `res://assets/tilesets/interior_16px/anim_wall_candle_sconce_4f.png` | `12×16`, `4f @ 6 FPS` loop | Center `(158, 18)` | `WallDecor` | None | Warm candle sconce on north wall beside Forge |
| `WallClock` | `res://assets/tilesets/interior_16px/anim_wall_clock_4f.png` | `12×20`, `4f @ 4 FPS` loop | Center `(56, 18)` | `WallDecor` | None | Pendulum wall clock between Window & Bookshelf |
| `TableLantern` | `res://assets/tilesets/interior_16px/anim_table_lantern_4f.png` | `16×16`, `4f @ 6 FPS` loop | Child of `WorkTable`, local `(-8, -14)` | Child of `WorkTable` | None | Sits on left corner of drafting table next to blueprint |
| `EquipmentChest` | `res://assets/tilesets/overworld_16px/anim_chest_open_4f.png` | `20×20`, `4f @ 8 FPS` once | Foot `(88, 122)` | `YSort` | `Rect2(-9, -12, 18, 12)` | **Shared overworld chest**; grants Starlight Sword + Winged Star Shield |
| `CrateSW` | `res://assets/tilesets/overworld_16px/anim_box_break_4f.png` | `24×24`, `4f @ 12 FPS` once | Foot `(14, 118)` | `YSort` | `Rect2(-7, -10, 14, 10)` | Breakable oak crate (`f0` intact, `f3` `flat_on_floor`) |
| `BarrelSW` | `res://assets/tilesets/interior_16px/anim_barrel_break_4f.png` | `24×24`, `4f @ 12 FPS` once | Foot `(14, 136)` | `YSort` | `Rect2(-7, -10, 14, 10)` | Breakable iron-hooped barrel (`f0` intact, `f3` `flat_on_floor`) |

### B. Static Furniture & Workshop Props (`res://assets/tilesets/interior_16px/interior_props_static_16px.png`)

| Node Name | Atlas Key | Region `[x, y, w, h]` | Foot Position `(x, y)` | Layer / Sort | Collision Box (local) | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `HearthRug` | `rug` | `[2, 44, 48, 32]` | Center `(64, 88)` | `FloorDecor` (`z = -2`) | None | Centered under Work Table & seats in West Wing |
| `Doormat` | `doormat` | `[56, 44, 24, 12]` | Center `(48, 138)` | `FloorDecor` (`z = -2`) | None | Directly inside south front doorway (`cols 2..3`) |
| `Bed` | `bed` | `[2, 2, 24, 34]` | Foot `(16, 62)` | `YSort` | `Rect2(-11, -28, 22, 28)` | Vertical bed in NW alcove; aligned to `neo_sleep_32x32.png` |
| `Nightstand` | `nightstand` | `[178, 2, 16, 20]` | Foot `(38, 48)` | `YSort` | `Rect2(-7, -12, 14, 12)` | Right beside Bed headboard |
| `Bookshelf` | `bookshelf` | `[66, 2, 26, 32]` | Foot `(76, 44)` | `YSort` | `Rect2(-12, -14, 24, 14)` | Against north wall bay `cols 4..5` |
| `WallShelf` | `wall_shelf` | `[86, 44, 24, 14]` | Center `(104, 20)` | `WallDecor` | None | Wall-mounted mugs & herb jars on `col 6` |
| `WeaponRack` | `weapon_rack` | `[96, 2, 32, 28]` | Foot `(136, 44)` | `YSort` | `Rect2(-15, -12, 30, 12)` | North wall of East Workshop (`cols 7..9`) |
| `WorkTable` | `work_table` | `[30, 2, 32, 26]` | Foot `(64, 92)` | `YSort` | `Rect2(-14, -14, 28, 14)` | Starlight Sword blueprint table over HearthRug |
| `StoolLeft` | `stool` | `[238, 2, 14, 16]` | Foot `(42, 88)` | `YSort` | `Rect2(-6, -8, 12, 8)` | Interactive seat (facing `RIGHT` toward table) |
| `ChairRight` | `chair_side` (`flip_h = true`) | `[116, 44, 14, 22]` | Foot `(86, 88)` | `YSort` | `Rect2(-6, -9, 12, 9)` | Interactive side-view chair facing `LEFT` toward WorkTable (`chair` front view `[158, 2, 16, 22]` also available) |
| `Anvil` | `anvil_stump` | `[132, 2, 22, 22]` | Foot `(174, 80)` | `YSort` | `Rect2(-10, -12, 20, 12)` | Placed directly in front of Arthur's hammer strike! |

---

## 5. Arthur NPC & Forge-Hammer Alignment

- **Manifest:** [`assets/r0_placeholder/arthur_32x32_manifest.json`](../assets/r0_placeholder/arthur_32x32_manifest.json) (`32×32` cells, `ground_y = 29`, rows `["down", "up", "right"]`, `left_flip_h = true`).
- **Default Workstation Position:** `Foot = (154, 80)` (`col 9.6, row 5` edge, on `YSort` — exact same `y = 80` as `Anvil` at `(174, 80)`!).
- **Why `(154, 80)` + Anvil `(174, 80)`:**
  - Arthur faces **`right`** (`row 2`) and loops `arthur_forge_hammer_32x32.png` (`6f @ 10 FPS`).
  - On `strike_frame = 3`, Arthur's hammer head impacts at `foot_x + 12..17` (`x = 166..171`, `y = 71..74`), landing **directly on top of the Anvil's flat steel top face (`x = 165..182, y = 62..68`)** with golden forge sparks bursting right off the anvil!
  - Sync a subtle anvil-clang SFX + brief warm `PointLight2D` pulse on `strike_frame = 3`.
- **Dialogue / Interaction Behavior:**
  - Interaction sensor (`Area2D`, radius `22 px` centered at `(154, 72)`): Neo can approach cleanly from the **west (`x = 128..144`)**, **north (`y = 56..68`)**, or **south (`y = 84..94`)**.
  - When Neo interacts (`[E]`): Arthur pauses `forge_hammer`, switches to `arthur_idle_32x32.png` (`4f @ 4 FPS`), and turns to face Neo (`down`, `up`, `right`, or `right + flip_h` for left). When dialogue ends, he faces `right` and resumes `forge_hammer` (or patrols between Forge `(180, 62)` and Anvil `(154, 80)` using `arthur_walk_32x32.png` at `7 FPS`).
- **Standalone Prop Hook:** `assets/r0_placeholder/hammer_arthur_r0.png` (`11×17`, `grip_pivot = [5.5, 13.5]`) can be placed resting on `Anvil` or `WorkTable` if Arthur switches to idle/walk without his hammer.

---

## 6. Spawn Markers, Interactive Seats & Lighting

### Spawn Markers & Door Trigger
| Node | Position `(x, y)` | Facing | Notes |
| :--- | :--- | :--- | :--- |
| `Spawn_from_yard` | `(48, 132)` | `up` | Directly on Doormat inside south doorway |
| `Spawn_bed_wake` | `(32, 62)` | `right` | Just beside `Bed` on initial new-game wake |
| `FrontDoor` (`Area2D`) | `Rect2(38, 144, 20, 14)` | — | Transitions to `blacksmith_yard` (`from_house`) |

### Interactive Seats (`Seat` component, scaled 0.5× from 32 px layout to 16 px!)
| Seat | Parent | Sit Offset (from parent foot) | Neo Facing | Interaction Zone | Sheet Used |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `StoolLeftSeat` | `StoolLeft` `(42, 88)` | `(0, -2)` | `RIGHT` | `20 × 18` | `neo_sit_32x32.png` (`row 2`, `3 FPS`) |
| `ChairRightSeat` | `ChairRight` `(86, 88)` | `(0, -2)` | `LEFT` (`flip_h`) | `20 × 18` | `neo_sit_32x32.png` (`row 2`, `flip_h`) |
| `BedSeat` | `Bed` `(16, 62)` | `(0, -14)` | `DOWN` (sleep) | `34 × 42` | `neo_sleep_32x32.png` (`4×1 @ 2 FPS`; sits/curls centered on quilt with head on pillow!) |

### Lighting (`PointLight2D` warm ambience)
- `ForgeLight` at `(196, 40)`: warm Dawn-Gold radial light (`#ffd25a`, radius `88 px`), subtle flicker synced to `Forge` animation (`energy = 0.85 + 0.08 * sin(t * 7.0) + 0.04 * sin(t * 17.3)`).
- `LanternLight` (optional subtle child of `TableLantern`): soft warm radius `42 px`, `energy = 0.35`.
- `WindowLight` (optional soft warm glow at `(48, 22)`): `energy = 0.25`.

---

## 7. Recommended Godot Scene Tree (`arthurs_house_16px.tscn`)

```text
ArthursHouse (Level — script: arthurs_house_16px.gd)
├── Floor (TileMapLayer — interior_tileset_16px.png, z = -4)
├── FloorDecor (Node2D, z = -2)
│   ├── HearthRug (Sprite2D — static atlas rect [2, 44, 48, 32])
│   └── Doormat (Sprite2D — static atlas rect [56, 44, 24, 12])
├── Walls (TileMapLayer — interior_tileset_16px.png, z = -1)
├── WallDecor (Node2D, z = 0)
│   ├── WallClock (AnimatedSprite2D — anim_wall_clock_4f.png)
│   ├── WallShelf (Sprite2D — static atlas rect [86, 44, 24, 14])
│   └── WallSconce (AnimatedSprite2D — anim_wall_candle_sconce_4f.png)
├── WallCollision (StaticBody2D — built from WALL_COLLISION_RECTS)
├── YSort (Node2D, y_sort_enabled = true)
│   ├── Player (player_r0.tscn)
│   ├── Arthur (NPC — arthur_32x32_manifest.json, pos (154, 80))
│   ├── Forge (AnimatedSprite2D + StaticBody2D, pos (200, 54))
│   ├── Cauldron (AnimatedSprite2D + StaticBody2D, pos (166, 52))
│   ├── Anvil (Sprite2D + StaticBody2D, pos (174, 80))
│   ├── QuenchTub (AnimatedSprite2D + StaticBody2D, pos (206, 80))
│   ├── WeaponRack (Sprite2D + StaticBody2D, pos (136, 44))
│   ├── Bed (Sprite2D + StaticBody2D + BedSeat, pos (16, 62))
│   ├── Nightstand (Sprite2D + StaticBody2D, pos (38, 48))
│   ├── Bookshelf (Sprite2D + StaticBody2D, pos (76, 44))
│   ├── WorkTable (Sprite2D + StaticBody2D, pos (64, 92))
│   │   └── TableLantern (AnimatedSprite2D — anim_table_lantern_4f.png, local (-8, -14))
│   ├── StoolLeft (Sprite2D + StaticBody2D + StoolLeftSeat, pos (42, 88))
│   ├── ChairRight (Sprite2D + StaticBody2D + ChairRightSeat, pos (86, 88))
│   ├── EquipmentChest (Interactable — overworld_16px/anim_chest_open_4f.png, pos (88, 122))
│   ├── CrateSW (Breakable — overworld_16px/anim_box_break_4f.png, pos (14, 118))
│   └── BarrelSW (Breakable — interior_16px/anim_barrel_break_4f.png, pos (14, 136))
├── Lighting (Node2D)
│   ├── ForgeLight (PointLight2D, pos (196, 40))
│   └── LanternLight (PointLight2D, pos (56, 78))
├── FrontDoor (DoorTrigger Area2D, rect (38, 144, 20, 14))
└── Spawns (Node2D)
    ├── from_yard (Marker2D, pos (48, 132))
    └── bed_wake (Marker2D, pos (32, 62))
```
