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
| `verify_house` | Arthur's House layout, chest, doors |
| `verify_peapod` | Peapod AI, spit, parry and reflect, stun, death |
| `verify_player` | Movement, roll, combo, shield, parry, hurt, sockets |

## Writing a new suite

Copy an existing one.

- **Input:** use `Input.parse_input_event(InputEventAction)`, not `Input.action_press()`, so that `just_pressed` registers.
- **Autoloads:** don't name `Player`, `GameState` or other autoloads/classes in type hints at the top level, because autoloads aren't registered yet when a `-s` script compiles. Fetch them with `root.get_node("GameState")`.
- **Peapods:** free the Peapods in `dev_sandbox.tscn` first, unless the suite is about them, so they don't shoot Neo.

## Status

`verify_breakables` currently errors out after the breaking checks and hangs until its 5-minute time limit. This is the known step 4 issue in `PROGRESS.md`: the test names `Pickup` at compile time.
