# Arthur's House (16 px) — L-Shaped Interior Blueprint

> **Purpose:** Implementation blueprint for building the 16 px version of Arthur's House (`arthurs_house`) using the finalized 16 px interior tileset, props, shared overworld breakables/chest, and Arthur Option B sprites.  
> **Room Size & Camera:** `20 × 12` interior tiles (`352 × 224` px including 1-tile cutaway borders; `room_rect = Rect2(-32, -32, 384, 256)` with `16 px` dark void framing `#1b1926`) — nearly **2× the walkable floor area** of the original `14 × 9` draft, with wide `28–54 px` walkways around every prop and a gentle camera pan inside the `320 × 180` viewport.

---

## 1. Exterior-to-Interior L-Shape Correspondence

Matches the twin-wing exterior sprite [`assets/tilesets/buildings_16px/arthurs_house_16px.png`](../assets/tilesets/buildings_16px/arthurs_house_16px.png) (`144 × 116`):

| Exterior Feature (`arthurs_house_16px.png`) | Interior Mapping (`TILE = 16 px`) |
| :--- | :--- |
| **West (Left) Deeper Gable Wing** with centered front arched doorway (`door_center_x = 44`) | **West Living & Entry Wing:** `cols 0..9`, `rows 0..11` (`10 × 12` tiles = `160 × 192` px; `10 × 10` walkable floor). South front doorway centered at `cols 4..5, row 12`. |
| **East (Right) Recessed Forge Wing** with stone chimney on far right (`x = 104..128`) & front window | **East Blacksmith Forge Wing:** `cols 10..19`, `rows 0..7` (`10 × 8` tiles = `160 × 128` px; `10 × 6` walkable floor). Recessed `4` tiles northward (`cols 10..19, rows 8..11` are dark `VOID`), forming the **L-shape**. |
| **Exterior Right-Side Stone Chimney** | **North-East Roof-Connected Forge & Chimney** (`anim_forge_chimney_full_4f.png`) anchored at `cols 17..19, rows -1..3`, locking flush into the north cutaway ceiling beam. |
| **Anvil Sign Beside Door** | **Equipment Chest + Anvil Workshop** directly reachable via wide open living-to-workshop lanes. |

---

## 2. Tile Grid & Coordinate System

- **Tile size:** `16 × 16` px (`TILE = 16`).
- **Interior coordinate origin:** `(0, 0)` = top-left of north wall in West Wing.
- **Walkable floor rows:**
  - **West Wing (`cols 0..9`):** `rows 2..11` (`y = 32..192`, `160 × 160` px)
  - **East Wing (`cols 10..19`):** `rows 2..7` (`y = 32..128`, `160 × 96` px)
- **North wall:** `rows 0..1` across `cols 0..19` (`y = 0..32`, player feet stop at `y = 34`).
- **Cutaway borders:** `row -1`, `col -1`, `col 20` (east wing), `row 8` (`cols 10..20` south wall of east wing), `col 10` (`rows 8..12` east wall of lower west wing), and `row 12` (`cols -1..10` south wall of west wing with doorway at `cols 4..5`).
- **Divider wall (2026-11-27, user request):** `col 10`, `rows 0..5` (`x = 160..176`, `y = 0..96`) separates the dining / living wing from Arthur's workshop. It is a dark `VOID` wall top trimmed like the outer walls (the `B_E` beam down its west side, the `B_W` beam down its east side, the `B_N` beam across its south end, built at runtime as `DividerBeams`). The doorway between the rooms is `col 10`, `rows 6..7` (`y = 96..128`).

### Master ASCII Layout (`x = -1..20`, `y = -1..12`)

