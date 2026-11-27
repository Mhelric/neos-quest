# Dawnhearth Field — Layout Blueprint (16 px)

> **Status: v1 built and playable on `main`** (`scenes/levels/dawnhearth_field.tscn`, `scripts/levels/dawnhearth_field.gd`, tested by `tests/verify_field.gd`).  
> **v2 Cliff-Valley Overhaul Planned:** See [`overworld_terrain_architecture.md`](overworld_terrain_architecture.md) for the approved *Moonshire × Minish Cap* 2-tier cliff-wall, solid forest canopy, waterfall, front-only stairs, and enterable starter cliff grotto redesign that will replace v1's rectangular plateaus and tree-ring border.
> Antigravity drew the first version of this layout (8 zones, 68 × 44 tiles). Claude Code polished it into this blueprint and built it in the game. **The constants at the top of `dawnhearth_field.gd` are the source of truth.** When the layout changes, change them, rerun `verify_field` (it re-renders the map below) and update this file.

![Dawnhearth field, rendered from the game at 1:1](images/dawnhearth_field_map.png)

*Rendered by `verify_field` from the running game (Neo and Ari hidden, east gate already open).*

---

## 1. At a glance

| | |
|---|---|
| **Size** | 68 × 44 tiles = 1088 × 704 px, about 3.4 × 3.9 screens of 320 × 180 |
| **Story** | Part I, *The Blacksmith's Boy and the Bossy Whisp*. Neo steps out of Arthur's house with his sword and shield; the field leads east to the Whispering Woods gate, where Ari arrives. |
| **Entry** | Arthur's front door: spawn `from_house` (162, 194), facing down. When the field is started directly (F6), Neo gets his sword and shield. |
| **Exits** | Arthur's door goes into `arthurs_house_16.tscn` (`from_yard`). The east gate is a Phase 2 hook: past it are only the woods, for now. |
| **Camera** | `room_rect` (0, 0, 1088, 704), zoom 1, follows Neo with no loading between screens. |

## 2. What the polish changed

Antigravity's draft had the right zones and a good feel. These changes make it buildable, consistent and more fun:

1. **One source of truth.** The draft's ASCII grid, zone text and picture disagreed (for example, the lake was at different coordinates in each). Every position now comes from the level's constants, and the map above is rendered from the game itself, so they can't drift apart.
2. **Cliff steps that work.** The plateau rules are exact (section 4): the 2-row cliff face is solid and the steps are real walkable corridors. Rims stop Neo walking off the top anywhere else. Tests check this.
3. **The east gate is a story lock.** A two-leaf rail gate (`WoodsGate`) stays shut until Neo beats the two Peapods on the woods road; then its leaves swing east into the woods. For the demo Ari travels with Neo from the start, so she cheers instead of flying in (`ari_joined` is set on load).
4. **The garden gate swings.** A two-tile, two-leaf picket gate (`FenceGate`) swings open away from Neo as he walks up and closes behind him. The rest of the picket box is solid; there is no other way in.
5. **Treasure that pays out and stays opened.** Both chests show a bobbing arrow until they're opened. Then they give Sols and set a flag so they stay open (`OverworldChest`).
6. **Cottages without interiors are locked.** Their doors have a short note when Neo interacts. The sword passes through buildings silently, as the house rules say.
7. **The lake is alive.** It uses the code-drawn lively water and `WaterLife`: lily pads, drifting leaves, fish shadows, reeds, ripples and sparkles. A wooden footbridge leads to the islet and its chest.
8. **Readable ground.** The meadow mixes 8 grass variants with animated wildflower tiles. Dirt roads have rounded corners (`dirt_path_smooth_16px.png`), and tall grass grows in organic clumps instead of grids. Roads are 2 to 3 tiles wide so Neo has room to roll and parry in fights. Each surface has its footstep sound type: dirt, grass, carved steps (dirt) and cliff face (stone).
9. **A woodland ring with no gaps.** It frames the whole field, except for a clear tree tunnel at the east gate.
10. **Stairs you walk along.** Every front flight is 3 tiles wide. Hillside slopes are `StairSlope` areas: left/right walks Neo along the diagonal, straight up/down hops him off to the nearest edge, the cliff under the steps is solid (peas too), and from the ground behind the flight Neo can walk up to it and be hidden by the planks.
11. **A living village square.** The General Store and the Rising Dawn Inn stand on a cobbled square with the dawn-star mosaic, a well, a market stall, a notice board, hanging lanterns and banners. Chimneys smoke.
12. **Lighting that suits daytime.** Lamppost glows are kept faint (energy 0.16), so they don't tint the grass green. They are ready to be turned up for dusk.

