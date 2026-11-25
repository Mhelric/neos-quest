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
  - `scenes/levels/dev_sandbox.tscn` is a fenced grass yard with 2 dummies, a debug readout, and F1 to simulate a hit from the front. Since step 3 it stands in for the Blacksmith Yard (see below).
  - All tuning values (`move_speed` 140, `roll_speed` 260, `parry_window` 0.3, etc.) are `@export`s on `Player`.

- **Phase 1, step 3 (Arthur's House) — DONE** (28 headless checks pass; screenshots checked):
  - `scenes/levels/arthurs_house.tscn` + `scripts/levels/arthurs_house.gd` is the **main scene** (F5). The room is 12×8 tiles, with rows 0–1 as the north wall. The layout follows `art_raw/previews/arthurs_interior_mockup_v2.png`.
  - Floor and walls are two `TileMapLayer`s using `resources/tilesets/arthurs_interior.tres`. They're painted from code (`@tool`, so they show in the editor) **only while the layer is empty**. Hand-painted tiles saved in the editor win. Wall collisions are built at runtime, with a 32 px door gap in the south wall.
  - The forge `PointLight2D` (radial gradient made in code, flickers) sits under a `CanvasModulate` dim.
  - New reusable pieces:
    - `AtlasProp` (`scripts/components/atlas_prop.gd`, `@tool`): a StaticBody2D whose origin is the prop's foot. Set `atlas` + `region` (from the manifest), `base_size` for collision, and `flat_on_floor` for rugs and mats.
    - `DoorTrigger` (`scripts/components/door_trigger.gd`): an Area2D with `target_scene`, `target_spawn` and `arrive_facing`.
    - `EquipmentChest` (`scenes/objects/equipment_chest.tscn`): shows an `[E]` prompt when Neo is near. `interact()` grants `has_sword` + `has_shield`, sets `&"arthurs_house_chest_opened"` and pops the reward icons. It stays open when Neo comes back.
    - `Level` (`scripts/levels/level.gd`): the base for every level. It puts Neo on the `start` marker when the level is run directly and fits the camera to `room_rect`. Rooms smaller than the screen are centred with a still camera; bigger areas scroll and stop at their edges.
  - `SceneTransition` now also applies `facing` and snaps the camera (no smoothing slide) when it places Neo.
  - The front door leads to `dev_sandbox.tscn` (`from_house`). The sandbox has a doormat at the top that leads back (`from_yard`). The sandbox only resets `GameState` when it's run directly (F6), not when Neo walks in.
- **Neo block & side-walk redraw (Antigravity) applied:** `block`/`parry` in `data/neo_animations.json` use `neo_block_64x64.png` again (col 0 = guard, col 1 = parry thrust). Checked in game in all 4 directions: no gaps around the shield, and the side-walk torso is locked with no hip sway.

- **Phase 1, step 4 (Peapod enemy) — DONE** (22 headless checks pass; screenshots checked):
  - `scenes/enemies/peapod.tscn` + `scripts/enemies/peapod.gd` (`Peapod`, group `enemy`):
    - States: IDLE / WANDER (stays near its home spot) → SCUTTLE once Neo is within `aggro_range` 190. It keeps a 80–130 px mid-range, backing off, closing in, or circling sideways.
    - **Straight shots only:** when its spit is ready it moves sideways onto Neo's row or column (`align_tolerance` 5 px, gives up after `align_give_up` 2.5 s), then spits straight up, down, left or right.
    - WINDUP: the puffed-cheek spit frame is held for `windup_hold` 0.5 s as the parry cue. Then SPIT fires a pea (115 px/s) on spit frame 2. It stays planted while its pea is on the way or coming back reflected (up to `watch_pea_time` 2.2 s), then goes back to SCUTTLE (`spit_cooldown` 1.9 s, first shot after 0.9 s).
    - Damage: `take_hit` (sword) does 1 damage with knockback; while STUNNED it does ×2. `take_reflected_hit` (parried pea) does 1 damage and STUNNED for 2.6 s. Body contact deals ½ heart. `max_health` 4. On death it breaks apart into pixels (`PixelDissolve`, `death_time` 0.8 s), then emits `defeated`.
    - Animations and muzzle points are in `data/peapod_animations.json`. All tuning values are `@export`s.
  - `scenes/enemies/pea_projectile.tscn` + `scripts/enemies/pea_projectile.gd` (`PeaProjectile`):
    - Flies along the ground plane, drawn at muzzle height with a ground shadow.
    - On Neo's hurtbox: PARRIED → `reflect()` (flies straight back along its line at 1.8× speed with Starlight-blue frames, now on layer 4 and hits EnemyHurtbox). BLOCKED/HIT → pops. IGNORED (rolling) → flies on. It also pops on walls and props.
  - `PixelDissolve.play(sprite, duration) -> Tween` (`scripts/components/pixel_dissolve.gd` + `resources/shaders/pixel_dissolve.gdshader`) is the reusable enemy death effect: a white flash, then the sprite gets chunkier (1→2→4→8 px blocks) and the blocks blink out.
  - Parrying was made easier on request: `parry_window` went from 0.18 to 0.3 s, the wind-up from 0.35 to 0.5 s, and the pea from 130 to 115 px/s.
  - `ShadowTexture.get_ellipse(size)` (`scripts/components/shadow_texture.gd`) is a shared ground-shadow helper.
  - There are 2 Peapods in `dev_sandbox.tscn` for now. Run from the house: open the chest, go out the door, fight.

## Current active file & exact next task
- **Code track (Claude Code) — Phase 1, step 5 (Blacksmith Yard):** `scenes/levels/blacksmith_yard.tscn` (extends `Level`), using the yard tileset, `arthurs_cottage.png` and the yard props (AtlasProp). It has cuttable grass tufts that drop Sols/hearts, and 2–3 Peapods. Repoint the house `FrontDoor.target_scene` from `dev_sandbox.tscn` to it, and add a `from_house` marker by the cottage door plus a DoorTrigger back (`from_yard`).
- The user has a list of bugs to report after step 4. Handle those first.

- **Walk sheet gap repair:** the magenta-removal pass had left see-through holes and slits in Neo's torso and hips. Down row: lines through the arms. Right row: a gap between the cape and the body that changed every frame. They were filled with the darkest neighbouring colour. The tool is `art_raw/scripts/repair_neo_walk.py`; it only works on rows y 32–49, so hair notches and real gaps between the legs are kept. Up to 24 px per frame were filled.
- **Art track (Antigravity) — Neo Block & Side-Walk Redraw — DONE:**
  - Redrew `assets/sprites/characters/neo_block_64x64.png` (`128 × 192`, `2 × 3`: col 0 = guard hold, col 1 = parry thrust; rows = down, up, right) as a complete, closed silhouette with zero transparent holes/notches, head and torso locked to `neo_idle_64x64.png` frame 0, feet grounded at `y = 61`, and shield arm positioned behind `block_shield_socket` (no shield drawn into the sheet). `repair_neo_walk.py` reports `0` filled pixels across all rows.
  - Redrew row 2 (facing right, 8 frames) of `assets/sprites/characters/neo_walk_64x64.png` with head and trimmed athletic torso pixels locked identically across all 8 frames (shifted only vertically by `body_dy`), animating only legs, arms, and cape hem with zero hip sway, zero belly bulge, and zero cape-to-body gaps. `repair_neo_walk.py` reports `0` filled pixels across all rows.
- Added `art_raw/.gdignore`, so Godot no longer imports the raw art folder.
- **Art track (Antigravity) — Phase 2 Ari (Whisp) Sprite Pack — DONE:**
  - Built 5 spoiler-free pearlescent starlight-aqua & dawn-gold `48 × 48` 3-row directional sprite sheets in `assets/sprites/characters/` from `art_raw/sources/ari_whisp_concept.jpg`:
    - `ari_whisp_idle_48x48.png` (6f hover/flutter/blink), `ari_whisp_fly_48x48.png` (6f companion flight), `ari_whisp_dash_48x48.png` (4f grate-squeeze comet zip + ribbon), `ari_whisp_glow_48x48.png` (6f lantern pulse golden aura ring), `ari_whisp_scold_48x48.png` (4f tsundere scold glare + anger spark).
  - Added `SpriteSheetLoader`-compatible `data/ari_whisp_animations.json` and created `docs/phase2_assets_manifest.md`.
  - Backed up Ari (Whisp), Princess Ira (Human), and Princess Ira (Hybrid) finalized anime concept sheets + Ari previews/GIFs in gitignored `art_raw/`.

## Known bugs / pending tests
- **Art track (optional): shield-walk animation.** Neo can't walk with the shield up (`shield_move_speed = 0`), because there is no shield-walk sheet and he looked like he was gliding. If one is made (`neo_shield_walk_64x64.png`, 3 rows, legs stepping and torso locked in the guard pose), add it to `data/neo_animations.json`, play it in SHIELD_HOLD while moving, and set `shield_move_speed` to about 55.
- **Gap repair status:**
  - Walk: fixed (rows 32–49).
  - Block / shield: redrawn by Antigravity (0 repair fills) and back in use.
  - Swing: fixed (rows 28–49).
  - Left as is on purpose: idle and roll (only outline notches and real gaps behind the legs) and the Peapod sheets (the gaps are real spaces between its thin spider legs; filling them would merge the legs).
  - Walk legs (y 40–63): fixed. The down-walk frames 0 and 4 had a 1 px see-through line across the stepping leg at the knee, so the leg looked detached. Small holes between the legs and the cape (all 3 rows, 85 px in total) were filled too. The tool is `art_raw/scripts/repair_neo_legs.py <in> <out> <rows> [y0] [--dry]`; `--dry` only reports.
  - Run `art_raw/scripts/repair_neo_walk.py <in> <out> [y_start] [y_end]` on any new Neo sheet before committing. Then run `repair_neo_legs.py --dry` on it as well, to check the legs.
- Not yet play-tested by a human: walk through Arthur's House (chest, door, yard and back). Also check that movement and roll speeds, the combo timing and the parry window feel right. Tune them with the `Player` exports.
- Headless tests: Peapods in `dev_sandbox.tscn` will shoot Neo during player-only tests, so free them first. Inject input with `Input.parse_input_event(InputEventAction)`, not `Input.action_press()`. Injected `action_press` calls don't register as `just_pressed` reliably. Test scripts must not reference `Player`/`GameState` by class name at compile time, because autoloads aren't registered yet when a `--script` compiles.
- `neo_swing_64x64.png` cells (3,0) and (2,2) have art touching the cell's left/right edge. Check in game for clipping at the swing's widest frame. (`peapod_spit_64x64.png` edge-clipping was fixed in the v2.1 redesign.)
- Left-facing uses `flip_h` on the Right row, so socket anchors from `neo_socket_anchors.json` must be mirrored in code (`x -> 64 - x`, `rot_deg -> -rot_deg`).