```text
col:  -1  0  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20
row
-1:   NW  N  N  N  N  N  N  N  N  N  N  N  N  N  N  N  N  N  R  R  R NE  <- R = Forge chimney locks into N beam
 0:    W Wp Wp Ww Ww Wp Wp Wv Wv Wp Wp Wp Wp Wv Wv Wp Wp Wp Wp Wp Wp  E  <- North wall top row (10 bays of 2x2)
 1:    W Wp Wp Ww Ww Wp Wp Wv Wv Wp Wp Wp Wp Wv Wv Wp Wp Wp Wp Wp Wp  E  <- North wall bottom row (wainscoting)
 2:    W  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  H  H  H  H  H  E  <- Floor starts; H = 5x5 cobblestone hearth
 3:    W  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  H  H  H  H  H  E  <- Bed (west) / Cauldron & Forge (east)
 4:    W  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  H  H  H  H  H  E  <- Wide central east-west highway
 5:    W  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  H  H  H  H  H  E  <- Arthur + Anvil + QuenchTub (row 5..6)
 6:    W  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  H  H  H  H  H  E  <- WorkTable + Rug (west) / Hearth edge
 7:    W  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  .  E  <- Wide south oak lane of East Forge Wing
 8:    W  .  .  .  .  .  .  .  .  .  .  L  S  S  S  S  S  S  S  S  S SE  <- L-shape inner cutout! (cols 10..20)
 9:    W  .  .  .  .  .  .  .  .  .  .  E  V  V  V  V  V  V  V  V  V  V  <- West Entry Wing continues south
10:    W  .  .  .  .  .  .  .  .  .  .  E  V  V  V  V  V  V  V  V  V  V  <- CrateSW (col 1) / Chest (col 8)
11:    W  .  .  .  .  .  .  .  .  .  .  E  V  V  V  V  V  V  V  V  V  V  <- BarrelSW (col 1) / Doormat (cols 4..5)
12:   SW  S  S  S  S DL DR  S  S  S  S SE  V  V  V  V  V  V  V  V  V  V  <- South Front Door at cols 4..5
```

### Tile Legend → `interior_tileset_16px.png` (`res://assets/tilesets/interior_16px/interior_tileset_16px.png`)

All atlas coordinates come from [`assets/tilesets/interior_16px/manifest.json`](../assets/tilesets/interior_16px/manifest.json):

| Symbol | Meaning | Atlas Coord(s) (`Vector2i`) | Layer |
| :---: | :--- | :--- | :--- |
| `.` | Smooth honey-oak floorboards | `Vector2i(x % 3, y % 3)` (`0..2, 0..2`) | `Floor` |
| `H` | Cobblestone hearth `5×5` pad (`cols 15..19, rows 2..6`) | 9-sliced from `HEARTH` `(9..11, 0..2)` with alternating `HEARTH_FILL` `(11, 3)` interior tiles | `Floor` |
| `Wp` | North wall bay — plain plaster (`2×2`) | `Vector2i(3, 0)` origin (`3..4, 0..1`) | `Walls` |
| `Wv` | North wall bay — Tudor knee-brace + dried herbs (`2×2`) | `Vector2i(5, 0)` origin (`5..6, 0..1`) | `Walls` |
| `Ww` | North wall bay — glowing cottage window (`2×2`) | `Vector2i(7, 0)` origin (`7..8, 0..1`) | `Walls` |
| `NW/N/NE` | Top cutaway border | `(0,3)` / `(1,3)` / `(2,3)` | `Walls` |
| `W / E` | Side cutaway borders | `(3,3)` / `(4,3)` | `Walls` |
| `SW/S/SE` | Bottom cutaway borders | `(5,3)` / `(6,3)` / `(7,3)` | `Walls` |
| `L` | Inner L-corner at `(10, 8)` | `B_S` `(6,3)` + `5 px` vertical `InnerCornerBeam` strip from `B_E` `(4,3)` | `Walls` |
| `DL / DR` | South doorway jambs (paint oak floor underneath on `Floor`!) | `(8,3)` / `(9,3)` | `Walls` |
| `V` | Dark room surround void (`#1b1926`) | `(10,3)` (also pad outer screen ring `-8..28, -6..18`) | `Walls` |
| `R` | Chimney roof-beam slot (`cols 17..19, row -1`) | Paint `border_n` `(1,3)` underneath; `anim_forge_chimney_full_4f.png` locks flush over it | `Walls` / `YSort` |

### North Wall Bays (`WALL_BAYS`, 10 bays west → east covering `cols 0..19`)

```gdscript
const WALL_BAYS: Array[Vector2i] = [
    Vector2i(3, 0),  # cols 0..1   — Bedroom nook (plain, Bed headboard sits here)
    Vector2i(7, 0),  # cols 2..3   — Glowing cottage window above Nightstand
    Vector2i(3, 0),  # cols 4..5   — Plain bay for Wall Clock (centered, clear of window)
    Vector2i(5, 0),  # cols 6..7   — Tudor knee-brace + herbs behind Bookshelf
    Vector2i(3, 0),  # cols 8..9   — Plain bay for Wall Shelf (mugs & herb jars)
    Vector2i(3, 0),  # cols 10..11 — Open workshop archway transition
    Vector2i(3, 0),  # cols 12..13 — Plain bay for Wall Sconce centered at x = 208
    Vector2i(5, 0),  # cols 14..15 — Tudor knee-brace, herbs hanging above the Weapon Rack
    Vector2i(3, 0),  # cols 16..17 — Plain bay behind Forge left side
    Vector2i(3, 0),  # cols 18..19 — Plain bay behind Roof-Connected Blacksmith Forge
]
```