## 3. Zones

Coordinates are tiles `(col, row)` unless marked px. A dirt "vertex rect" (x, y, w, h) draws dirt from about x − 0.5 to x + w − 0.5.

| # | Zone | Where | What's there |
|---|---|---|---|
| 1 | **Arthur's homestead** | cols 2–19, rows 3–15 | Arthur's house (foot 190, 176 px) with its swinging door. A courtyard (dirt 7..16 × 11..14) with a bench under a blossom tree, two vases, a crate and barrel by the forge wall, a lamppost, the *Smithy* sign and a west rail fence. |
| 2 | **Arthur's weed garden** | picket box cols 4–15, rows 18–28 | Two-leaf gate (cols 10–11) at the end of a short spur. Organic tall-grass clumps, cabbage and carrot patches, four corner bushes, and the *Garden* sign. |
| 3 | **Dawnhearth village** | cols 18–48, rows 3–16 | Herbalist's cottage (foot 372, 168 px), General Store (520, 176) and Rising Dawn Inn (688, 176), all locked with a note. Cobbled square (cols 28–44, rows 11–15) with the dawn-star mosaic, a well, a red market stall, a notice board, 4 hanging lanterns and 2 banners. Clothesline, planter and flower pot by the herbalist. |
| 4 | **Dawn-Blossom Overlook** | plateau cols 50–63, rows 3–12 (face 13–14) | West hillside slope from the end of the lane and 3-wide front steps (cols 54–56) down to the woods-road spur. On top: four blossom trees, a bench, a lamppost, a pebble, a **Blossom Peapod** and **Chest #1** (20 Sols). Below it, a rail paddock with hay and a water trough. |
| 5 | **Mirror-Dawn Lake** | water cols ~23–39, rows ~18–27 | Footbridge (cols 30–32) from the north bank to the islet and **Chest #3** (15 Sols). Ringed by the west, south and east lake roads. Benches, a lamppost, tall grass and shade trees. |
| 6 | **Whispering Woods road & east gate** | road rows 21–23 from col 41 to the east edge | Open meadow for fights, with rocks, bushes and tall grass as cover. **2 Classic Peapods** guard the road. The **east gate** at col 63 has rail wings (rows 17–20 and 24–27) and a two-leaf gate across the 3-tile gateway (rows 21–23) that opens when the Peapods are beaten. A milepost, twin lampposts and the *Gate* warning sign. |
| 7 | **Sunlit High Lookout** | plateau cols 7–23, rows 33–39 (face 40–41) | East hillside slope at the end of the south spur and 3-wide front steps (cols 14–16) down to a hidden south alcove. On top: a **Sunband Peapod**, **Chest #2** (30 Sols), rocks, two vases and trees. |
| 8 | **South meadow & Pine Timber Hollow** | ridge cols 46–58, rows 33–37 (face 38–39) | The woodcutter's cottage (foot 600, 612 px) with its yard, firewood, cart, hay and laundry. The timber trail reaches the ridge's west hillside slope; 3-wide front steps (cols 49–51) drop into the pine hollow, where an **Acorn Peapod** lurks. |

### Flow

