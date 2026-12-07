# Neo's Quest

This file is for Claude Code and Antigravity. It is a 2D top-down action-adventure game built in Godot 4.7, written in GDScript.

> [!IMPORTANT]
> **Art direction reboot in progress (2026-11-26).** The game is moving from 64 px art to 16 px tiles, a 32×32 chibi Neo and a 320×180 view, in a Moonshire × Minish Cap style. The work happens on the branch `reboot/16px`, and the 64 px demo is frozen at the tag `legacy-64px-demo`.
> - **Antigravity:** read `docs/reboot_plan.md` and master plan section 7.B before any art or level task. In the reboot plan:
>   - section 10 is your brief;
>   - section 11 is Neo's sprite spec;
>   - sections 12–15 are the sprite-structure, movement, overworld and QA rules, measured from *Minish Cap* and *Moonstone Island*.
>
>   Make **no new 64 px art**; every open 64 px order (Dawnhearth Houses Order #2, the yard art, the rework queue) is paused.
> - **R1.5 style polish (2026-11-28), Neo first:**
>   - Option A Neo and the R1 packs are approved.
>   - The next step is a v2 polish pass on Neo (reboot plan section 11.4), then one "perfect" overworld screen (section 14).
>   - v2 changes are proposals: write `_v2` files with before/after previews, and replace approved files only after the user says yes.
>   - Design comes only from the concept sheets in `art_raw/sources/`.
> - The 64 px numbers further down this file (engine settings, cell sizes, camera zoom, socket anchors) describe the legacy demo until R2–R3 port the game. `docs/reboot_plan.md` and the master plan's section 5 have the new numbers.
> - Placeholder 16 px art lives in `assets/r0_placeholder/`. Final art replaces it file for file (same name, grid and frame count).

Read these before you start a task:
- `docs/reboot_plan.md` is the 16 px reboot plan: why, sizes, the salvage audit, the R0–R3 roadmap and the Moonshire × Minish Cap style blend.
- `docs/neos_quest_master_plan.md` is the design source of truth: scope, races, items, technical specs and roadmap.
- `docs/neos_quest_full_story.md` is the narrative bible. `docs/neos_quest_story_short.md` is its summary.
- `docs/reference_techniques_tmc_moonstone.md` (summary in master plan section 8) breaks down *Minish Cap* and *Moonstone Island* techniques for movement, traversal, world and dungeon building, enemies and tools. **Everything in it is a proposal, not a decision:** before building any `RT-…` item, ask the user which option they want, suggest your pick, and record their answer in master plan section 8B.
- `docs/phase1_assets_manifest.md` lists exact sprite sheet grids, FPS, socket anchors and tileset coordinates for the legacy 64 px demo.
- `PROGRESS.md` is the baton-pass file. Update it at the end of every task.

## Engine settings (already set in `project.godot`)
> **Branch `reboot/16px` (R0 vibe test, `docs/reboot_plan.md`):** the viewport is 320×180 with stretch mode `viewport`, integer scaling and 2D pixel snapping, and the main scene is Arthur's 16 px house `scenes/levels/arthurs_house_16.tscn` (Neo wakes in bed; built from `docs/arthurs_house_16px_blueprint.md`, tested by `tests/verify_house16.gd`). Its front door leads out to the Dawnhearth field `scenes/levels/dawnhearth_field.tscn` (68×44 tiles, built from `docs/dawnhearth_field_blueprint.md`, tested by `tests/verify_field.gd`). The R0 sandbox `scenes/levels/vibe_test.tscn` still works on its own (F6). 16 px levels use 16 px tiles, a 32×32 placeholder Neo (`scenes/player/player_r0.tscn`) and camera zoom 1. 16 px levels set `pixel_view = true` (swaps the 64 px HUD and pause menu for the 16 px `PixelHud` and `PixelPause` in `scripts/ui/`, NeoPixel font `assets/fonts/neo_pixel.fnt`), `area_name` (shown on entry) and `ari_scene` to `res://scenes/companions/ari_r0.tscn`. Hillside stairs are `StairSlope` areas (a full-height lane entered at either end at any height; only left/right walks the diagonal and his height in the lane never drifts; along the planks the lane's bottom rises to `FLIGHT_BOTTOM` so his boots stay on them; up/down moves within the lane and a fresh push past its edge mid-flight hops him off in front or behind; behind the flight straight `StairSide` walls stop him under plank overlays that hide exactly what they cover); plateau front edges keep Neo 4 px back (`CLIFF_GAP`) and are `LedgeEdge` one-way hops (`[E] Jump down` when facing the drop); Ari's sprite draws at `z_index` 30, above all props; land levels: `Level.terrain_height()` gives 0 ground / 1 plateau top, `Player.ground_height` keeps Neo's level on stairs and faces, and `Level.height_of()` lets enemies see, shoot, touch and be hit by Neo only on their own level (cliffs block peas and sight); gates are `FenceGate` (two-leaf picket) and `WoodsGate` (two-leaf side rail). Fence bodies and gates are in group `fence`: the sword never hits through them. The 64 px rules below still describe the legacy demo (tag `legacy-64px-demo`).