---

## 3. Wall Collision Rects (`StaticBody2D`, pixel space)

All rects assume `TILE = 16`, room origin `(0, 0)`, door opening centered at `x = 80` (`x = 72..88`, matching `DL`/`DR` inner gap at `cols 4..5`):

```gdscript
const WALL_COLLISION_RECTS: Array[Rect2] = [
    Rect2(-32, -32, 384,  66),  # North wall (cols 0..19; player feet stop at y = 34)
    Rect2(-32,   0,  34, 224),  # West outer wall (x <= 2)
    Rect2(318,   0,  34, 144),  # East outer wall of Forge Wing (x >= 318, rows 0..7)
    Rect2(158, 128, 194,  80),  # L-shape south-east cutout block (cols 10..19, rows 8..11; feet stop at y = 128 & x = 158)
    Rect2(-32, 192, 104,  32),  # South wall of West Wing, left of door (x = -32..72)
    Rect2( 88, 192,  88,  32),  # South wall of West Wing, right of door (x = 88..176)
    Rect2( 64, 208,  32,  16),  # Backstop behind south doorway trigger
    Rect2(160,   0,  16,  96),  # Divider wall between dining room and workshop (doorway y = 96..128)
]
```

---

## 4. Object, Fixture & Arthur NPC Placement Plan

Coordinate convention:
- **Floor-flat props (`z_index < 0`):** position = foot anchor `(foot_x, foot_y)` (or center as noted), no collision.
- **Y-sorted props & characters (`y_sort_enabled = true`):** position = **bottom-center foot anchor `(foot_x, foot_y)`** so Neo walks cleanly behind and in front of every table, anvil, bed, barrel, and Arthur.
- **Wall-mounted props:** no collision, placed cleanly inside dedicated bays without overlapping windows or dried herbs.

### A. Architectural & Living Animated Fixtures

| Node Name | Asset Path | Size / Anim | Position `(x, y)` | Layer / Sort | Collision Box (local to pos) | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `Forge` | `res://assets/tilesets/interior_16px/anim_forge_chimney_full_4f.png` | `48×64`, `4f @ 8 FPS` loop | Foot `(296, 54)` *(top-left `272, -10`)* | `YSort` | `Rect2(-22, -22, 44, 22)` | Top collar (`y = -5..-1`) locks flush into `row -1` cutaway beam; chimney aligns with exterior right wing |
| `Cauldron` | `res://assets/tilesets/interior_16px/anim_cauldron_stew_4f.png` | `20×20`, `4f @ 6 FPS` loop | Foot `(262, 58)` | `YSort` | `Rect2(-8, -10, 16, 10)` | Bubbling hearth stew pot snug against the Forge's left side |
| `QuenchTub` | `res://assets/tilesets/interior_16px/anim_quench_tub_4f.png` | `20×20`, `4f @ 5 FPS` loop | Foot `(284, 88)` | `YSort` | `Rect2(-8, -10, 16, 10)` | Steaming quench tub right beside the Anvil, under the Forge |
| `WallSconce` | `res://assets/tilesets/interior_16px/anim_wall_candle_sconce_4f.png` | `12×16`, `4f @ 6 FPS` loop | Foot `(208, 26)` *(center `208, 18`)* | `WallDecor` | None | Warm candle sconce centered on plain bay `cols 12..13` |
| `WallClock` | `res://assets/tilesets/interior_16px/anim_wall_clock_4f.png` | `12×20`, `4f @ 4 FPS` loop | Foot `(80, 28)` *(center `80, 18`)* | `WallDecor` | None | Pendulum wall clock centered cleanly on bay `cols 4..5` |
| `TableLantern` | `res://assets/tilesets/interior_16px/anim_table_lantern_4f.png` | `16×16`, `4f @ 6 FPS` loop | Child of `WorkTable`, local `(-8, -14)` | Child of `WorkTable` | None | Sits on left corner of drafting table (`world 72, 100`) next to blueprint |
| `EquipmentChest` | `res://assets/tilesets/overworld_16px/anim_chest_open_4f.png` | `20×20`, `4f @ 8 FPS` once | Foot `(134, 166)` | `YSort` | `Rect2(-9, -12, 18, 12)` | **Shared overworld chest** in south-east foyer alcove; grants Starlight Sword + Winged Star Shield |
| `CrateSW` | `res://assets/tilesets/overworld_16px/anim_box_break_4f.png` | `24×24`, `4f @ 12 FPS` once | Foot `(20, 152)` | `YSort` | `Rect2(-7, -10, 14, 10)` | Breakable oak crate (`f0` intact, `f3` `flat_on_floor`) |
| `BarrelSW` | `res://assets/tilesets/interior_16px/anim_barrel_break_4f.png` | `24×24`, `4f @ 12 FPS` once | Foot `(20, 174)` | `YSort` | `Rect2(-7, -10, 14, 10)` | Breakable iron-hooped barrel (`f0` intact, `f3` `flat_on_floor`) |