```mermaid
flowchart LR
    House["Arthur's house"] <--> Z1["1 Homestead"]
    Z1 <--> Z2["2 Weed garden"]
    Z1 <--> Z3["3 Hamlet row"]
    Z3 -->|"west hillside slope"| Z4["4 Overlook (chest 1)"]
    Z4 -->|"3-wide front steps"| Z6["6 Woods road"]
    Z3 -->|"footbridge"| Islet["islet (chest 3)"]
    Z1 <--> Z5["5 Lake"]
    Z3 <--> Z5
    Z5 <--> Z6
    Z5 -->|"south spur, east hillside slope"| Z7["7 Lookout (chest 2)"]
    Z7 -->|"3-wide front steps"| Alcove["hidden alcove"]
    Z5 -->|"timber trail, west hillside slope"| Z8["8 Pine ridge"]
    Z8 -->|"3-wide grand steps"| Hollow["pine hollow"]
    Z6 ==>|"beat 2 Peapods: gate opens, Ari arrives"| Woods["Whispering Woods (Phase 2)"]
```

There are no dead ends: every plateau has at least one way up, and the pockets under the steps open onto the meadow. Stepping out of the door, Neo sees three invitations at once: the garden spur to the south, the lane east to the village square, and the lake glinting below.

## 4. Plateau and cliff-step rules

Plateaus use `assets/tilesets/overworld_16px/cliff_stairs_16px.png` (Antigravity's v4 carved steps; see the `cliff_stairs` entry in that folder's manifest).

- **Tiles.** For plateau rect (x, y, w, h): the top rows y..y+h−1 use the 3×3 top set, then 2 face rows below (cols 0–2).
  - Front steps are always 3 wide (cols 3–5 = L, M, R) and cover the last top row and both face rows. The 1-wide and 2-wide flights and the 2×2 side notches are not used.
  - A west 3×4 slope covers cols x−2..x on the last 2 top rows and the 2 face rows; an east slope mirrors it at x+w−1..x+w+1.
- **Collision** (all in group `cliff`; it blocks peas and Peapod sight lines).
  - The face is solid except at front-step columns, and it starts `CLIFF_GAP` (4 px) above the edge, so Neo stops a short way back from the drop. It reaches `STEP_INSET` (10 px) into a front-steps opening (the steps' 5 px stone border plus the 5 px Neo's body sticks out past his feet), so his whole sprite stays on the planks; there are no extra side walls along the flights, so Neo walks freely along the edge past the top of the steps.
  - 6 px rims run along the north, west and east edges; the side rims are `SIDE_GAP` (3 px) thicker on the plateau side. A slope opens its rim from 14 px into the second-to-last top row.
  - **Ledge hop** (master plan "Contextual One-Way Ledge Hopping"): each stretch of front face has a `LedgeEdge` (`scripts/components/ledge_edge.gd`, layer 8). Standing at the edge facing down shows an `[E] Jump down` prompt, and `interact` hops Neo down to the ground just below the face (only onto clear, plain ground). Climbing back up uses the stairs.
  - Each slope is a `StairSlope` (`scripts/components/stair_slope.gd`). On the steps Neo walks a lane that covers the planks' full height (−11 to +13 px around the diagonal through the two ends), entered at either end at any height (it runs flat 6 px past each end). Along the planks the lane's bottom rises to +5 px (`FLIGHT_BOTTOM`), so his boots never reach over the planks' green lip; stepping on lower at the foot lifts him smoothly onto the planks across the apron; the top keeps the full lane on the plateau, and over the top plank his feet follow its flat lip both ways. Left/right walks the flight and each step follows the diagonal exactly, so his height in the lane never changes and walking back brings him to the same spot. Up/down moves him within the lane; its edges are plain walls, and a fresh push past one mid-flight hops him off (down: onto the ground in front, up: behind the steps). Up or down never pulls him onto the steps. The cliff under the flight (layer 1) starts 17 px below the diagonal, so his feet clear it; the plateau's face starts just past the slope's top end, and the side rim opens 5 px above the lane. Behind the flight, straight axis-aligned walls on layer 10 (`StairSide`, only while he's off the steps) follow the plank tops, so Neo stops flat against them and never slides, and the plank pixels are redrawn as solid, Y-sorted slices along the same lines, so they cover exactly the part of Neo behind them. A `StairRim` (layer 10) closes the plateau's side below the rim opening.
