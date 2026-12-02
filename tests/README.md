# Tests

Each `verify_*.gd` is a script that `extends SceneTree`. It loads a real scene, drives Neo with injected input, prints `PASS` / `FAIL` lines, and ends with `RESULT n passed, m failed` (or `DONE`). Some suites also save screenshots to `tests/shots/` so you can check the effects by eye.

## Running

```bash
tests/run_tests.sh                    # all suites
tests/run_tests.sh verify_breakables  # one suite
```

You can also run one by hand:

```bash
godot --headless --path . --import          # needed after adding a class_name
godot --path . -s res://tests/verify_hits.gd
```

Suites that take screenshots need a rendered run, so don't pass `--headless`. `verify_player` works headless.

## Suites

| Suite | Covers |
|---|---|
| `verify_run` | Shift run: toggle vs hold, auto-stop, Dash hook, dust |
| `verify_dbox` | Bottom dialogue box, portraits, moods, Neo's lines |
| `verify_ari` | Ari follow, talk and lines, barks, intro event, HUD |
| `verify_hits` | Material hit effects, recoil on stone/metal, hit-stop |
| `verify_breakables` | Grass, pot, crate and bush breaking; Sol/heart drops |
| `verify_nature` | Wind sway shader, grass/wildflower touch bending & rustle, per-ground footsteps |
| `verify_seat` | Sitting on house stools & bed, standing up on move, hold-E sleep + full heal, Ari reactions |
| `verify_fire` | Forge `FireEffect` shader, rising embers, flicker sync with `ForgeLight` |
| `verify_house` | Arthur's House layout, chest, door out to the Blacksmith Yard and back |
| `verify_yard` | Blacksmith Yard layout, collisions, door, footsteps, garden grass, signpost, Peapods, Ari's arrival from the gate |
| `verify_peapod` | Peapod AI, spit, parry and reflect, stun, death |
| `verify_player` | Movement, roll, combo, shield, parry, hurt, sockets |
| `verify_vibe` | R0 16 px reboot test (branch `reboot/16px`): 320×180 view, meadow layout, placeholder Neo walk/roll/swing, roll flowing into walk and run without a speed dip, walking through tall grass, cutting, rock recoil, water and cliff collision, on-screen wobble while walking. Saves `vibe_*.png` at 4× |
| `verify_terrain` | `OverworldTerrain` (`v3` and classic `v2` switch) and `perfect_screen.tscn`: waterfalls, raised water, tilled soil `t`, `3×4`/`4×3` bridges, planted forest, carved stairs, ledge hops, ambient life |
| `verify_catalog` | Map maker catalog (`map_catalog.gd`), `slice_sheets.gd`, `map_builder.gd` pictures and play nodes across all 256+ entries, v3 fence joins, v3 gates, crops, schemas, and `catalog_all.png` contact sheet |
| `verify_map_data` | `MapData` region crop/paste/clear, prefabs, v3 vs v2 bridge rules, placement & shape warnings (raised water, dry waterfalls), legacy id migration, and rebuilding/loading `dawnhearth_field_v2.gd` |
| `verify_map_widgets` | Map maker UI widgets (`sprite_browser.gd`, `minimap.gd`, `inspector.gd`, `help_overlay.gd`): thumbnails, search, groups, favorites, recent, brush sets, coalesced minimap navigation, schema-driven inspector, shortcut sheet. Saves `widgets_*.png` |
| `verify_map_maker` | The map maker (`docs/map_maker.md`): painting tools, features, sprites & paint mode, tiles, clipboard & prefabs, Tools menu, layers & locks, v3/v2 switch, UI scale, export, save/load, Play/Play here, and opening the field draft as a copy. Saves `map_maker_*.png`. Needs a rendered run |
| `verify_house16` | 16 px Arthur's House (branch `reboot/16px`): house and swinging door in the meadow, walking in and out, interior tiles and props, walls, chest (sword + shield), shield walk, Arthur hammering (sparks, forge flare) and talking, table chairs (side-view, one mirrored), work stool and bed (hold-E sleep), crate smash. Saves `house16_*.png` at 4× |

## Writing a new suite

Copy an existing one.

- **Input:** use `Input.parse_input_event(InputEventAction)`, not `Input.action_press()`, so that `just_pressed` registers.
- **Autoloads:** don't name `Player`, `GameState` or other autoloads/classes in type hints at the top level, because autoloads aren't registered yet when a `-s` script compiles. Fetch them with `root.get_node("GameState")` and `load(...)` scripts inside `run()`.
- **Peapods:** free the Peapods in `dev_sandbox.tscn` first, unless the suite is about them, so they don't shoot Neo.

## Status

All 11 suites are passing (Living World Pack steps 1–7 complete).