### B. Static Furniture & Workshop Props (`res://assets/tilesets/interior_16px/interior_props_static_16px.png`)

| Node Name | Atlas Key | Region `[x, y, w, h]` | Foot Position `(x, y)` | Layer / Sort | Collision Box (local) | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `HearthRug` | `rug` | `[2, 44, 48, 32]` | Foot `(80, 126)` *(center `80, 110`)* | `FloorDecor` | None | Centered under Work Table & seats in West Wing |
| `Doormat` | `doormat` | `[56, 44, 24, 12]` | Foot `(80, 192)` *(center `80, 186`)* | `FloorDecor` | None | Directly inside south front doorway (`cols 4..5`) |
| `Bed` | `bed` | `[2, 2, 24, 34]` | Foot `(22, 64)` | `YSort` | `Rect2(-11, -28, 22, 28)` | Vertical bed in NW alcove; aligned to `neo_sleep_32x32.png` |
| `Nightstand` | `nightstand` | `[178, 2, 16, 20]` | Foot `(50, 50)` | `YSort` | `Rect2(-7, -12, 14, 12)` | Right beside Bed headboard under glowing cottage window |
| `Bookshelf` | `bookshelf` | `[66, 2, 26, 32]` | Foot `(112, 46)` | `YSort` | `Rect2(-12, -14, 24, 14)` | Centered against Tudor bay `cols 6..7` |
| `WallShelf` | `wall_shelf` | `[86, 44, 24, 14]` | Foot `(144, 27)` *(center `144, 20`)* | `WallDecor` | None | Wall-mounted mugs & herb jars centered on `cols 8..9` |
| `WeaponRack` | `weapon_rack` | `[96, 2, 32, 28]` | Foot `(234, 46)` | `YSort` | `Rect2(-15, -12, 30, 12)` | Against Tudor bay `cols 14..15`, right beside the Cauldron and Forge |
| `WorkTable` | `work_table` | `[30, 2, 32, 26]` | Foot `(80, 114)` | `YSort` | `Rect2(-14, -14, 28, 14)` | Starlight Sword blueprint table over HearthRug (`47–48 px` lanes on both sides!) |
| `ChairLeft` | `chair_side` | `[116, 44, 14, 22]` | Foot `(56, 110)` | `YSort` | `Rect2(-6, -9, 12, 9)` | Interactive side-view chair facing `RIGHT` toward the table (user request 2026-11-27: chairs at the table) |
| `ChairRight` | `chair_side` (`flip_h = true`) | `[116, 44, 14, 22]` | Foot `(104, 110)` | `YSort` | `Rect2(-6, -9, 12, 9)` | Interactive side-view chair facing `LEFT` toward the table |
| `WorkStool` | `stool` | `[238, 2, 14, 16]` | Foot `(196, 68)` | `YSort` | `Rect2(-6, -8, 12, 8)` | Interactive stool inside Arthur's workshop (east of the divider), facing `RIGHT` toward the forge corner (user request 2026-11-27) |
| `Anvil` | `anvil_stump` | `[132, 2, 22, 22]` | Foot `(256, 90)` | `YSort` | `Rect2(-10, -12, 20, 12)` | Directly in front of Arthur's hammer strike, close under the Cauldron and Forge |

---

## 5. Arthur NPC & Forge-Hammer Alignment

- **Manifest:** [`assets/r0_placeholder/arthur_32x32_manifest.json`](../assets/r0_placeholder/arthur_32x32_manifest.json) (`32×32` cells, `ground_y = 29`, rows `["down", "up", "right"]`, `left_flip_h = true`).
- **Default Workstation Position:** `Foot = (236, 90)` (same `y` and `-20 px` offset from `Anvil` at `(256, 90)`; moved up 4 px on 2026-11-27 to tighten the forge corner).
- **Why `(236, 94)` + Anvil `(256, 94)`:**
  - Arthur faces **`right`** (`row 2`) and loops `arthur_forge_hammer_32x32.png` (`6f @ 10 FPS`).
  - On `strike_frame = 3`, Arthur's hammer head impacts at `foot_x + 12..17` (`x = 248..253`, `y = 85..88`), landing **directly on top of the Anvil's flat steel top face (`x = 247..264, y = 76..82`)** with golden forge sparks bursting right off the anvil!
  - Syncs a brief warm `PointLight2D` pulse on `ForgeLight` at `strike_frame = 3`.