- **Land levels.** `terrain_height()` returns 1 on plateau tops (including the corner cell under a slope's top), 0 on the ground and −1 on steps, faces and water. Neo keeps his last level on −1 cells (`Player.ground_height`), so he stays on the plateau level while he walks down the steps until he reaches the ground. Peapods live on their home level (`home_height`) and only see, shoot, touch and take sword hits from Neo on that level (`Level.height_of()`). Cliff faces and rims block peas and sight lines.
- **Ground data.** Top tiles are `grass`, face tiles `stone`, and every carved step or slope tile is `dirt`.

## 5. Every asset and where it's used

| Pack | Files | Where |
|---|---|---|
| Ground | `r0_overworld.tres` (grass), `dirt_path_smooth_16px.png` (16-corner dirt, rounded), `anim_meadow_grass_4f.png` (4 % of grass cells) | everywhere |
| Village | `village_paths_bridges_16px.png` (cobble square, mosaic, footbridge), `village_props_static_16px.png`, `anim_village_well/clothesline/lantern_post_hanging/banner_post/chimney_smoke_4f.png` | zones 3, 5, 6, 8 |
| Water | `water_16px/water_lively_16.png` + all `WaterLife` sprites | Mirror-Dawn Lake |
| Cliffs | `cliff_stairs_16px.png` (all 5 step shapes) | zones 4, 7, 8 |
| Buildings | `arthurs_house_16px.png`, `cottage_steep_gable_16px.png`, `cottage_tall_peak_16px.png`, `village_general_store_16px.png`, `village_inn_16px.png`, `arthurs_house_door_16px.png` | zones 1, 3, 8 |
| Trees | `anim_oak/blossom/pine_tree_4f.png`, `anim_oak_young/branchy/bigleaf/old_4f.png` | woodland ring, groves |
| Nature | `anim_tall_grass_4f.png` (cuttable, bends), `props_16.png` bushes, `rocks_set_16px.png` | garden, banks, meadows, cover |
| Fences | `fences_gates_16x16.png` (picket for the garden, rail elsewhere), `anim_garden_gate_double_5f.png`, `anim_woods_gate_side_5f.png` | garden, paddock, east gate |
| Fixtures | `bench_16px.png` (front, back and side views, all sittable), `anim_lamppost_4f.png` (+ glow), `signpost_16x20.png` | all zones |
| Breakables | `anim_box_break_4f.png`, `anim_vase_break_4f.png`, interior `anim_barrel_break_4f.png` | houses, lookout, ridge |
| Treasure | `anim_chest_open_4f.png`, `anim_indicator_arrow_down_4f.png` | chests 1, 2 and 3 |
| Enemies | `peapod_*` 32×32 (classic, blossom, sunband, acorn) + `peapod_pea_variants_16x16.png` | zones 4, 6, 7, 8 (`scenes/enemies/peapod_r0.tscn`) |
| Cast | Neo (`player_r0.tscn`), Ari (`ari_r0.tscn`) | doorstep, east gate |

## 6. Flags

| Flag | Set when |
|---|---|
| `field_chest_overlook`, `field_chest_lookout`, `field_chest_islet` | that chest is opened |
| `field_gate_open` | the 2 gate Peapods are beaten (the gate stays open after that) |
| `ari_joined` | set on load for the demo (Ari travels with Neo from the start) |

## 7. Still to do

- **Swimming** in Mirror-Dawn Lake (the splash, wake and ripple helpers in `WaterLife` are ready).
- **Interiors** for the herbalist's cottage, the General Store, the inn and the woodcutter's cottage (the doors are locked for now).
- **Dusk:** turn the lamppost and lantern glows up when a day/night cycle comes in.