- Viewport is 1920×1080. Stretch mode is `canvas_items` and aspect is `expand`. The default texture filter is `Nearest`.
- World tiles are 32×32 on `TileMapLayer`. Character cells are 64×64, mini-bosses 96×96 and bosses 128×128.
- `Camera2D` zoom is 2.5–3×, with `position_smoothing_enabled = true` at speed 8.0.
- PC uses the Forward+ renderer and Android uses Mobile.

## Collision layers
| Layer | Name | Used by |
|---|---|---|
| 1 | World | Walls and obstacles |
| 2 | Player | Player `CharacterBody2D` |
| 3 | PlayerHurtbox | `Area2D` |
| 4 | PlayerWeapon | Weapon and shield-parry `Area2D` |
| 5 | EnemyBody | Enemy `CharacterBody2D` |
| 6 | EnemyHurtbox | `Area2D` |
| 7 | EnemyAttack | Enemy attacks and projectiles (`Area2D`) |
| 8 | Interactables | Chests, statues, doors, push-blocks and ledge triggers |
| 10 | StairSide | The back of `StairSlope` hillside steps; blocks Neo only while he's off the steps |

## Input actions
| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| `move_up`, `move_down`, `move_left`, `move_right` | WASD or arrow keys | Left stick or D-pad |
| `interact` | E | A |
| `attack` | J or left mouse button | X |
| `shield` | K or right mouse button | RB |
| `roll` | Space | B |
| `use_tool` | L | Y |
| `switch_item` | Q | LB |
| `run` | Shift | L3 |
| `pause` | Esc | Start |

## Player node layout (Layered Weapon-Socket)
```
Player (CharacterBody2D)
├── ShadowSprite (Sprite2D)
├── BackSocket (Node2D, drawn behind the body)
├── BodySprite (AnimatedSprite2D)
├── HandSocket (Node2D, drawn in front of the body)
│   ├── WeaponSprite (Sprite2D)
│   ├── ShieldSprite (Sprite2D)
│   └── SlashArcVFX (AnimatedSprite2D)
└── HitboxPivot (Node2D)
```
Sockets keep `z_index` 0. The anchor `z_index` (+1 front, -1 behind) only changes their child order around `BodySprite` (`Player._layer_socket`), so the sword sorts with Neo behind props. Weapons are never drawn into the body sheets. Swapping a weapon or tier only changes `WeaponSprite` through a `WeaponData` resource.

The real scene (`scenes/player/player.tscn`) also has `BackSocket/SheathedSprite`, `HitboxPivot/WeaponHitbox`, `HitboxPivot/InteractArea`, `Hurtbox`, `FeetCollision` and `Camera2D` (zoom 3).

## Hit & interaction conventions (all enemies, props and projectiles follow these)
- **Enemy → Neo:** an enemy attack `Area2D` (layer 7, mask 3) overlaps Neo's `Hurtbox`. It calls `hurtbox.get_parent().receive_hit(damage, source_position)`, where `damage` is in half hearts. The return value is a `Player.HitResult`:
  - `PARRIED`: reflect the projectile.
  - `BLOCKED`: the projectile is destroyed.
  - `HIT`: Neo took damage.
  - `IGNORED`: Neo is invulnerable.
