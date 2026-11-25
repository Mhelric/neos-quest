# PROGRESS

## Completed in last session
- Initialized the Godot 4.7 project (`project.godot`, viewport, Nearest filter, 8 collision layers, input map, folder structure, `docs/`, `CLAUDE.md`).
- Imported complete **Phase 1 Neo Sprite, Weapon & VFX Pack** into `assets/sprites/characters/`, `assets/sprites/weapons/`, `assets/vfx/`, and `data/neo_socket_anchors.json`:
  - Neo 64×64 sheets: `neo_idle_64x64.png` (6f), `neo_walk_64x64.png` (8f), `neo_swing_64x64.png` (5f full-body), `neo_block_64x64.png` (2f), `neo_roll_64x64.png` (10f grounded).
  - Weapons & VFX: `sword_starlight_tier1.png`, `sword_sheathed_back.png`, `shield_winged_star.png`, `vfx_slash_arc.png`, `vfx_parry_ring.png`.
- Imported complete **Phase 1 Peapod Enemy Pack (Finalized v2.1 4-Leg Redesign)** into `assets/sprites/enemies/`:
  - `peapod_idle_64x64.png` (6f), `peapod_scuttle_64x64.png` (6f 4-leg alternating spider-vine gait), `peapod_spit_64x64.png` (5f 3-dir, zero edge clip), `peapod_stunned_64x64.png` (6f splayed 4-leg dizzy wobble + orbiting stars), `pea_projectile_16x16.png` (normal lime-gold + parried Starlight blue).
  - Unified anatomy to 4 sturdy arched thorny spider-vine legs across all 3 directions and all 4 states, locked to a harmonized botanical palette (`~25` colors, crisp `1px #181822` outline) matching Neo and Arthur's Yard.
- Imported complete cohesive **Arthur's Yard Environment Pack** into `assets/tilesets/`:
  - `arthurs_yard_tileset_32x32.png` (`384 × 256` — seamless painterly meadow grass, transparent-edge feathery dirt path, complete 4-sided rooted cliff plateau, crystal-clear lotus pond, 4-frame animated water).
  - `arthurs_cottage.png` (`156 × 138` — true 45° top-down 3/4 roof depth, cobblestone doorstep, rooted base grass).
  - `arthurs_yard_props.png` (`448 × 320` — all 22 rooted yard props: Oak Tree, Pine Sapling, Stump, 4 intact+cut/broken slashable pairs, orthogonal fences, Signpost, Training Dummy, 3 mossy boulders, Wildflowers; exact AtlasTexture rects documented in `docs/phase1_assets_manifest.md`).
- Added complete hand-pixelled **Phase 1 HUD & UI Pack** into `assets/ui/`:
  - `hud_hearts_16x16.png` (Full / Half / Empty / Dawn Gold), `hud_energy_bar.png` (Prism Frame + Starlight Fill + Low-Energy Flash), `hud_sol_coin_16x16.png` (4f spinning Sol gem), `hud_item_slot_32x32.png` (Standard / Active / Tool frames), `hud_prompt_icons_16x16.png` (`[E]`, `(A)`, Ledge-Hop Arrow, `[!]`).