- **Walkway Clearance & Interaction:**
  - Neo can walk freely around Arthur on all sides: `66 px` open workshop entry to the **west**, `28 px` clear lane to the **north** (zero head overlap with Cauldron/Forge!), and `34 px` unobstructed oak walkway to the **south**.
  - When Neo interacts (`[E]`): Arthur pauses `forge_hammer`, switches to `arthur_idle_32x32.png` (`4f @ 4 FPS`), and turns to face Neo. When dialogue ends, he faces `right` and resumes `forge_hammer`.

---

## 6. Spawn Markers, Interactive Seats & Lighting

### Spawn Markers & Door Trigger
| Node | Position `(x, y)` | Facing | Notes |
| :--- | :--- | :--- | :--- |
| `from_yard` | `(80, 178)` | `up` | Directly on Doormat inside south doorway |
| `bed_wake` | `(44, 64)` | `right` | Just beside `Bed` on initial new-game wake |
| `FrontDoor` (`Area2D`) | `pos (80, 199)`, `size (20, 14)` | — | Covers `Rect2(70, 192, 20, 14)`; transitions back to exterior (`from_house`) |

### Interactive Seats (`Seat` component)
| Seat | Parent | Sit Offset (from parent foot) | Neo Facing | Interaction Zone | Sheet Used |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `ChairLeftSeat` | `ChairLeft` `(56, 110)` | `(0, -2)` | `RIGHT` | `20 × 18` | `neo_sit_32x32.png` (`row 2`, `3 FPS`) |
| `ChairRightSeat` | `ChairRight` `(104, 110)` | `(0, -2)` | `LEFT` (`flip_h`) | `20 × 18` | `neo_sit_32x32.png` (`row 2`, `flip_h`) |
| `WorkStoolSeat` | `WorkStool` `(196, 68)` | `(0, -2)` | `RIGHT` (facing the forge corner) | `20 × 18` | `neo_sit_32x32.png` (`row 2`, `3 FPS`) |
| `BedSeat` | `Bed` `(22, 64)` | `(0, -14)` | `DOWN` (sleep) | `34 × 42` | `neo_sleep_32x32.png` (`4×1 @ 2 FPS`; sits/curls centered on quilt with head on pillow) |

### Lighting (`PointLight2D` warm ambience)
- `ForgeLight` at `(292, 42)`: warm Dawn-Gold radial light (`#ffd25a`, `texture_scale = 0.85`), subtle flicker synced to `Forge` animation (`energy = 0.85 + 0.08 * sin(t * 7.0) + 0.04 * sin(t * 17.3)`).
- `LanternLight` at `(72, 100)`: soft warm glow over drafting table & rug (`texture_scale = 0.48`, `energy = 0.40`).
- `WindowLight` at `(48, 22)`: soft warm sunlight from cottage window (`texture_scale = 0.45`, `energy = 0.30`).

---

## 7. Godot Scene Tree (`scenes/levels/arthurs_house_16.tscn`)

```text
ArthursHouse16 (Level — script: arthurs_house_16.gd, y_sort_enabled = true, room_rect = Rect2(-32, -32, 384, 256))
├── CanvasModulate (Color(0.8, 0.76, 0.84, 1))
├── Floor (TileMapLayer — interior_16.tres, z = -10)
├── Walls (TileMapLayer — interior_16.tres, z = -9)
├── ForgeLight (PointLight2D, pos (292, 42))
├── LanternLight (PointLight2D, pos (72, 100))
├── WindowLight (PointLight2D, pos (48, 22))
├── EquipmentChest (equipment_chest_16.tscn, pos (134, 166))
├── Arthur (arthur_r0.tscn, pos (236, 90))
├── Player (player_r0.tscn, pos (44, 64))
├── bed_wake (Marker2D, pos (44, 64))
├── from_yard (Marker2D, pos (80, 178))
└── FrontDoor (DoorTrigger Area2D, pos (80, 199), size (20, 14))
    (Runtime children built by arthurs_house_16.gd: InnerCornerBeam, DividerBeams, WallCollision,
     Bed + BedSeat, Nightstand, Bookshelf, WeaponRack, WorkTable + TableLantern,
     ChairLeft + ChairLeftSeat, ChairRight + ChairRightSeat, WorkStool + WorkStoolSeat, Anvil, HearthRug,
     Doormat, WallShelf, Forge, Cauldron, QuenchTub, WallClock, WallSconce,
     CrateSW, BarrelSW)
```
