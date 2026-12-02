# Dawnhearth Field v2 — Map Draft

> **Status: applied into the playable game on branch `feat/map-maker-v2-terrain-v3` (2026-12-02).** `scenes/levels/dawnhearth_field.tscn` (`scripts/levels/dawnhearth_field.gd`) now builds directly from `data/maps/dawnhearth_field_v2.gd`.
> - **Map file & generator:** [`data/maps/dawnhearth_field_v2.gd`](../data/maps/dawnhearth_field_v2.gd), built by [`art_raw/scripts/build_field_v2_map.py`](../art_raw/scripts/build_field_v2_map.py). Opens as an unsaved copy in the [Map Maker](map_maker.md).
> - **Based on:** [`overworld_terrain_architecture.md`](overworld_terrain_architecture.md) section 5.

![Dawnhearth Field v2 draft](previews/dawnhearth_field_v2_draft.png)

*Rendered with `OverworldTerrain` (`art = "v3"`) and `MapBuilder` (`tests/verify_map_data.gd`).*

## 1. What was checked

| Check | Result |
|---|---|
| `OverworldTerrain.build()` (`v3` art, without `G`) | 0 errors |
| `MapData.engine_features()` & `shape_warnings()` | 0 problems, 0 warnings |
| Cliff faces, carved stairs, raised stream + waterfall, bridges, cracked wall and grotto rules | pass |
| All 234 placed objects exist in `MapCatalog` with zero legacy ids | pass |
| From `neo_start`, Neo can reach all 3 ground chests, 5 Peapods, 6 signs, the grotto door, cracked wall, garden beds and east gate | pass |
| The closed east woods gate can't be walked around | pass |
| The hook chest on the north shelf can't be reached | pass |
| No walkable ground at valley level is cut off | pass |

Reachability checks in `build_field_v2_map.py` run tile by tile (`verify_map_data.gd` checks the engine build and rules).

## 2. Where it differs from the spec sketch & v2 updates

| Sketch / v2 | Current draft (v3) | Why |
|---|---|---|
| Waterfall on a cliff strip at rows 14–15, dry top | A 4-row **tall fall** in the north wall (cols 19–20), fed by a **level-2 stream** (`rows 1–3`) running over the `W` lip | Water on level 2 shows where the falls come from |
| Old 5×2 bridge on the village lane | Matched **4×3 side bridge** (`overworld_16px/bridges_v3_16px.png`) pairing with the **3×4 front bridge** to the islet | Both bridges share one design and equal 34 px deck width |
| Flat repeating forest wall tiles | Dark forest floor (`overworld_canopy_v3_16px.png`) planted with real animated trees, 3–5 tiles thick with wobbly edges | Reads as a real woodland border instead of a flat hedge |
| Picket fence + veggie beds | Auto-connecting Moonstone-style chunky wood **fence** + **garden gate**, **tilled soil (`t`)** beds with 48 **crops** (`cabbage`, `carrot`, `wheat`, `turnip`) | Crops sit naturally in tilled soil; fence joins cleanly |
| Wooden side gate | Heavy timber **woods gate** with padlock (`anim_woods_gate_v3_5f.png`) | Stronger landmark unlocked after beating the road Peapods |
| Buildings on rows 7–11, v1 x positions | Feet at row 12 (`y = 192`). Herbalist, Store and Inn moved 36–56 px east | Makes room for the stream and keeps the north cliff visible |
| North terrace runs into Overlook | A tier-2 **buttress** (cols 50–51) separates them | Keeps Neo from walking behind roofs |
| Overlook face at rows 12–13 | Lip at rows 12–13, carved stairs at cols 56–58 | Aligned with the Overlook lane |

## 3. Zones against the screen checklist (reboot plan 14.4)

✓ in the draft · ✗ missing. Zones are about one screen each. Ambient life isn't placed yet in any zone.

| Zone | Landmark | Two heights | Bending path | Secrets | Unreachable hook |
|---|---|---|---|---|---|
| 1 Homestead + grotto cove | ✓ falls + stream | ✓ (shelf is scenery) | ✓ | ✓ grotto, grass | ✓ chest on the shelf |
| 2 Weed garden | ✓ tilled crop beds | ✗ | ✓ | ✓ canopy pocket + dig spot | ✗ |
| 3 Village square | ✓ Inn, well, stall | ✓ (shelf is scenery) | ✗ lane is straight | ✗ | ✗ |
| 4 Blossom Overlook | ✓ blossoms | ✓ carved stairs + hop | ✗ no path on top | ✗ | ✗ |
| 5 Mirror-Dawn Lake | ✓ islet + matched bridges | ✗ | ✓ | ✓ grass | ✗ |
| 6 Woods road + gate | ✓ heavy woods gate | ✓ ridge edge | ✓ | ✓ grass | ✓ gate (story) |
| 7 Sunlit Lookout | ✗ | ✓ carved stairs + hop | ✓ | ✓ cracked wall, grass | ✓ cracked wall |
| 8 Cottage + Pine Ridge | ✓ cottage | ✓ carved stairs + hop | ✓ | ✓ dig spot | ✗ |

## 4. Choices for you

1. **Hook chest on the north shelf** (above the grotto cove). It would be a new chest that opens only with a later tool. Keep it, swap it for something that isn't loot, or drop it?
2. **Village shelf:** scenery only (the draft), or walkable later through the Vine-Hookshot?
3. **Pine Ridge reward:** nothing, Sols, or a Heart-related pickup?

## 5. Remaining art / engine gaps seen in the render

| Gap | Effect |
|---|---|
| `G` (grotto mouth) isn't built in `OverworldTerrain` yet (drawn by `MapBuilder` in preview) | Needed before the field scene loads this map |
| Cobble has no edge tiles | The village square is a hard rectangle |
| Side and north rims of plateaus are thin | The sides of the shelf, buttress and ridges are subtle drops |

## 6. Still to place when porting

These carry over from v1 and aren't in the draft map yet: chimney smoke, interactive `DoorTrigger`s (buildings currently use locked-door notes in the maker), `WaterLife`, `Ambient` butterflies/birds/leaves, Peapod gate-unlock story event, and the grotto interior scene itself.