- **Neo → targets:** the sword hits areas or bodies on layer 6 (EnemyHurtbox) or 8 (Interactables). It calls `take_hit(damage: int, source_position: Vector2)` on the area, or on its parent if the area has no such method. Each target is hit at most once per swing.
- **Interact:** pressing `interact` calls `interact(player: Player)` on the nearest layer-8 area or body (or its parent) in front of Neo.
- **Enemies** are `CharacterBody2D` (layer 5, mask 1|2|5, `motion_mode` floating) with the origin at their feet, in group `enemy`. They have a `Hurtbox` (layer 6) whose parent has `take_hit`, and optionally a `ContactHitbox` (layer 7, mask 3). Projectiles that Neo can parry implement `reflect()` and then call `take_reflected_hit(damage, source_position)` (falling back to `take_hit`) on the enemy they hit. See `scripts/enemies/peapod.gd` and `pea_projectile.gd`.
- **Dialogue & companions:** NPC and companion lines are JSON files in `data/dialogue/`, read through `DialogueBook`. Important speakers in `data/dialogue/speakers.json` (`ari`, `neo`) use the bottom dialogue box with 64×64 6-mood portraits (`Portraits`: `neutral`, `happy`, `angry`, `surprised`, `sad`, `embarrassed`); barks and minor NPCs use head bubbles (`Dialogue.bark`). Companions are in group `companion` and implement `interact(player)`. Neo talks to the nearest one when nothing else is in front of him. Each level sets `area_id`, which dialogue `when` conditions match against. Player options live in the `Settings` autoload. The HUD styles are described in `docs/hud_concepts.md`.
- **Levels & Living World:** Levels extend `Level` (`scripts/levels/level.gd`) and set `room_rect`. Doors are `DoorTrigger` areas. Static props are `AtlasProp` nodes (`sway` uses `resources/shaders/wind_sway.gdshader`, `bend_on_touch` bends grass/wildflowers with leaf rustle, `hit_material` auto-builds a `HitSurface` reacting via `HitMaterials` / `data/hit_materials.json` with sword `RECOIL` on `stone`/`metal`). Buildings and walls (house walls, the cottage) never get a hit surface: the sword passes them silently. Broken `Breakable` leftovers lie `flat_on_floor`. `Signpost` extends `AtlasProp` (readable `lines`, `[!]` prompt). `Breakable` extends `AtlasProp` to swap to `broken_region` and roll `Pickup.drop_from_table()` (`data/drop_tables.json`). `Seat` (`CHAIR`/`BED`) sits Neo down (`State.SIT`; holding `interact` on a bed sleeps and heals full). `FireEffect` (`resources/shaders/forge_fire.gdshader` + rising embers, synced to a `PointLight2D`) handles animated fire. `Fx` creates code-made pixel bursts, impact marks, flashes, and camera shake. Running (`run`, toggle/hold via `Settings.run_mode`) has a `GameState.has_dash` burst hook and per-ground footsteps read from `"ground"` TileSet custom data.
- Animation and anchor data live in `data/neo_animations.json` and `data/neo_socket_anchors.json`. `SpriteSheetLoader` builds `SpriteFrames` named `<anim>_<down|up|right>`. Left uses `flip_h`, with anchors mirrored in code.

## Overworld generation standards (16 px Moonstone × TMC quality)
Follow this standard for every 16 px overworld level going forward (modeled after Dawnhearth Field v3):
- **Seamless multi-material terrain blending:** Always render `v3` overworld areas through `OverworldTerrain`'s stacked `GroundBase` / `GroundMid` / `Ground` layers with cached alpha-blended `cobble`, `soil`, `water`, and cliff rim textures so dirt paths, stone plazas, tilled soil, water shorelines, and cliff rims merge cleanly without green halos or harsh rectangular seams (`soil` prioritized ahead of `dirt`).
- **Organic cliffs, rivers & waterfalls:** Use stepped organic cliff terraces and curved shorelines; feed waterfalls with continuous upper rivers that run cleanly off map edges (e.g. `row 0`) without blunt cut-offs, using 3-wide waterfalls (`cliff_waterfall_3w` / `cliff_waterfall_3w_tall`) and matching plunge pools where space permits.
- **Zero clipping for trees & props:** Enforce strict multi-tile placement clearance in map builders—trees must stand on uniform land height across their `3×3` neighborhood plus `r - 2` (never straddling cliff rims/faces) and stay clear of roads, cobble, water, and soil edges; rocks and bushes must stay off material edges and cliff rims.
- **Tidy crops & organized lighting/signage:** Place crops squarely inside full tilled soil beds (`soil == 15`) in coherent rows with clean borders; organize lanterns, banners, lampposts, and signposts intentionally in symmetrical framing or paired at real bridges, gates, plazas, and road forks—never randomly scattered.
- **Living world & visual QA:** Keep pond fish contained to `is_open_water()`, enrich areas with `WaterLife`, `Ambient` butterflies/birds/leaves/sparkles, and `SunlitMotes`, and always visually inspect full stitched overviews and zoomed region crops before presenting a map.

## Folder structure
```
assets/      sprites/{characters,enemies,weapons}, tilesets, vfx, ui, audio/{music,sfx}, fonts
scenes/      player, enemies, levels, ui, objects
scripts/     autoload, player, enemies, components, tools (@tool editor helpers)
resources/   .tres data such as weapons and enemies
data/        JSON data such as dialogue, socket anchors and Memory Shard tables
docs/        design documents
```
Keep each script next to its scene type (`scenes/player/player.tscn` pairs with `scripts/player/player.gd`). Use snake_case for files and PascalCase for `class_name`.

## Code rules
- Use GDScript 2.0 with static typing everywhere, for example `var speed: float = 160.0` and `func take_damage(amount: int) -> void:`.
- Code first: keep `.tscn` files to the node hierarchy only. Put logic, state machines and data in `.gd`, `.tres` and JSON files. Never embed large sub-resources or hand-edit TileMap byte data.
- Use signals for loose coupling between nodes and autoloads for global state (`GameState`, `SceneTransition`, `Settings`, `Dialogue`, `HUD`, `PauseMenu`).
- Never hand-edit `.godot/` or `*.import` files.

## Git
- `.godot/` is ignored. Commit source files, `.import` sidecars and `*.uid` files.
- Use small commits with an imperative subject line.