- Added complete **Arthur's Blacksmith House Interior Pack** into `assets/tilesets/`:
  - `arthurs_interior_tileset_32x32.png` (`384 × 256` — seamless honey-oak floorboards, 3-bay timber & plaster north walls with glowing window, cobblestone hearth pad, and complete dark-oak cutaway room borders + exit doorway jambs).
  - `arthurs_interior_props.png` (`384 × 256` — 14 props: Blacksmith Forge, Anvil, Quench Barrel, Weapon Rack, matched `48 × 56` Closed/Open Dawn-Star Equipment Chest, Neo's Bed, Blueprint & Lantern Table, 2 Stools, Bookshelf, Nightstand, Exit Doormat, Woven Rug).
- **Phase 1 Art Pack is now 100% COMPLETE** (all 25 production PNGs + `data/neo_socket_anchors.json` documented with exact rects/FPS in `docs/phase1_assets_manifest.md`).
- Backed up all local art-pipeline sources, scripts, and visual mockups in gitignored `art_raw/`.

- Committed the 25 Godot `.import` sidecars.
- **Phase 1, step 1 (Core Autoloads) — DONE** (all 21 headless checks pass):
  - `GameState` (`scripts/autoload/game_state.gd`):
    - Fields: `has_sword`, `has_shield`, `hearts` (containers) and `health` (**half-heart units**: 8 = 4 full hearts, `damage(1)` = ½ heart) and `sols` (capped at 999).
    - Methods: `damage()`, `heal()`, `heal_full()`, `add_heart_container()`, `add_sols()`, `spend_sols() -> bool`, `set_flag()`/`has_flag()` for one-shot world state (e.g. `&"arthurs_house_chest_opened"`), `new_game()`, `to_dict()`/`from_dict()` for saves.
    - Signals: `health_changed(current, maximum)`, `sols_changed`, `equipment_changed(item, owned)`, `flag_changed`, `player_died`.
  - `SceneTransition` (`scripts/autoload/scene_transition.gd`, CanvasLayer 100, `#181822` fade):
    - Call `SceneTransition.change_scene(path, spawn_id, facing)`.
    - The target level needs a `Marker2D` in group `spawn_point`, named after `spawn_id`. The player must be in group `player`. Neo is placed on the marker before the fade-in.
    - The fade alone is available as `fade_out()`/`fade_in()`. Signals: `transition_started`, `scene_ready`, `transition_finished`.
    - The last `spawn_id`/`facing` are stored in `last_spawn_id`/`last_facing`.

- **Phase 1, step 2 (Neo Player Controller) — DONE** (29 headless checks pass; screenshots checked for all 4 directions):
  - `scripts/tools/sprite_sheet_loader.gd` (`SpriteSheetLoader`) builds directional `SpriteFrames` from `data/neo_animations.json`. Tweak FPS there, not in code.
  - `scripts/components/weapon_data.gd` (`WeaponData`) + `resources/weapons/sword_starlight_tier1.tres`.
  - `scenes/player/player.tscn` + `scripts/player/player.gd` (`Player`):
    - 8-way movement with Zelda-style 4-way facing (diagonals keep the current facing).
    - IDLE / MOVE / ROLL (i-frames 0.35s) / SLASH (3-hit combo, last hit +1 damage, roll-cancel on settle frames) / SHIELD_PARRY (0.18s window on press) / SHIELD_HOLD (feet planted, d-pad turns the shield, front-only cover) / HURT (knockback, 1s blinking invulnerability).
    - Sockets follow `neo_socket_anchors.json` per frame. Left is mirrored.
    - The hit conventions are in `CLAUDE.md`.
  - `scenes/objects/training_dummy.tscn` (`TrainingDummy`) wobbles and flashes on hit. It can be reused in the yard.
  - `scenes/levels/dev_sandbox.tscn` is the **temporary main scene** (F5). It is a fenced grass yard with 2 dummies, a debug readout, and F1 to simulate a hit from the front.
  - All tuning values (`move_speed` 140, `roll_speed` 260, `parry_window` 0.18, etc.) are `@export`s on `Player`.

## Current active file & exact next task
- **Code track (Claude Code) — Phase 1, step 3 (Arthur's House):**
  - `scenes/levels/arthurs_house.tscn` uses the interior `TileMapLayer`s (floor + walls/borders from `arthurs_interior_tileset_32x32.png`), the prop sprites with collisions, and a forge `PointLight2D`.
  - The **Equipment Chest** (`scenes/objects/equipment_chest.tscn`, layer 8 `interact()`) grants `has_sword` + `has_shield` and sets the flag `&"arthurs_house_chest_opened"`.
  - The front-door trigger calls `SceneTransition.change_scene("res://scenes/levels/blacksmith_yard.tscn", &"from_house")`.
  - Then make `arthurs_house.tscn` the main scene instead of `dev_sandbox.tscn`.
  - After that: `scenes/levels/blacksmith_yard.tscn` and `scenes/enemies/peapod.tscn`.

- **Walk sheet gap repair:** the magenta-removal pass had left see-through holes and slits in Neo's torso and hips. Down row: lines through the arms. Right row: a gap between the cape and the body that changed every frame. They were filled with the darkest neighbouring colour. The tool is `art_raw/scripts/repair_neo_walk.py`; it only works on rows y 32–49, so hair notches and real gaps between the legs are kept. Up to 24 px per frame were filled.
- **Art track (Antigravity) — Neo Block & Side-Walk Redraw — DONE:**
  - Redrew `assets/sprites/characters/neo_block_64x64.png` (`128 × 192`, `2 × 3`: col 0 = guard hold, col 1 = parry thrust; rows = down, up, right) as a complete, closed silhouette with zero transparent holes/notches, head and torso locked to `neo_idle_64x64.png` frame 0, feet grounded at `y = 61`, and shield arm positioned behind `block_shield_socket` (no shield drawn into the sheet). `repair_neo_walk.py` reports `0` filled pixels across all rows.
  - Redrew row 2 (facing right, 8 frames) of `assets/sprites/characters/neo_walk_64x64.png` with head and torso pixels locked identically across all 8 frames (shifted only vertically by `body_dy`), animating only legs, arms, and cape hem with zero hip sway and zero cape-to-body gaps. `repair_neo_walk.py` reports `0` filled pixels across all rows.
- Added `art_raw/.gdignore`, so Godot no longer imports the raw art folder.

## Known bugs / pending tests
- **Shield pose ready to re-enable in JSON.** `neo_block_64x64.png` has been redrawn (closed silhouette, shield arm aligned to `block_shield_socket`, head/torso locked to idle frame 0, feet at `y = 61`, `0` repair fills). `data/neo_animations.json` still points `block`/`parry` at `neo_idle_64x64.png` frame 0; code track can now point `block` (col 0) and `parry` (col 1) back at `neo_block_64x64.png` and verify in-game.
- **Art track (optional): shield-walk animation.** Neo can't walk with the shield up (`shield_move_speed = 0`), because there is no shield-walk sheet and he looked like he was gliding. If one is made (`neo_shield_walk_64x64.png`, 3 rows, legs stepping and torso locked in the guard pose), add it to `data/neo_animations.json`, play it in SHIELD_HOLD while moving, and set `shield_move_speed` to about 55.
- **Gap repair status:**
  - Walk: fixed (rows 32–49).
  - Block / shield: fixed (rows 28–55). This was the cape-and-leg hole when the shield is raised.
  - Swing: fixed (rows 28–49).
  - Left as is on purpose: idle and roll (only outline notches and real gaps behind the legs) and the Peapod sheets (the gaps are real spaces between its thin spider legs; filling them would merge the legs).
  - Run `art_raw/scripts/repair_neo_walk.py <in> <out> [y_start] [y_end]` on any new Neo sheet before committing.
- Not yet play-tested by a human: check that movement and roll speeds, the combo timing and the parry window feel right. Tune them with the `Player` exports.
- Headless tests: inject input with `Input.parse_input_event(InputEventAction)`, not `Input.action_press()`. Injected `action_press` calls don't register as `just_pressed` reliably. Test scripts must not reference `Player`/`GameState` by class name at compile time, because autoloads aren't registered yet when a `--script` compiles.
- `neo_swing_64x64.png` cells (3,0) and (2,2) have art touching the cell's left/right edge. Check in game for clipping at the swing's widest frame. (`peapod_spit_64x64.png` edge-clipping was fixed in the v2.1 redesign.)
- Left-facing uses `flip_h` on the Right row, so socket anchors from `neo_socket_anchors.json` must be mirrored in code (`x -> 64 - x`, `rot_deg -> -rot_deg`).
