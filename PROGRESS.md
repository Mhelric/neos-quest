# PROGRESS

> [!IMPORTANT]
> **Current focus (2026-11-26): the 16 px art direction reboot** on the branch `reboot/16px` (Moonshire × Minish Cap style; plan in `docs/reboot_plan.md`). The 64 px demo is frozen at the tag `legacy-64px-demo`. Make no new 64 px art; every open 64 px order is paused. The live task list is under "Next up" further down. Antigravity's brief is `docs/reboot_plan.md` section 10.
>
> **R1.5 style polish (2026-11-28), Neo first:** `docs/reboot_plan.md` was rewritten around measured *Minish Cap* sprite craft and *Moonstone Island* world structure.
> - Neo's v2 polish list is in section 11.4.
> - The sprite and animation rules are in section 12, movement in section 13, and the overworld look and screen recipe in section 14.
> - v2 changes to approved art are proposals: deliver `_v2` files and previews, and the user approves before anything is replaced.

## Completed in last session
- **(Claude Code, 2026-12-13) Peapod v5 rejected and deleted** (the user keeps the current Peapod). **Arthur and Andres colour check:** every live sheet already uses 18 colours per character, all on the master palette, so they meet the ≤ 20 rule; no redraw needed.
- **(Claude Code, 2026-12-10) First Gemini character sheets filed** from the user's batch in `Downloads/sheets`. They are saved in `art_raw/sources/`, a git-ignored folder, so they stay local.
  - **Enemies (sheet + variants):**
    - Peapod (`peapod_charsheet.jpg`, now the full-resolution original)
    - Snagtooth Lancer (sheet + variants)
    - Mallow (sheet + variants)
    - Nightflit (sheet + variants)
    - Rootgnasher (sheet + variants)
    - Clinkerback (sheet only; variants still to do)
  - **Species:** Philadean and Light Elf.
  - **Still to generate:**
    - Enemies #7–19 and the 4 Glintgrabber thieves
    - Clinkerback variants
    - 14 species sheets (Dark Elf through Grimalkin)
  - The batch also had 11 dialogue-portrait mood grids (Ari, Arthur, Andres, Ira, Lazira, Neo; painted and pixel versions). I didn't file them because `art_raw/sources/portraits/` already holds each character's sheet.
- **(Claude Code, 2026-12-10) Gemini prompts for species character sheets:** `docs/species_reference_prompts.md` has 16 prompts (Nano Banana 3) covering the 13 races. Goblinkind is split into Goblin, Hobgoblin and Moblin, and the Elves into Light and Dark.
  - Each sheet has FRONT / BACK / SIDE and one ACTION pose, using `arthur_concept.jpg` as the style and layout reference.
  - The Whisp prompt also attaches `ari_whisp_concept.jpg`, and the Florakin prompt also attaches `peapod_charsheet.jpg`.
  - Save results to `art_raw/sources/species_<file>_charsheet.jpg`. Each sheet needs the user's approval.
- **(Claude Code, 2026-12-09) Classic Peapod v4 (32×32) — rejected; the user keeps the current Peapod (2026-12-13).**
  - Design source: `art_raw/sources/peapod_v4_reference.webp` (round pod head, spiky leaf crown + curled tendril, angry gold eyes, round cannon mouth front / trumpet snout side, moss thorax, thin spider legs with brown claws).
  - Builder: `art_raw/scripts/build_peapod_v4_ref_claude.py` (ASCII part maps + procedural 1 px legs → 4x paint → Aseprite CLI snap + quantize → Aseprite sheet pack; work files in `art_raw/work/peapod_v4/`). `--model` renders a quick one-frame-per-anim board.
  - Candidates (drop-in grids, rows down/up/right, ground y=29): `art_raw/candidates/peapod_{idle,walk,spit,stunned}_v4_32x32.png` (6/6/5/6 frames). QA 14–15 colours, 0 off-palette, no-copy PASS.
  - Previews: `art_raw/previews/peapod_v4_vs_current_compare.gif` (current vs v4, all anims, 3 directions), per-anim sheets and per-direction GIFs `peapod_*_v4_32x32_*`.
  - On approval: copy over `assets/r0_placeholder/peapod_*_32x32.png`, back up the old ones in `art_raw/backups/`, and check the muzzle offsets in `data/peapod_r0_classic_animations.json` (v4 mouth sits at about (0,-11) down / (11,-14) right). Variants (acorn/blossom/sunband) are not redrawn yet.
  - Note: the uncommitted 64 px `assets/sprites/enemies/peapod_*_64x64.png` changes on `art/peapod-sheet-rework` were left untouched.
- **(Claude Code, 2026-12-10) Gemini prompts for enemy character sheets:** `docs/enemy_reference_prompts.md` has the prompts (Nano Banana 3).
  - The user's new Peapod sheet is saved as `art_raw/sources/peapod_charsheet.jpg`. It is the style and layout reference: FRONT / BACK / SIDE on top, ATTACK and DEATH below, white background, title at the top left.
  - One sheet prompt per enemy (#2–19, plus 4 Glintgrabber thieves), each with its own attack and death pose, plus a front-view variants prompt where the enemy has variants.
  - Save results to `art_raw/sources/<file>_charsheet.jpg`. Each sheet needs the user's approval before sprite work starts.
- **(Claude Code, 2026-12-09) Enemy roster decided:** `docs/enemy_roster.md` lists the 20 base enemy archetypes. Each entry has its home region, size, behaviour loop, the tool or weapon that counters it, and its variants (about 45 variants in all).
  - **User decisions:**
    - Keep all 20.
    - The death thief (**Glintgrabber**) counts as one of the 20.
    - Every enemy gets a new creative name. The Peapod keeps its name because the lore, the boss *Mother Peapod* and the existing code use it.
  - **Recorded in the master plan:** the content-caps row links to the roster, and RT-TOOL-02 is marked decided at roster level.
  - **Dracons stay friendly:** the Dracon Flame-Berserker mini-boss is the only hostile Dracon.
  - **Not built yet:** the engine work, RT-ENM-01 / 03 / 04.
- **(Antigravity, 2026-12-08, branch `feat/dawnhearth-moonstone-overworld`) Dawnhearth Village Overworld Regeneration (Moonstone Island × TMC Quality), Multi-Layer Tileset Blending & Feel Polish:**
  - **Seamless Multi-Layer Terrain Blending (`scripts/levels/overworld_terrain.gd`):** Added cached `ImageTexture` alpha-blending (`_blend_texture`) for `v3` cobble curbs, tilled soil, water shorelines, and cliff rims paired with stacked `GroundBase` / `GroundMid` / `Ground` layers so cobble, soil beds, dirt paths, water edges, and cliff rims merge smoothly without grass halos; prioritized `soil > 0` ahead of `dirt > 0` on `Ground`.
  - **Fish Swim Containment (`scripts/components/water_life.gd`):** Guarded `_swim_fish()` with `is_open_water(next)` so pond fish never swim across concave shorelines onto dry paths.
  - **Organic Moonstone-Inspired Terrain & Layout (`data/maps/dawnhearth_field_v2.gd`, rebuilt via `art_raw/scripts/build_field_v2_map.py`):** Reshaped cliffs into stepped organic Tier 1 & Tier 2 ridges, widened headwaters into a continuous off-screen north river feeding a 3-wide tall waterfall (`cliff_waterfall_3w_tall`) and `3×3` plunge pool into Mirror-Dawn Lake crescent, smoothed dirt lanes & symmetrical `4×7` crop beds, opened the rounded cobble village square around the Dawn-Star `2×2` mosaic (`cols 34..35, rows 15..16`), organized signs, lampposts, lanterns, and banners symmetrically, and enforced multi-tile tree/prop clearance (`264` objects, `145` decals, `16` tiles, `errors: 0`, `unreached ground cells: 0`).
  - **Living-World & Movement Feel (`scripts/levels/dawnhearth_field.gd`, `scripts/player/player.gd`):** Scaled up Mirror-Dawn Lake `WaterLife`, expanded `Ambient` butterflies/birds/leaves/sparkles, added `SunlitMotes` (`CPUParticles2D`), and added sprint/dash footstep dust puffs via `footstep` frame events.
  - **Scale-Normalized Overview Stitch & Tests (`tests/verify_field.gd`, `docs/images/dawnhearth_field_map.png`):** Normalized `shot()` and whole-field stitching by `canvas_transform.get_scale()` so stitched renders stay crisp regardless of window display scale.
- **(Claude Code, 2026-12-07) Dialogue portraits — NEW METHOD: pixelize concept expression heads (for Antigravity).** The user rejected every 48 px portrait candidate (`art_raw/candidates/portraits/*_48x48.png`) and every hand-drawn 64 px style test. Portraits are now made by **pixelizing painted expression heads**. Proof of concept: `art_raw/candidates/portraits64/queen_lazira_portrait_pixelized_64x64.png` (preview `art_raw/previews/queen_lazira_portrait_pixelized_board.png`), built by `art_raw/scripts/build_portraits_pixelize_claude.py`.
  - **Antigravity's job: generate the source head images** on its platform, one image per mood, for each important speaker (Ari, Arthur, Andres, Ira, Lazira; not Neo, per REWORK_NOTES). Moods, in this order: `neutral`, `happy`, `angry`, `surprised`, `sad`, `embarrassed`.
  - **Source image rules:** match that character's concept sheet in `art_raw/sources/` (same face, hair, colours, outfit; the Lazira expression heads on `queen_lazira_concept.jpg` are the model). Head and shoulders, front or slight 3/4 facing right, centred, top of hair (or crown) near the top edge, collar or shoulders at the bottom. **Pure white background**, no vignette, no text, no circle frame. Square, ≥ 400×400. Clear, bold eyes and mouth: details thinner than ~6 px at 400 px vanish at 64 px. Flat, even light from the top-left; avoid heavy face shadows (they turn into hair-coloured patches).
  - **Where to save:** `art_raw/sources/portraits/<character>_<mood>.png` (e.g. `queen_lazira_angry.png`).
  - **Pixelize (run the script):** add the character to `CHARS` in `build_portraits_pixelize_claude.py` with its crops (or full-image boxes) and its material rules, then run `python art_raw/scripts/build_portraits_pixelize_claude.py <character>`. Steps:
    1. Crop, then flood-fill the white backdrop from the edges to transparent (`knock_out_white`, threshold 232).
    2. Contrast ×1.15, Lanczos downscale to 64×64, unsharp mask, alpha cut at 128.
    3. `material_map`: classify each pixel by hue and saturation into a material (ink if luminance < 48; near-white with saturation < 0.07 → `#f4f1ea`; gold; skin; otherwise the hair/default ramp), then pick that material's ramp tone by luminance. This step stops cool grey hair snapping to tan and face shadows turning violet. Each character needs its own ramps and hue tests (Lazira: hair = the lavender ramp `eadcff/bfa3eb/876eb5/5b4478/3b284d`, skin = `ffdbb8/ebaf86/bd7b5a`, gold = `ffd25a/d69838`).
    4. Aseprite CLI (batch Lua): set the character's palette subset (`.gpl`, index 0 is a magenta mask so the ink isn't treated as transparent), convert to indexed with no dither, back to RGB.
    5. Tidy single orphan pixels, add the `#1b1926` outer outline, run `qa` (≤ 20 colours, 0 off-palette) and `no_copy_check`, save the 6× board.
  - **Output:** one sheet per character, `art_raw/candidates/portraits64/<character>_portrait_64x64.png`: 384×64, 6 columns in mood order, 64×64 each, as `data/dialogue/speakers.json` expects. Candidates only; wait for the user's approval before copying to `assets/sprites/portraits/` and wiring `speakers.json`.
  - **Known fixes after pixelizing:** look at each face at 6×. Recolour stray hair-coloured patches on skin, make sure both eyes have a dark lash line and a 1 px highlight, and keep the mouth readable (2–4 px). Lazira's expression heads have no crown, so add it on top or crop the sheet's front bust for her neutral.
- **(Antigravity, 2026-12-07, branch `feat/p1-dawnhearth-gaps`) P1 Dawnhearth Field Gaps Complete:**
  - **16 px Cave / Grotto Kit (`assets/tilesets/cave_16px/`, `resources/tilesets/cave_16.tres`):** Built `cave_tileset_16px.png` (`192×96`: calm outline-free cave stone floor, 2-row organic north rock walls + moss/crack variants, shallow spring puddle autotile, cutaway rock borders, inner concave corners, and `3×2` daylight exit arch), `cave_props_static_16px.png` (stalagmites, blue/gold/purple Dawn crystals, boulders, crates, barrels, ruin pillars), `anim_cave_torch_4f.png`, `anim_crystal_glint_4f.png`, and `manifest.json` via `art_raw/scripts/build_cave_16px_kit.py` (`0` off-palette, `0` semi-alpha).
  - **Native `G` Cave Mouths & Enterable Dawnhearth Grotto (`scenes/levels/dawnhearth_cave_16.tscn`, `scripts/levels/dawnhearth_cave_16.gd`):** Wired `G` natively into `OverworldTerrain` (`caves` list, doorway opening in `_collide_faces`, ledge-hop exclusion) and updated `map_data.gd` / `map_builder.gd` / `dawnhearth_field.gd` (`CaveDoor` + `from_cave` spawn). Added the `16×12` playable grotto with flickering torches, crystal lights, spring puddle, and `GrottoChest` (`25` Sols, flag `dawnhearth_cave_chest`).
  - **Overworld Cliff Plateau Rim Polish (`assets/tilesets/overworld_16px/overworld_cliffs_v3_16px.png`):** Strengthened the north (`NW, N, NE`), side (`W, E`), and inner-corner (`In_NW, In_NE, In_SW, In_SE`) rims via `art_raw/scripts/polish_cliff_rims_v3.py` (backup in `art_raw/backups/`, `0` off-palette, `0` semi-alpha) so elevated shelves and buttresses read clearly.
  - **Dawnhearth Village Building Interiors (`assets/tilesets/interior_16px/village_interior_props_16px.png`, `scripts/levels/village_interior_16.gd`):** Built 20 tailored props (Herbalist, General Store + smug counter cat, Rising Dawn Inn, Woodcutter Cottage) registered in `interior_16px/manifest.json` (`village_props`) and `scripts/tools/map_maker/map_catalog.gd`, plus 4 enterable scenes (`herbalist_cottage_16.tscn`, `general_store_16.tscn`, `rising_dawn_inn_16.tscn`, `woodcutter_cottage_16.tscn`) wired into `dawnhearth_field.gd` with `from_herbalist` / `from_store` / `from_inn` / `from_woodcutter` return spawns.
  - **Tests:** Added `tests/verify_p1_interiors.gd` (`37/37` PASS) and updated `tests/verify_field.gd` for the enterable `HerbalistCottage` door.
  - **Queued Next Priorities (P2–P4):** P2 = Whispering Woods tileset extension & Overgrown Vine Shrine (Dungeon 1) tileset/puzzle props; P3 = Phase 2 tools/props (Vine-Hookshot, Phyllis Save Statue, Memory Shard) & swimming/grate-squeeze/hookshot traversal; P4 = in-game SFX & BGM (`assets/audio/`).
- **(Claude Code, 2026-12-07) Queen Lazira front view v2 — candidate, waiting for approval.**
  - New Pillow → Aseprite CLI pipeline: `art_raw/scripts/build_queen_lazira_front_claude.py` paints the ASCII map at 4x with a soft light pass, then Aseprite 1.3.13 (batch Lua) snaps it to the 32×32 grid, quantizes to `neos_quest_16px` (indexed, no dither) and packs the sheet + JSON (work files in `art_raw/work/queen_lazira/`).
  - **Front view APPROVED by user (2026-12-07).**
  - **Idle (down) v2 — candidate, waiting for approval:** `art_raw/candidates/queen_lazira_idle_v2_32x32.png` (4 frames, 5 fps: base · breath (head sinks 1 px, hem flares 1 px) · base · blink), built by `art_raw/scripts/build_queen_lazira_idle_claude.py` through the same Aseprite pipeline; QA 17 colours, no-copy PASS, GIF `art_raw/previews/queen_lazira_idle_v2_32x32_8x.gif`. **Down row APPROVED (2026-12-07).** Up (back: braid band, long hair over cape) and right (profile; left = flip_h) rows added → full 128×96 sheet (rows down/up/right, 4 frames each; up has no blink). Up/right APPROVED (2026-12-07) → promoted to `assets/r0_placeholder/queen_lazira_idle_32x32.png` + `assets/r0_placeholder/queen_lazira_32x32_manifest.json` (Godot generates the `.import` on next editor open). Next: walk.
  - **Walk v2 — APPROVED (2026-12-07), promoted to `assets/r0_placeholder/queen_lazira_walk_32x32.png` + manifest `walk` entry:** `art_raw/candidates/queen_lazira_walk_v2_32x32.png` (128×96, down/up/right, 4 frames @ 8 fps, regal glide: hem rows 28–31 sway ±1 px on contact frames, head sinks 1 px on passing frames), built by `art_raw/scripts/build_queen_lazira_walk_claude.py`; 17 colours, no-copy PASS, GIFs `queen_lazira_walk_v2_32x32_{down,up,right}_8x.gif`. GIFs `queen_lazira_idle_v2_32x32_{down,up,right}_8x.gif`.
  - **Shadow cast v2 (down row) — candidate, waiting for approval:** `art_raw/candidates/queen_lazira_cast_v2_32x32_down.png` (5 frames, cast_frame 2, durations 140/90/220/120/200 ms), built by `art_raw/scripts/build_queen_lazira_cast_claude.py`. Real body motion per REWORK_NOTES §4: lean-away + sink anticipation, gather in the cupped hand, lean-in release with arm thrust past the cape, cape/hem flare, pink-plum shadow flame, wisp recovery. **Down row APPROVED (2026-12-07).** Up (arm + flame on her right = viewer's right, cape flares right) and right (lean back, then lean in with the arm thrust forward-up past the face, cape whips behind) added → full sheet `art_raw/candidates/queen_lazira_cast_v2_32x32.png` (160×96, rows down/up/right). **APPROVED (2026-12-07)** → promoted to `assets/r0_placeholder/queen_lazira_cast_32x32.png` + manifest `cast` entry (`cast_frame` 2, `durations_ms`). Lazira's rework-queue cast sheet is resolved.
  - Note: the first idle run overwrote the old unapproved Antigravity candidate `art_raw/candidates/queen_lazira_idle_32x32.png` (art_raw is git-ignored; recover from OneDrive version history if needed).
  - Output `art_raw/candidates/queen_lazira_front_v2_32x32.png` (17 colours, 0 off-palette, no-copy PASS); previews `art_raw/previews/queen_lazira_front_v2_32x32_*`. Idle animation follows after approval.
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

- **HUD + Ari (Whisp) companion — DONE** (42 checks in `verify_ari.gd`; player, Peapod and house suites still pass; screenshots checked):
  - **New autoloads** (registered in `project.godot` in this order, after `SceneTransition`):
    - `Settings` (`scripts/autoload/settings.gd`): `hud_style`, `hud_autofade` and `ari_chatter`, saved to `user://settings.cfg`. Emits `changed(key)`.
    - `Dialogue` (`scripts/autoload/dialogue.gd`): speech bubbles, described below.
    - `HUD` (`scripts/ui/hud.gd`).
    - `PauseMenu` (`scripts/ui/pause_menu.gd`).
  - **HUD:** two switchable styles, Dawn Horizon (default) and Ari's Lantern. Forge Anvil was removed at the user's request. The setting is now saved by id (`style_id`), and old files are migrated. The design write-up is in `docs/hud_concepts.md`.
    - It shows hearts, energy, Sols, and the sword and shield charms with J/K hints.
    - It fades when things are calm, and shakes and flashes on damage.
  - **Energy:** `GameState` now has energy (`energy`, `max_energy`, `spend_energy()`, and regen after a 1 s delay). Nothing spends it yet; it's ready for tools in Phase 2.
  - **Pause menu** (Esc / Start): Resume, HUD style (Left/Right to cycle), HUD fades when calm, Ari's chatter, and Quit. It pauses the tree.
  - **Dialogue system:**
    - `Dialogue.talk(speaker, lines)` pauses the world, shows a parchment bubble with a gold name tag that follows the speaker, and types the text out. E, A or J skips or advances.
    - `Dialogue.bark(speaker, text)` shows a short comment without pausing.
    - Bubbles are sized to their text: as wide as the line (talk bubbles 280–620 px, barks up to 460 px), wrapping only past that. The wrap width is set before measuring, which fixes very tall bubbles. The "next" arrow sits in the corner instead of taking its own row.
    - After a talk ends, `Player._just_pressed` ignores input for 250 ms, so the closing press doesn't swing the sword or restart the talk.
  - **`DialogueBook`** (`scripts/components/dialogue_book.gd`):
    - Lines are data in JSON (`data/dialogue/ari.json`).
    - Each talk entry has `priority`, `once`, `event_only` and `when` conditions:
      - `area`, `flags` and `not_flags`.
      - `health_max` / `health_min`.
      - `enemies_near`.
      - `near`: the closest prop's node name, with trailing digits stripped.
      - `has_sword` / `has_shield`, `sols_min` and `talks_min`.
    - Seen `once` entries are saved as `dlg_ari_<id>` flags.
  - **Ari** (`scenes/companions/ari.tscn` + `scripts/companions/ari.gd`, `AriCompanion`, group `companion`):
    - **Movement:** she floats over the shoulder away from Neo's facing, with a bob, a ground shadow and a soft `PointLight2D` glow (stronger in the dark house). She uses the fly anim when moving and dash when she's far behind.
    - **Talking:** when nothing else is in front of Neo, `interact` picks the nearest companion within 90 px.
    - **Line choice:** her lines depend on the area, the prop Neo stands at, health, nearby enemies and how often he has talked to her. Moods (scold, glow, happy) drive her animation.
    - **Barks** (8 s cooldown, can be turned off): hurt, low health, parry, enemy defeated, standing still for 20 s, gaining Sols, and entering an area.
  - **Story beat:** the intro (`scripts/events/ari_intro_event.gd`, a node in `dev_sandbox.tscn`).
    - Once both Peapods are defeated, Ari flies in from the forest edge, plays the `intro` talk and sets `ari_joined`.
    - From then on every `Level` spawns her next to Neo (`Level.spawn_ari`).
    - **F2** in the sandbox skips straight to it.
    - Lines are spoiler-safe: nothing about Ira, Lazira or the princess.
  - **Levels:** `Level` has a new `area_id` (house: `arthurs_house`; sandbox: `blacksmith_yard`). The Peapod has `is_defeated()`.

- **Living World Pack, steps 1–3 — DONE** (plan: `docs/living_world_plan.md`):
  - **Step 1, Run** (commit 3781bae; `verify_run` 22/22):
    - `run` action: Shift, or L3 on a gamepad.
    - Toggle is the default. The pause menu row "Run (Shift)" switches it to Hold (`Settings.run_mode`, saved as `controls/run_mode`).
    - Running is free: `run_speed` 210. The toggle turns off after 0.4 s standing still.
    - Dash hook: once `GameState.has_dash` is set, running starts with a dash (`dash_speed` 330 for 0.25 s, costs 15 Energy). A roll out of a run gets a 1.12× speed bonus.
    - Run dust comes from `Player.footstep_colors()`.
    - The `run` anim is a placeholder: the walk sheet at 16 fps.
    - New `Fx` helper (`scripts/components/fx.gd`): `burst`, `impact`, `flash` and `shake`, all built in code.
  - **Step 2, Bottom dialogue box + portraits** (commit 446f581; `verify_dbox` 24/24, `verify_ari` 42/42):
    - Speakers marked important in `data/dialogue/speakers.json` (Ari, Neo) talk in a 1560×260 bottom box. It has a 192 px portrait (64×64 shown at 3×) on the speaker's side, and Neo's portrait goes on the other side.
    - The six moods (neutral, happy, angry, surprised, sad, embarrassed) tint the backdrop and pop the portrait. Placeholder portraits are crops from the idle sheets with a mood badge (`Portraits` class).
    - Lines can carry `"speaker": "neo"`.
    - Barks and random NPCs still use bubbles over the head. The HUD hides while the box is open.
  - **Step 3, Material hit effects + recoil** (commit dbe5ddd; `verify_hits` 30/30, player and Peapod suites pass):
    - Per-material reactions live in `data/hit_materials.json`: wood, stone, metal, fabric, foliage, ceramic, grass, plaster and straw. Each has particles, an impact mark, wobble or squash, flash, camera shake and hit-stop.
    - Only stone and metal recoil Neo's sword (`State.RECOIL`, 0.14 s, pushes him back).
    - `HitSurface` (layer 8 Area2D) and `HitMaterials` are the pieces. `AtlasProp.hit_material` creates a surface automatically.
    - Materials are set on all house furniture, the walls (plaster north, wood on the other sides), the chest, the dummies, the sandbox boulders and the fences.
- **Test suites are in the repo:** `tests/verify_*.gd`. Run them with `tests/run_tests.sh [suite] [headless]`; set `GODOT` to your console exe if needed. `tests/README.md` lists what each suite covers and how to write a new one. Screenshots and logs go to `tests/shots/` (git-ignored). Run the suites after each step.
- **Living World Pack, steps 4–7 (Antigravity) — DONE** (plan: `docs/living_world_plan.md`):
  - **Step 4, Breakables + Drops** (`verify_breakables` 23/23):
    - Fixed `verify_breakables.gd` to load `breakable.gd`/`pickup.gd` dynamically inside `run()` (avoiding pre-autoload compile errors), switched `Breakable.break_apart()` to deferred instance `_spawn_drop`, and fixed `Pickup.spawn()` to set position *before* `add_child()` so pickups arc from their break location instead of `(0, 0)`. Upgraded pickup sprite scale to crisp 1:1 nearest pixels.
  - **Step 5, Tree sway, grass bending, per-ground footsteps** (`verify_nature` 17/17):
    - Added `resources/shaders/wind_sway.gdshader` (AtlasTexture-safe height-weighted sway + horizontal `bend` uniform) wired via `AtlasProp.sway` and `AtlasProp.bend_on_touch` (with leaf rustle particles on touch and shader cleanup when a `Breakable` is cut).
    - Added `"ground"` custom data layer (`wood`, `stone`, `grass`, `dirt`) to `resources/tilesets/arthurs_interior.tres` and `scenes/levels/dev_sandbox.tscn`. Updated `Player.ground_material()` / `footstep_colors()` so both subtle walking footsteps and stronger running puffs tint per ground tile.
    - Added an Oak Tree, 2 Pine Saplings, 4 bendable Wildflower clusters, and a short dirt path strip to `dev_sandbox.gd`.
  - **Step 6, Sitting and sleeping** (`verify_seat` 14/14):
    - Added `Seat` (`scripts/components/seat.gd`, layer 8 `interact`, `CHAIR` and `BED`), `Player.State.SIT` / `Player.State.SLEEP` (`sit_on()`, `stand_up()`, `sat_down`/`stood_up`/`slept` signals), and mounted seats on `StoolLeft`, `StoolRight`, and `Bed` in `arthurs_house.gd`.
    - Sitting shows `Hold E: Sleep` on the bed; holding `interact` for `0.6 s` fades out, heals full (`GameState.heal_full()`), emits `slept` (ready for save & day/night clock hooks), and fades back in. Any move input stands Neo back up.
    - Added Ari's perch-while-seated behavior, `house_sit_stool` / `house_sit_bed` one-shot talks, and `slept` wake-up barks in `data/dialogue/ari.json` (plus guarded empty `create_tween()` calls in `ari.gd`).
    - Fix (Claude Code): a hit while sitting now stands Neo up first, which frees the seat and turns his feet collision back on. Before, he could walk through walls afterwards. Hits are ignored while he's asleep. `verify_seat` is now 20/20.
  - **Step 7, Moving forge fire** (`verify_fire` 5/5):
    - Added reusable `FireEffect` (`scripts/components/fire_effect.gd`) + `resources/shaders/forge_fire.gdshader` (pixel-snapped dancing flames + rising ember `CPUParticles2D`, optional `custom_sheet` hook) synced to `ForgeLight` flicker, mounted inside the forge firebox opening in `arthurs_house.gd`.
  - **Wrap-up:** Updated `CLAUDE.md`, `tests/run_tests.sh`, and `tests/README.md`, and verified all 11 suites pass.
- **Art brief for Antigravity** (placeholders in use): `neo_run`, `neo_sit`, `neo_sleep`, 64×64 portraits in 6 moods for Ari and Neo, and optional forge fire frames.
- **Review follow-ups — DONE (Claude Code):**
  - **Oak tree:** the canopy in `arthurs_yard_props.png` was half yellow and half teal; it's recoloured into one green ramp, lit on the left and shaded on the right. The original is in `art_raw/backups/`.
  - **Seat prompt:** now the chest's pixel `[E]` icon. On a bed it adds a moon and a hold bar that fills as E is held (`Player.sleep_hold_progress()`), shown above Neo's head.
  - **Grass:** it sleeps (no `_process`) until Neo enters its touch sensor, and goes back to sleep once it's upright again. When Neo walks straight through the middle, the grass follows his sideways drift or keeps its last lean, with a softer bend.
  - **Run:** Antigravity's `neo_run_64x64.png` is wired in (`data/neo_animations.json`, 14 fps). See-through slits between the cape and the body on the right-facing row were filled with `repair_neo_walk.py` / `repair_neo_legs.py`; both now report 0. The original is in `art_raw/backups/`.
  - **Tests:** `verify_run` now measures speed from velocity and taps wait for a rendered frame, so it no longer flakes on a busy machine. `verify_nature` checks that grass sleeps and that walking straight down through a tuft bends it.
- **Phase 1, step 5 (Blacksmith Yard) — DONE (Claude Code)** (`verify_yard` 35/35; screenshots checked):
  - `scenes/levels/blacksmith_yard.tscn` + `scripts/levels/blacksmith_yard.gd` (`area_id` `blacksmith_yard`):
    - A 40×24-tile meadow (1280×768); the camera scrolls within it.
    - Arthur's cottage is at the top left. Its `CottageDoor` leads into the house (`from_yard`), and Neo arrives at `from_house`.
    - A dirt clearing in front of the door leads to a road running east to the forest gate, which is closed for now (blocked, with gate posts and a signpost).
    - A fenced garden (south-west, picket fence with a gap at the top) has about 50 tall grass tufts and berry bushes to cut.
    - Also: wild grass patches, pots and crates by the cottage, 2 training dummies, a 3×3 lotus pond (the water blocks Neo), a cliff plateau (blocked, and it's a stone hit surface), boulders, a stump, wildflowers, and swaying oaks and pines along the north and east forest edges.
    - 3 Peapods.
    - Tiles are painted from code only while the TileMapLayers are empty (a hand-painted version wins). Props, fences and collisions are built at runtime from the constants at the top of the script.
    - Run on its own (F6), Neo starts with the sword and shield.
  - `resources/tilesets/arthurs_yard.tres` is generated by `scripts/tools/build_yard_tileset.gd`. Every tile has `ground` custom data (grass/dirt/water) for footsteps, and the water tile (0,3) is a 4-frame animation. Rebuild it with `godot --headless --path . -s res://scripts/tools/build_yard_tileset.gd`.
  - `Signpost` (`scripts/components/signpost.gd`, extends `AtlasProp`): shows the `[!]` icon nearby and `interact` reads its `lines` in a bubble (speaker `signpost`).
  - `AriIntroEvent.arrive_marker` (optional NodePath): Ari now flies in from `AriArrival`, beyond the east gate, once all 3 Peapods are beaten.
  - The house `FrontDoor` now leads to the Blacksmith Yard (it used to go to `dev_sandbox.tscn`). `dev_sandbox.tscn` stays as a developer test yard (F6) that most test suites use; it keeps its own `AriIntroEvent` and F2 shortcut.
- **User bug list (yard and player) — code fixes DONE (Claude Code); art pending from Antigravity** (brief: `docs/art_requests_yard.md`):
  - **House too small — DONE:** `arthurs_cottage_large.png` (254×211) is drawn at 1:1 (`COTTAGE_SCALE` 1.0, door x 79, foot y 194 in the sprite). The wall and roof collision boxes are measured from the art (`COTTAGE_WALLS_IN_SPRITE`, `COTTAGE_ROOF_IN_SPRITE`). The drawn door lands on the same spot as before (x 232), so `CottageDoor` and the spawn markers didn't move. `verify_yard` is 38/38.
  - **Paths cut off:** the road is now 2 tiles wide (rows 7–8) from the clearing to the gate. Still to do once the path tiles land (a 3×3 block plus a 2×2 inner-corner block in tileset rows 4–7): set them up as a Godot terrain in `build_yard_tileset.gd` and paint the road and clearing with it.
  - **Pine too small:** waiting for the full-size pine art (about 64×128, plus a variant). Then swap the regions in `_build_trees`.
  - **Fences don't connect:** posts now sit at every corner and the rails are evenly spaced (`_post_column` is built up from the bottom corner post). The new fence pieces (end, corner, T and gate) will replace the code-placed posts.
  - **Cut grass hides Neo's feet:** broken `Breakable` leftovers are `flat_on_floor` (z -5).
  - **House hittable:** no building or wall has a hit surface any more (the cottage and the house walls). The sword passes them silently.
  - **Run toggle:** in toggle mode only Shift switches running on or off. Stops, attacks, the shield, rolls, dialogue and doors only pause it, and it carries into the next area (`static var _run_toggled`). `verify_run` is 27/27.
  - **Sword over the chimney:** `BackSocket` and `HandSocket` keep `z_index` 0 and are put in front of or behind `BodySprite` by child order (`Player._layer_socket`). The anchor `z_index` values in `neo_socket_anchors.json` still say front (+1) or behind (-1). Before, the +1 `z_index` drew the sword above every Y-sorted prop. `verify_player` checks it.
  - The run and sword fixes are in `scripts/player/player.gd`, next to Antigravity's uncommitted sit/sleep edits, so whoever commits that file second takes both.
- **Art brief deliverables — APPROVED SET LIVE (Antigravity, branch `art/living-world-and-cast-sprites`)** (briefs: Living World + `docs/art_requests_yard.md` + optional `neo_shield_walk`; exact rects & coords documented in `docs/phase1_assets_manifest.md`):
  - **Living World Sprites (approved, 5/5 QA + Godot verified):** `neo_run_64x64.png`, `neo_sit_64x64.png`, `neo_sleep_64x64.png`, `assets/sprites/portraits/ari_portrait_64x64.png` (6 moods; **design rule: mood portraits are for other characters only, not Neo**), and 7 frame-animated nature sway strips in `assets/tilesets/animated/` (5 wired in `dev_sandbox.gd`, plus mature pine/spruce; `verify_nature` 19/19).
  - **Neo Shield-Walk (`assets/sprites/characters/neo_shield_walk_64x64.png`, `8×3` @ `64×64`):** Guard torso/head locked to `neo_block_64x64.png` col 0 + 8-frame stepping legs (no shield drawn into body sheet). 5/5 QA (`specks=0, pinholes=0, dark_border=98.6%`), `repair_neo_walk.py` = `0` fills, `repair_neo_legs.py` applied on row 2. Ready for Claude Code to add to `data/neo_animations.json` and enable `shield_move_speed ~55`.
  - **Yard Brief #1 — Large Cottage (`assets/tilesets/arthurs_cottage_large.png`, `254 × 211` native 1:1 pixel art):** Matches `arthurs_cottage.png` with tall arched door & stone foundation walls. **Report for Claude Code:** `door_cx = 79`, `foot_y = 194` — ready to set `COTTAGE_SCALE = 1.0` and update `COTTAGE_FOOT` / `CottageDoor` in `blacksmith_yard.gd`.
  - **Yard Brief #2 — Dirt Path Terrain Set (`assets/tilesets/arthurs_yard_tileset_32x32.png` Rows 4–6):** Seamless `3×3` outer dirt terrain block (`Cols 0–2, Rows 4–6`) + `2×2` inner corners (`(3,4)` inner SE, `(4,4)` inner SW, `(3,5)` inner NE, `(4,5)` inner NW) with feathered transparent grass fringe matching the dirt island. Original backed up to `art_raw/backups/arthurs_yard_tileset_32x32_pre_terrain.png`. Ready for Claude Code to wire as Godot Terrain in `build_yard_tileset.gd`.
  - **Yard Brief #3 — Full-Size Mature Pine & Spruce Trees (`assets/tilesets/arthurs_yard_trees.png`, `140 × 136`):** `pine_mature = (4, 4, 61, 128)` and `spruce_mature = (69, 4, 67, 128)` (`2.5×` Neo's height, clean trunk bases + grass tufts, foot at bottom-center), plus 4-frame sway strips `assets/tilesets/animated/{pine,spruce}_mature_sway_4f.png`.
  - **Yard Brief #4 — 32×32 Grid-Aligned Joining Fence Kit (`assets/tilesets/arthurs_yard_fences_32x32.png`, `352 × 64`, `11×2` of `32×32`):** Row 0 = Rail Fence, Row 1 = Picket Fence; cols `0..10` = `horiz, vert, end_post, corner_nw, corner_ne, corner_sw, corner_se, t_south, t_north, gate_closed, gate_open`. Every piece joins pixel-to-pixel on the `32 px` grid (`x = 16` axis).
  - **Cast Packs — Approved Idle + Walk (`64×64`, 5/5 QA + `verify_cast_sprites`):**
    - Arthur (`idle`, `walk`), General Andres (`idle`, `walk`), Princess Ira (`idle`, `walk`), and Queen Lazira (`idle`, `walk`) in `assets/sprites/characters/` + `data/<id>_animations.json`.
    - Added universal `tests/verify_cast_sprites.gd` verifying every `data/*_animations.json` loads cleanly via `SpriteSheetLoader.build_directional()`.
  - **Deferred to `art_raw/rework_queue/` (archived per user review — NOT in active production yet):** Neo fun idle quirks (`stretch`, `breeze`, `fidget`), `neo_portrait_64x64.png` (removed permanently — mood portraits are for other characters only), `forge_fire_6f.png` (will crop exact firebox square out of forge sprite and animate fire inside it), cast action sheets (`arthur_forge_hammer`, `general_andres_sword_slash`, `princess_ira_cast_prism`, `queen_lazira_shadow_cast`), and all 3 `ira_hybrid` sheets (needs real airborne floating pose & animated wingbeats instead of standing wiggle). See `art_raw/rework_queue/REWORK_NOTES.md`.
- **Dawnhearth Houses Brief — Order #1: Arthur's Cottage (Antigravity, branch `art/dawnhearth-houses`) — DONE (5/5 QA):**
  - Delivered crisp native 1:1 pixel-art `assets/tilesets/buildings/dawnhearth_arthurs_cottage.png` (`304 × 231` RGBA, `34` curated Dawnhearth colors, `1 px #181822` outlines with `100.0%` dark border, `0` semi-alpha, `0` magenta fringe, `0` specks/pinholes, balanced 1:1 native parity) replacing the soft `arthurs_cottage_large.png`.
  - Exact measurements documented in `docs/phase1_assets_manifest.md`: **door centre `x = 86`**, **door width `46`** (inner arch `46 × 71`), **foot line `y = 215`** (cobblestone doorstep `13 px` deep to `y = 228`), **wall rect `(15, 130, 281, 86)`** (left porch wing `(15, 130, 146, 86)`, right recessed wing `(161, 130, 135, 78)`), **roof rect `(2, 2, 300, 128)`**.
  - Previews saved in `art_raw/previews/dawnhearth_arthurs_cottage_2x_guides.png` and `art_raw/previews/dawnhearth_arthurs_cottage_yard_mockup_2x.png`; builder script in `art_raw/scripts/build_dawnhearth_houses.py`.
  - Delivered alone first per `docs/art_requests_houses.md` Order #1 so Claude Code can wire it into `blacksmith_yard.gd` and verify in-game before generating Order #2 (Villager Cottages A & B, Townhouse, General Store, Inn, Barn).
- **Art direction reboot to 16 px tiles, a 32×32 Neo and a 320×180 view (Moonshire × Minish Cap blend)** — plan in `docs/reboot_plan.md`. Decided: a chibi Neo in Minish Cap style (about 16–18 × 22–24, head about half his height), a 320×180 view, pixel UI and 48×48 portraits. Still open until the blend preview: the view 320×180 vs 240×135 (`reboot_plan.md` section 9).
  - **Docs updated for Antigravity (Claude Code, 2026-11-26):**
    - `CLAUDE.md` has a reboot notice at the top.
    - `docs/reboot_plan.md` adds section 9 (the style blend) and section 10 (Antigravity's rules and R1 tasks).
    - The master plan is rewritten for 16 px: header, Visuals, section 5 (viewport, cells, sockets, terrain corner sets), Phase 1R (R0–R3), and section 7.B (the 16 px chibi pipeline and new prompt templates).
    - The 64 px briefs and manifests (`art_requests_houses.md`, `art_requests_yard.md`, `phase1/phase2_assets_manifest.md`, `hud_concepts.md`) are marked legacy or paused.
  - **R0 vibe test — BUILT (Claude Code, branch `reboot/16px`; the 64 px demo is tag `legacy-64px-demo`):**
    - F5 opens `scenes/levels/vibe_test.tscn`: a 16 px meadow at 320×180 with placeholder art from `assets/r0_placeholder/`.
    - The 32×32 placeholder Neo (`player_r0.tscn`) can walk, run, roll and swing; he cuts bushes and tall grass, and rocks bounce the sword.
    - `verify_vibe` passes 19/19, and the 64 px `verify_player` / `verify_run` still pass.
    - Details are in `docs/reboot_plan.md` under "R0 as built".
    - The other legacy suites weren't run on this branch. They may break now that the view is 320×180.
    - Waiting on the user to play it and the blend preview, then choose the view size.
  - **R1 Neo 16 px drafts (Antigravity) — REJECTED by the user (2026-11-26):**
    - What was made: a draft 44-colour palette (`assets/palette/`), 16×20 and 16×22 model sheets (`assets/style_guide/`), and 16×22 idle and walk sheets (v1–v4) dropped into `assets/r0_placeholder/`.
    - Why rejected: they read as a detailed drawing shrunk down, not as a *Minish Cap* sprite. The user is reverting this art.
    - The draft palette is set aside; the new palette is built from Neo's approved colours.
    - The Ari, Peapod, Arthur and door concepts in `art_raw/r1_concepts/` stay paused.
  - **Neo redo in Minish Cap style (docs by Claude Code, 2026-11-26):**
    - `docs/reboot_plan.md` section 11 has Neo's sprite spec: his design comes only from `art_raw/sources/neo_concept.jpg`; Minish Cap proportions, eyes, near-black outline and 3-tone colours; and the step order (model sheet → idle and walk → the rest, each approved first).
    - Master plan section 7.B has the matching size and outline rules and the new Gemini prompts (Neo, reroll lines, Peapod, tiles).
    - `CLAUDE.md` and the notice at the top of this file say "Neo first".
    - `player_r0.tscn`: the hurtbox is 10×18 at (0, -10) to fit the taller Neo.
  - **Neo Option A (`18×24` in `32×32`, *Minish Cap* GBA Style) — Model, Idle & Walk Built & Live in Vibe Test (Antigravity, 2026-11-26):**
    - User selected **Option A** (*Classic Minish Cap Hero*, `18×24` in `32×32` cells, `16` colours, `2×3` sparkling light-blue eyes, `1 px` near-black `#1b1926` outer outline + darker-shade internal lines, outward-flaring tattered navy cape) from the 6-option front-view sheet (`art_raw/previews/neo_front_6_options_8x.png`).
    - Saved approved 3-view model sheet to `assets/style_guide/neo_model_32x32.png` (`96×32`, Front / Back / Right Side, feet on `y = 29`).
    - Animated strictly by moving pixels from Option A Frame 0 and dropped live into `vibe_test.tscn` (**F5**):
      - `assets/r0_placeholder/neo_idle_32x32.png` (`128×96`, `4×3` @ `4 FPS`): 2-up / 2-down 1 px breathing bob + subtle cape breeze.
      - `assets/r0_placeholder/neo_walk_32x32.png` (`128×96`, `4×3` @ `8 FPS` walk / `12 FPS` run): bouncy 4-frame stride (`step_a → pass (+1px UP) → step_b → pass`), alternating boots, swinging stubby dark-gloved arms, billowing tattered cape, head locked.
      - `assets/r0_placeholder/neo_run_32x32.png` (`192×96`, `6×3` @ `14 FPS`, Option B Wind-Swept Dash: deep forward tuck, wind-swept hair flutter, swept-back hero arms, billowing cape).
      - `assets/r0_placeholder/neo_swing_32x32.png` (`160×96`, `5×3` @ `15 FPS`): unarmed lunge & slash body poses aligned to `data/neo_r0_socket_anchors.json` `swing_hand_socket` (original R0 placeholder backed up in `art_raw/backups/`).
      - `assets/r0_placeholder/neo_roll_32x32.png` (`192×96`, `6×3` @ `16 FPS`): grounded *Minish Cap* forward somersault (`crouch dive → 4f tucked spin showing ice hair, navy cape, silver armor & brown boots → landing recovery`).
      - `assets/r0_placeholder/neo_block_32x32.png` (`128×96`, `4×3`, Option B Low Bulwark Crouch, unarmed body for shield socket): Col `0–1` = Guard Hold loop @ `3 FPS`, Col `2–3` = Explosive Parry Thrust & settle @ `10 FPS`.
      - `assets/r0_placeholder/neo_shield_walk_32x32.png` (`128×96`, `4×3` @ `6 FPS`, Option B Slow Shield-Walk, unarmed body): rock-solid locked guard torso + cautious 4-frame boot march.
      - `assets/r0_placeholder/neo_sit_transition_32x32.png` (`96×96`, `3×3` @ `14 FPS` one-shot, reversible): seamless pre-hop knee bend → mid-hop tuck (pairs with `4–5 px` parabolic hop tween in Godot) → cushion landing squash into `neo_sit_32x32.png` f0; play `2→0` (`~16 FPS`) to hop back off.
      - `assets/r0_placeholder/neo_sit_32x32.png` (`128×96`, `4×3` @ `3 FPS`, Option B Cozy Bench Perch): base sit, subtle foot wiggle/cape sway, `1 px` exhale bob, peaceful eye blink.
      - `assets/r0_placeholder/neo_sleep_transition_32x32.png` (`96×32`, `3×1` @ `10 FPS` one-shot, reversible): seamless turn sideways on mattress → swing boots up & close eyes drowsily → nestle head onto pillow into `neo_sleep_32x32.png` f0; play `2→0` on wake-up.
      - `assets/r0_placeholder/neo_sleep_32x32.png` (`128×32`, `4×1` @ `2 FPS`, Option B Cozy Curled Side-Sleeper): vertical bed orientation, calm resting breath, slow inhale, peaceful dream sigh & foot tuck, soft exhale.
      - `assets/r0_placeholder/sword_starlight_r0.png` (`9×17`, blade-up, `hilt_pivot = (4.5, 12.5)`): luminous ice-blue crystal Starlight Sword Tier 1 with sculpted silver winged crossguard, brown leather grip & silver pommel (drops straight into `sword_starlight_r0.tres`, live in F5).
      - `assets/r0_placeholder/shield_winged_star_r0.png` (`48×16` = `3 × 16×16` cells: Front / 3/4 Parry / Right Side, `shield_pivot = (8, 8)`): weathered brown kite shield with silver steel rim & glowing Winged Star emblem, matching `neo_concept.jpg`.
    - **16 px Option A Neo Animation Suite is 100% COMPLETE** (all 9 character sheets + both base weapons QA-verified: exact 16-colour Option A palette, `0` semi-alpha, `0` pinholes/slits, feet grounded on `y = 29`, solid black silhouettes verified).
  - **16 px Ari (Whisp) Option B Sprite Pack — Complete & Verified (Antigravity, 2026-11-27):**
    - User selected **Option B** (*Petite Shoulder Fairy*, `20×15` in `24×24` cells, exact 45-colour Option A palette, `0` off-palette, `0` semi-alpha).
    - Delivered 3-view model sheet `assets/style_guide/ari_model_24x24.png` (`72×24`) and all 5 animated 3-direction sheets (`Down / Up / Right`) + `assets/r0_placeholder/ari_whisp_24x24_manifest.json`:
      - `ari_whisp_idle_24x24.png` (`144×72`, `6×3` @ `8 FPS` loop: hover bob, 3-position wing flutter, blink), `ari_whisp_fly_24x24.png` (`144×72`, `6×3` @ `12 FPS` loop), `ari_whisp_dash_24x24.png` (`96×72`, `4×3` @ `14 FPS` loop: comet zip + aqua/gold streaks), `ari_whisp_glow_24x24.png` (`144×72`, `6×3` @ `10 FPS` once: expanding Dawn-Gold lantern ring + sparkles), `ari_whisp_scold_24x24.png` (`96×72`, `4×3` @ `8 FPS` loop: tsundere glare + huff flaps + anger spark pop).
  - **16 px Peapod Enemy ("Walking Leaf Cannon") Complete Pack — Classic + 3 Variations Built & Verified (Antigravity, 2026-11-27):**
    - User approved keeping all 4 multi-palette Peapod styles as **Classic** (Option A) plus 3 regional/enemy variations (**Acorn-Cap** = Option B, **Blossom-Lip** = Option C, **Sun-Banded** = Option D), all `32×32` cells grounded on `y = 29`, exact 45-colour Option A palette (`0` off-palette, `0` semi-alpha), 4 wide-arched spider legs directly under a wide `16×13` round pod head (no separate torso), prominent large open front cannon mouth, and solid north-pointing flared snout peeking above the pod crown in back view (no hole shown from behind).
    - Delivered full 4-variant pack + `assets/r0_placeholder/peapod_32x32_manifest.json` (with exact muzzle offsets `down=[0,-12], up=[0,-22], right=[11,-14]` from ground):
      - Models: `assets/style_guide/peapod_model_32x32.png` (`96×32`), `assets/r0_placeholder/peapod_variants_3view_32x32.png` (`96×128`).
      - Animations (for `peapod_*` Classic + `peapod_{acorn,blossom,sunband}_*` in `assets/r0_placeholder/`, rows `Down / Up / Right`): `idle` (`192×96`, `6×3` @ `6 FPS` loop: breathing squash/stretch, leaf-tail sway, eye blink), `walk` (`192×96`, `6×3` @ `10 FPS` loop: 4-leg diagonal spider scuttle), `spit` (`160×96`, `5×3` @ `10 FPS` once, `fire_frame=2`: charge glint, puffed cheeks, explosive muzzle blast, recoil, recovery), `stunned` (`192×96`, `6×3` @ `9 FPS` loop: slumped wobble, trembling splayed legs, dizzy eyes, 2 orbiting Dawn-Gold stars).
      - Projectiles (`16×16` cells, `4f` @ `12 FPS` loop): `peapod_pea_projectile_16x16.png` (`64×16` Classic) and `peapod_pea_variants_16x16.png` (`64×64` = `4×4` Classic / Acorn / Blossom / Sunband spinning orbs).
  - **16 px Arthur (Dawnhearth Blacksmith) Option B Sprite Pack — Complete & Verified (Antigravity, 2026-11-27):**
    - User selected **Option B** (*Tall Broad Father-Figure*, `19×28` in `32×32` cells, `+4 px` taller than Option A Neo, grounded on `y = 29`, exact 45-colour Option A palette, `0` off-palette, `0` semi-alpha), built using Option A Neo's exact *Minish Cap* GBA sprite grammar.
    - Delivered `assets/style_guide/arthur_model_32x32.png` (`96×32`: Front, Back w/ leather X-harness & brass stud, Right), `assets/r0_placeholder/arthur_32x32_manifest.json`, standalone forging hammer `assets/r0_placeholder/hammer_arthur_r0.png` (`11×17`, `grip_pivot = [5.5, 13.5]`), and all 3 animated sheets (`Down / Up / Right`):
      - `arthur_idle_32x32.png` (`128×96`, `4×3` @ `4 FPS` loop, Opt 1 warm steady breath), `arthur_walk_32x32.png` (`128×96`, `4×3` @ `7 FPS` loop, Opt 1 sturdy fatherly stride), `arthur_forge_hammer_32x32.png` (`192×96`, `6×3` @ `10 FPS`, `strike_frame = 3`, Opt 2 two-handed heavy forge smash with actively animated moving arms/hands, proper back-view head occlusion, and luminous golden forge sparks).
  - **16 px Princess Ira (Human Form) Option 4 Sprite Pack — Complete & Verified (Antigravity, 2026-11-27):**
    - User selected **Option 4** (*Regal Capelet & Flowing Dark-Plum Cape*) with top ponytail crown trimmed `-2 px` to match Option A Neo's exact `24 px` height (`20×24` in `32×32` cells, `y = 6..29`).
    - Extended `assets/palette/neos_quest_16px.hex` (+ `_swatch.png`) cleanly from `45` → `50` colours with a harmonized 5-colour Royal Lavender & Plum ramp (`#eadcff`, `#bfa3eb`, `#876eb5`, `#5b4478`, `#3b284d`), calibrated to Neo's ice-blue/navy brightness curve (reusable for Queen Lazira & royal props). `0` off-palette, `0` semi-alpha across all sheets.
    - Delivered `assets/style_guide/ira_model_32x32.png` (`96×32`: Front w/ 1 px curved gold diadem, sparkling amethyst eyes, peach-gold ombré hair tips, Dawn-Star clasp, flowing plum cape & pearlescent shell charm; Back w/ cascading ombré ponytail & gold-embroidered skirt; Right side profile), `assets/r0_placeholder/ira_32x32_manifest.json`, and 4 animated 3-direction sheets (`Down / Up / Right`, `flip_h` for `Left`):
      - `ira_idle_32x32.png` (`128×96`, `4×3` @ `5 FPS` loop), `ira_walk_32x32.png` (`128×96`, `4×3` @ `8 FPS` loop), `ira_cast_32x32.png` (`160×96`, `5×3` @ `10 FPS` once, `cast_frame = 2` blooming 4-point Dawn-Starlight flare), `ira_talk_32x32.png` (`128×96`, `4×3` @ `6 FPS` loop).
  - **16 px General Andres (Option B) Model, Idle & Walk Pack — Complete & Verified (Antigravity, 2026-11-27):**
    - User selected **Option B** (*Broad Commander w/ Sweeping Cape*, `20×28` in `32×32` cells, `y = 2..29` matching Arthur's adult height, 100% locked to the 50-colour Master Palette, `0` off-palette, `0` semi-alpha).
    - Delivered `assets/style_guide/andres_model_32x32.png` (`96×32`: Front w/ swept spiky ice-blue hair, veteran stubble & cheek scar, Prism-Star shoulder brooch, tiered silver/gold pauldrons, cuirass + cross-strap, silver greaves & sweeping gold-bordered navy cape; Back w/ full floor-length gold-filigree cape & cowl; Right side profile), `assets/r0_placeholder/andres_32x32_manifest.json`, and 2 animated 3-direction sheets (`Down / Up / Right`, `flip_h` for `Left`):
      - `andres_idle_32x32.png` (`128×96`, `4×3` @ `5 FPS` loop: steady breath bob, cape breeze, symmetrical blink, brooch glint) and `andres_walk_32x32.png` (`128×96`, `4×3` @ `7 FPS` loop: stately armored knight stride & billowing cape).
  - **16 px Overworld Environment Pack & Synced 45-Colour Master Palette — Built & Live in Vibe Test (Antigravity, 2026-11-26):**
    - Synced `assets/palette/neos_quest_16px.hex` and `assets/palette/neos_quest_16px_swatch.png` to the finalized **45-colour Option A Master Palette** (preserving Neo's exact 16 bright GBA colours + harmonized meadow grass, pine, dirt/wood, layered cliff, lake water, dawn gold/flame, and blossom/terracotta ramps).
    - Dropped updated *Minish Cap × Moonshire* art directly into `vibe_test.tscn` (**F5**, original placeholders backed up to `art_raw/backups/`):
      - `assets/r0_placeholder/overworld_16.png` (`128×176`, `8×11` @ `16 px`: 8 meadow grass & wildflower variants, 16-variant Wang dirt tracks, 16-variant Wang lake shore + 4f animated open lake water, 3×3 rounded cliff top + 2×3 layered rock face).
      - `assets/r0_placeholder/props_16.png` (`144×40`, matching exact `props.json` regions: oak, blossom, pine, bush + cut, tall grass + cut, big & small rocks).
    - Delivered full modular & animated environment pack in `assets/tilesets/overworld_16px/` + `manifest.json` and `assets/ui/indicator_arrow_down_16px_4f.png`:
      - `overworld_meadow_16.png` (smooth stony cliff face, curved-blade meadow grass, feathered 16-dir dirt & lake + 4f water), `anim_meadow_grass_4f.png` (4f @ 3 FPS), `anim_tall_grass_4f.png` (4f @ 4 FPS seamless tile-mixing meadow grass blades), `anim_oak_tree_4f.png` & `anim_blossom_tree_4f.png` (4f @ 3 FPS gnarled branched trunks + textured leaf crowns), `anim_pine_tree_4f.png` (4f @ 3 FPS jagged needle boughs), `fences_gates_16x16.png` (`11×2` rail & picket joining kit incl. closed/open gates), `anim_fence_gate_open_4f.png` (4f @ 10 FPS), `rocks_set_16px.png` (craggy angular big, mossy, small, mossy small), `signpost_16x20.png` (static, no sway), `bench_16px.png` (`96×32` = `3×1` @ `32×32`: Front / Back / Right Side Dawnhearth wooden & wrought-iron park bench aligned to `neo_sit_32x32.png`), `anim_indicator_arrow_down_4f.png` / `assets/ui/indicator_arrow_down_16px_4f.png` (4f @ 6 FPS bobbing Dawn-Gold pointer arrow), `anim_lamppost_4f.png` (4f @ 6 FPS flicker), `anim_box_break_4f.png` (4f @ 12 FPS break), `anim_vase_break_4f.png` (4f @ 12 FPS shatter), `anim_chest_open_4f.png` (4f @ 8 FPS open + golden glow).
    - QA passed across all 16 PNGs (`0` off-palette, `0` stray semi-alpha, crisp solid-black silhouettes verified). Previews in `art_raw/previews/env_pack_16px_{live_3x.gif,catalogue_3x.png}` and `env_pack_silhouettes_4x.png`.
  - **Dawnhearth 16 px Houses & Shared Bidirectional Door — Built & Verified (Antigravity, 2026-11-27):**
    - Delivered all 3 reference-faithful 16 px house sprites in `assets/tilesets/buildings_16px/` (diagonally roof-embedded stone chimneys, deep 3/4 terracotta barrel-tile roofs, organic cobblestone foundations, scaled to `18×24` Option A Neo, all sharing the exact `20×28` open arched doorway):
      - `arthurs_house_16px.png` (`144×116`, `foot_y = 102`, `door_sprite_offset = [30, 72]`, Option C wide twin-wing forge house with anvil sign, bell-cast eaves & exterior-to-roof stone chimney).
      - `cottage_steep_gable_16px.png` (`112×124`, `foot_y = 102`, `door_sprite_offset = [42, 71]`, Option A steep barrel-tile gable cottage with attic loft window & stone patio).
      - `cottage_tall_peak_16px.png` (`112×132`, `foot_y = 110`, `door_sprite_offset = [42, 80]`, Option B tall timbered peak cottage with loft shutters, arched window & stepping stones).
      - Shared bidirectional door `arthurs_house_door_16px.png` (`140×72` = `5×2` @ `28×36`, Row 0 = open/close inward `0→4`/`4→0`, Row 1 = open/close outward `0→4`/`4→0` @ 12 FPS), plus updated `assets/tilesets/buildings_16px/manifest.json`.
    - QA passed across all 4 PNGs (`0` off-palette on 45-colour palette, `0` stray semi-alpha, 100% solid silhouettes verified). Previews embedded in overworld preview artifact & saved in `art_raw/previews/arthurs_house_3_options_*.{png,gif}`.
  - **Dawnhearth 16 px Interior Tileset, Static Props & Animated Fixtures Pack (Arthur's House & Cottages) — Built & Verified (Antigravity, 2026-11-27):**
    - Delivered full modular pack in `assets/tilesets/interior_16px/` + `manifest.json` (100% locked to 45-colour Option A palette, `0` off-palette, `0` semi-alpha, visually verified inside a live animated Arthur's House mockup with Option A Neo & Ari):
      - `interior_tileset_16px.png` (`192×64` = `12×4` @ `16 px`): smooth golden honey-oak plank floorboards (`3×3`, matching the classic clean plank style), north wall bays (plain, Tudor knee-braced + dried herbs, glowing cottage window), warm cobblestone hearth pad (`3×3`), modular `chimney_shaft_3x1` + `chimney_roof_connector_3x1` tiles (continuous cutaway roof connection), and cutaway room borders + south doorway jambs.
      - `interior_props_static_16px.png` (`256×96`): 14 static props (`bed` aligned to `neo_sleep_32x32.png`, `work_table` w/ Starlight Sword blueprint, `bookshelf`, `weapon_rack`, `anvil_stump`, `chair` front + `chair_side` side view `[116,44,14,22]`, `nightstand`, `barrel`, `crate`, `stool` aligned to `neo_sit_32x32.png`, `rug`, `doormat`, `wall_shelf`).
      - Animated fixtures & breakables (`4f` strips): `anim_forge_chimney_full_4f.png` (`48×64` @ `8 FPS`, roaring fire + pumping bellows + full floor-to-roof cutaway chimney connector), `anim_chimney_fireplace_4f.png` (`32×64` @ `7 FPS`, cottage hearth + full roof-connected chimney), `anim_table_lantern_4f.png` (`16×16` @ `6 FPS`), `anim_wall_candle_sconce_4f.png` (`12×16` @ `6 FPS`), `anim_quench_tub_4f.png` (`20×20` @ `5 FPS`, shimmering water + steam), `anim_cauldron_stew_4f.png` (`20×20` @ `6 FPS`, bubbling stew + steam), `anim_wall_clock_4f.png` (`12×20` @ `4 FPS`, swinging pendulum), `anim_barrel_break_4f.png` (`24×24` @ `12 FPS` one-shot barrel smash), plus **replaced** `assets/tilesets/overworld_16px/anim_box_break_4f.png` (`24×24` @ `12 FPS` one-shot) with the new oak crate smash animation and reused the shared `assets/tilesets/overworld_16px/anim_chest_open_4f.png` (duplicate interior chest removed).
    - Delivered L-shaped interior implementation blueprint for Claude Code at `docs/arthurs_house_16px_blueprint.md` (matching `arthurs_house_16px.png`'s twin-wing footprint on a `14×9` tile grid = `256×176` px with borders, including exact tilemap coords, collision rects, prop/fixture placement, seats, spawns, lighting, and Arthur + Anvil hammer-strike alignment).
  - **Dawnhearth Village 16 px Paths, Bridges, Props & Town Buildings Pack — Built & Verified (Antigravity, 2026-11-27):**
    - Delivered full village kit in `assets/tilesets/village_16px/` + `manifest.json` and 2 new town buildings in `assets/tilesets/buildings_16px/` (100% locked to 45-colour Option A palette, `0` off-palette, `0` semi-alpha, visually verified inside a live Dawnhearth Village Square demo with Neo, Arthur & Ari):
      - `village_paths_bridges_16px.png` (`192×112` = `12×7` @ `16 px`): cobblestone plaza 9-slice + 4 inner corners, Dawn-Star mosaic centerpiece (`32×32`), organic stepping stones, cobble-to-dirt blends, horizontal (`5×2`) & vertical (`3×4`) wooden bridges, low stone wall/pillars/steps, and `3×3` tilled garden soil.
      - `village_props_static_16px.png` (`256×144`): 14 static props (`market_stall_red`, `market_stall_blue`, `stone_arch_gate`, `wood_cart`, `notice_board`, `milepost_sign`, `hay_bale_big`, `hay_bale_small`, `firewood_stack`, `flower_pot_small`, `flowerbed_planter`, `veggie_patch_cabbage`, `veggie_patch_carrot`, `water_trough`).
      - 5 animated fixtures (`4f` strips): `anim_village_well_4f.png` (`32×40` @ `5 FPS`), `anim_clothesline_4f.png` (`48×28` @ `5 FPS`), `anim_banner_post_4f.png` (`16×36` @ `6 FPS`), `anim_chimney_smoke_4f.png` (`16×24` @ `4 FPS`), and `anim_lantern_post_hanging_4f.png` (`20×36` @ `6 FPS`).
      - Rebuilt town buildings in `assets/tilesets/buildings_16px/` (+ updated `manifest.json`, structured directly from `arthurs_house_16px.png`'s bell-cast barrel-tile roof, Tudor framing, diagonally roof-embedded stone chimneys + exterior chimney flues, and exact `20×28` arched doorway for `arthurs_house_door_16px.png`): `village_general_store_16px.png` (`144×124`, `foot_y = 110`, `door_offset = [30, 80]`) and `village_inn_16px.png` (`160×138`, `foot_y = 122`, `door_offset = [66, 92]`).
      - Added Stone Archway Walls, Seamless Cliff Swaying Bridges & Multi-Style Bridges/Pillars in `assets/tilesets/village_16px/` (+ updated `manifest.json`): `village_stone_walls_16px.png` (`144×64`, 32 px dressed slate-stone perimeter walls + flush L/R arch-pier joins + side walls/corners), `anim_cliff_rope_bridge_h_4f.png` (`384×40` = `4 × 96×40` @ `10 FPS`, `idle_frame = 0`) & `anim_cliff_rope_bridge_v_4f.png` (`192×64` = `4 × 48×64` @ `10 FPS`, `idle_frame = 0`, 16 px cliff-top anchor decks + subtle 1 px walk-sway flex), and `village_bridges_kit_16px.png` (`256×144`: Arched Dawnhearth Cobblestone Bridges H/V, Rustic Lashed-Log Creek Bridges H/V, and stackable Wood & Stone Pillars `cap` / `shaft` / `water_base` / `cliff_base` + ready-made 3-tile piers).
  - **16 px Arthur's House interior + Antigravity's sprites wired in game — BUILT (Claude Code, 2026-11-27):**
    - **Play it:** F5 opens the meadow (`vibe_test.tscn`, still the main scene). Arthur's house now stands north of the clearing; walk into its door (it swings open as Neo comes near) to enter `scenes/levels/arthurs_house_16.tscn`, and walk out the bottom doorway to return (`from_yard` / `from_house` spawns).
    - **Interior** (`scripts/levels/arthurs_house_16.gd`, from `docs/arthurs_house_16px_blueprint.md`): the L-shaped room (now Antigravity's 20×12 layout, see below) on `resources/tilesets/interior_16.tres` (built by `scripts/tools/build_interior16_tileset.gd`; `ground` = wood / stone for footsteps). Furniture, flat rug and mat, wall shelf, animated forge, cauldron, quench tub, clock and sconce, table lantern, smashable crate and barrel (4-frame `Breakable.break_sequence`), wall collisions, stool / chair / bed seats, forge, lantern and window lights. The atlas has no inner-corner tile, so the L's corner is the S tile plus a 5 px strip of the E beam (`InnerCornerBeam`).
    - **Arthur** (`scenes/npcs/arthur_r0.tscn`, `scripts/npcs/arthur.gd`, `data/arthur_r0_animations.json`): hammers at the anvil on loop; each strike (frame 3) throws gold sparks and flares the forge light. E makes him turn to Neo with a drawn "…" bubble for 2.4 s, then he goes back to work.
    - **Chest** (`scenes/objects/equipment_chest_16.tscn`): the 4-frame `anim_chest_open_4f.png` opening and the 16 px sword and shield reward icons; `EquipmentChest` gained an `Art` export group (sheet, frames, fps, reward spacing).
    - **Neo:** run, block / parry, shield walk (Neo can walk slowly with the shield up, `shield_move_speed` 30), sit and sleep sheets in `data/neo_r0_animations.json`; the 3-view 16 px shield on `ShieldSprite` (`hframes` 3) with `block_shield_socket` anchors; `sleep_sprite_offset` (new `Player` export, 16 px Neo uses `(0, 4)`).
    - **Ari:** the 24×24 Option B whisp (`scenes/companions/ari_r0.tscn`, `data/ari_r0_animations.json`, half-size follow offsets). Starting the meadow directly sets `ari_joined`, so she follows Neo in and out. Her speech is off (`speech_enabled = false`), because the dialogue UI is still 1080p-sized until R2.
    - **Level:** new `ari_scene` and `pixel_view` exports (`pixel_view` hides the 64 px HUD and pause menu and restores them on exit). New `BuildingDoor` (`scripts/components/building_door.gd`) plays the 5-frame door strip when Neo comes near and reverses it when he leaves.
    - Not done yet: the two cottages, the fence, tree, lamppost, signpost and arrow strips from the overworld pack; the 16 px dialogue box, HUD and portraits (R2).
  - **Playtest fixes + bigger house (Claude Code, 2026-11-27; `verify_vibe` 24/24, `verify_house16` 76/76):**
    - **Tall grass no longer blocks Neo:** the meadow's tufts had 8×4 collision boxes, so Neo got stuck in the patch. They're walk-through now (`base_size` zero) and bend and rustle as he passes (`bend_on_touch`), like the 64 px yard's grass; the sword still cuts them.
    - **Smoother roll:** the roll used to slow to 35 % of its speed (below walking) before handing over. Now it holds full speed for the first 45 % (`roll_hold`), then eases toward walk or run speed when a direction is held (or toward a stop when not). From 80 % of the roll on (`roll_cancel_point`), a held direction ends it straight into MOVE at full speed, and attack, shield or another roll can cut in. New `Player` exports: `roll_hold`, `roll_cancel_point`; `verify_vibe` checks the speed never dips below walk or run speed.
    - **House layout:** Antigravity's bigger 20×12 blueprint (west wing 10×12, forge wing 10×8, door at cols 4–5, 5×5 hearth) is in `arthurs_house_16.gd` / `.tscn`. The work table now has a side-view `chair_side` on each side, both facing it (the right one mirrored: new `AtlasProp.flip_h` export, `FLIPPED` list in the level script). The stool moved to Arthur's work area (`WorkStool` at `(206, 104)`), where Neo sits facing Arthur at the anvil. The blueprint's furniture and seat tables match.
    - **Workshop split off (user request):** a divider wall at col 10 (`DIVIDER_COL`, rows 0–5) now separates the dining room from Arthur's workshop, with a 2-tile doorway at its south end (y 96–128). It's a dark wall top trimmed with the border beams (`DividerBeams`) plus a collision rect. Arthur's corner is tighter: weapon rack (234, 46), cauldron (262, 58) against the forge, anvil and Arthur up to y 90, quench tub (284, 88) beside the anvil; the sconce moved to the plain bay at x 208 and the herb bay sits above the rack. The stool is inside the workshop at (196, 68), facing the forge corner.
- **Lively water + interior doors, code-drawn (Claude Code, 2026-11-27; user request):** all drawn pixel by pixel from the 16 px palette by `art_raw/scripts/build_water_and_doors_16px.py` (no AI, no blur). See it with **F6** on `scenes/levels/water_preview.tscn`. `verify_water` 24/24 (added to `tests/run_tests.sh`).
  - **Water tiles** (`assets/tilesets/water_16px/water_lively_16.png`, manifest beside it): the 16-corner shoreline set plus 4 open-water variants, every tile animated over 4 frames: the foam laps at the shore, glints swell and fade, sun sparkles blink, and north banks throw a dark reflection. The corner index matches `vibe_test._corner_index`.
  - **Water life** (`scripts/components/water_life.gd`, `WaterLife`): point it at a TileMapLayer and it adds lily pads (some with flowers), drifting leaves and petals that steer off the shore, fish shadows that surface and leave a ripple, random ripples and sparkles, and swaying reeds on mostly-water shore tiles. Static helpers for swimming later: `WaterLife.splash(parent, pos)`, `ripple()` and `make_wake()`. In the preview Neo can walk on the water (swimming isn't in yet): he splashes in, gets a wake, and leaves a ripple.
  - **Interior doors** (`assets/tilesets/interior_16px/door_interior_front_5f.png` and `door_interior_side_5f.png`, `doors_manifest.json`): a front door for wall faces and a side door for the cutaway side walls (like the dining/workshop divider). Each has 5 frames (closed to 90 degrees) opening one way per row: inward/outward for the front door, east/west for the side door. Play a row backwards to close.
  - **In game (same day):** the vibe-test pond (`vibe_test.gd` `_paint_lively_water`) now uses the lively water at runtime with a `WaterLife` node (the editor keeps the placeholder water, so `r0_overworld.tres` is untouched). Arthur's house divider doorway has an `InteriorSideDoor` (`scripts/components/interior_side_door.gd`, node `DividerDoor`) that swings open away from Neo and closes behind him. After the user said the door was too big, then too wide, the side door is now a pair of thin, low half-leaves. Tests: `verify_vibe` 25/25, `verify_house16` 80/80, `verify_water` 24/24.
  - **Next:** use the front door sheet on a wall-face doorway when an interior has one; real swimming (the splash, wake and ripple helpers are ready).
- **Dawnhearth field built (Claude Code, 2026-11-27; user request):** Antigravity's field layout (8 zones, 68x44 tiles) polished into `docs/dawnhearth_field_blueprint.md` and built in game as `scenes/levels/dawnhearth_field.tscn` (`scripts/levels/dawnhearth_field.gd`). Arthur's house front door now leads out to it, and **the main scene is now `arthurs_house_16.tscn`** (Neo wakes in bed, takes his sword and shield, walks out). F6 the field to start there with gear.
  - Uses the whole 16 px overworld pack: animated trees, tall grass (cuttable), wildflower tiles, rocks, bushes, rail/picket fences, the swinging garden gate (`FenceGate`), benches you can sit on (3 views), glowing lampposts, signposts, crate/barrel/vase breaks, 2 chests with bobbing arrows (`OverworldChest`, flags `field_chest_*`), the 3 houses (cottage doors are locked with a note), the lively lake with `WaterLife`, and Antigravity's carved cliff steps (exported to `assets/tilesets/overworld_16px/cliff_stairs_16px.png`, manifest updated) on 3 plateaus.
  - All 4 Peapod variants at 16 px (`scenes/enemies/peapod_r0.tscn`, `data/peapod_r0_<variant>_animations.json`; `Peapod` gained `animations_path`, `shadow_size`, `pea_sheet`/`pea_row`). The east gate stays shut until the 2 road Peapods are beaten, then opens and Ari flies in (`field_gate_open`, `ari_joined`).
  - `verify_field` 32/32 renders the whole map to `docs/images/dawnhearth_field_map.png`.
  - ~~Dialogue boxes and barks were still 64 px-sized~~ (fixed in the 16 px fix list below).
- **16 px fix list (Claude Code, 2026-11-27; user request, after an interview):**
  - **UI at 16 px:** NeoPixel bitmap font (`assets/fonts/neo_pixel.fnt`, built by `art_raw/scripts/build_pixel_font.py`). `Dialogue` has pixel metrics in 16 px levels: a 304×44 bottom box with a floating portrait and name tag, small bark/sign bubbles. New `PixelHud` (hearts, Sols, J/L item boxes, area-name banner, "You fell..." Retry panel that respawns at the last entrance with full hearts) and `PixelPause` (Resume / Settings / Controls / Quit; settings add volume, screen shake and fullscreen) in `scripts/ui/`. `verify_ui16` 17/17.
  - **Ari joins from the start (demo):** `ari_joined` is set on load in the house and the field; she has new field lines in `data/dialogue/ari.json`.
  - **Seats:** Neo hops on and off seats with the sit transition sheet; beds play the lie-down and wake-up transition. Back-view benches draw their backrest over him (`Seat.occupant_z`).
  - **Side door:** two leaves that Y-sort apart, with blockers on the open leaves, so Neo can't stand on it.
  - **Peapods:** smaller peas (`peapod_pea_small_16x16.png`) that stop at fences and walls (and cliffs, since round 3 below); new AI with smooth steering, goal-based wandering, line-of-sight aggro and lining up shots on a clear row or column. Pods stay on their own height (`Level.terrain_height()`), never walk onto stairs or cliffs, and only contact-hit Neo on the same height.
  - **Field rework** (`dawnhearth_field.gd`, blueprint and map updated): all front stairs are 3 wide and the 2×2 notches are gone; hillside slopes are `StairSlope` areas (`scripts/components/stair_slope.gd`) that walk Neo along the diagonal with walls on both edges and a solid cliff under them. Rounded dirt tiles (`dirt_path_smooth_16px.png`). Garden: picket only, two-leaf `FenceGate` (cols 10–11); the stubby rails and edging are gone, rail only for long runs. East gate is a two-leaf `WoodsGate`. The village grew: General Store and Rising Dawn Inn on a cobbled square (mosaic, well, stall, notice board, lanterns, banners), chimney smoke on every house, clotheslines, a paddock, a footbridge to the islet chest (`field_chest_islet`), the woodcutter's cottage moved to the south meadow. Four new oak variants (`anim_oak_young/branchy/bigleaf/old_4f.png`, `build_oak_variants_16px.py`) and organic tall-grass clumps.
  - Tests: `verify_field` 39/39, `verify_house16` 80/80, `verify_vibe` 26/26, `verify_peapod` 29/29, `verify_ui16` 17/17 (now in `run_tests.sh`), `verify_water`, `verify_nature`, `verify_breakables`, `verify_seat` pass.
  - **The user:** play the field and say what still feels off (stairs feel, gate swing, village density, Peapod behaviour, the HUD and dialogue sizes).
- **16 px fix list, round 2 (Claude Code, 2026-11-27; user playtest feedback):**
  - **Ari** no longer hides behind the bed at the start: her bed perch moved, and when her shoulder spot is over furniture or a wall she takes the other shoulder (`Ari._follow_target`).
  - **Fences block the sword:** a swing never hits anything on the far side of a fence (`Player._behind_fence`, fence bodies and gates are in group `fence` and have a wood `HitSurface`).
  - **New fence art** (`art_raw/scripts/build_fences_v2_16px.py`): rail fence with round-capped posts, white picket with pointed tips, a straight seamless two-leaf garden gate (`anim_garden_gate_double_5f.png`) and a matching rail `WoodsGate` (`anim_woods_gate_side_5f.png`). The garden's veggie clumps are now cabbage and carrot beds (`veggie_patches_16px.png`).
  - **Side bench:** Neo sits on it with only the seat's front edge drawn over him (`Seat.front_overlay`).
  - **Pickups:** smaller (10 px hearts and Sols) and they drift to Neo from 30 px away.
  - **Hillside stairs** (`StairSlope`): faster (0.95× walk speed); straight up/down on the steps hops Neo off to the edge (`Player.ledge_hop`); Neo can walk up behind the flight and be hidden by the planks (Y-sorted plank slices); a back wall on the new collision layer 10 (`StairSide`) stops him climbing on from the side and is switched off while he's on the steps; peas are stopped by the solid cliff under the steps.
  - Tests: `verify_field` 42/42 (walk-behind and hop-off checks added); house16, vibe, ui16, peapod, seat, breakables, nature, water, dbox, ari, hits, run, house, yard, player and fire all pass.
- **16 px fix list, round 3 (Claude Code, 2026-11-27; user playtest video):**
  - **Land levels:** Peapods only see, shoot and touch Neo on their own level, and Neo's sword can't reach a Peapod on another level. `Player.ground_height` keeps Neo's level on stairs and cliff faces; `Level.height_of()` compares levels. Cliff faces and rims now block peas and sight lines (peas no longer fly over cliffs).
  - **Stairs** (`StairSlope`): behind the flight only Neo's legs hide (`RISE` 18 px instead of the full 32 px drop that swallowed him), and the plank overlay is solid, so no slivers of him show through gaps. Up/down only hops him off mid-flight and only on a fresh press: holding down at the top walks him down the steps instead of jumping him off the cliff.
  - **Clotheslines:** Neo walks under the line; only the two posts are solid.
  - Bugs found in the video and fixed: Neo vanishing behind the west slope with bits of him showing through, holding down at the slope top jumping Neo off the cliff, and plateau Peapods hitting Neo below. Ari's bubbles that looked cut off were only cut by the crop of the recording.
  - Tests: `verify_field` 48/48 (new checks: no cliff jump at the top, Peapod level targeting, clothesline walk-through and solid posts).
- **16 px fix list, round 4 (Claude Code, 2026-11-27; user playtest videos + outlined screenshot):**
  - **Cliff edge gap:** Neo stops 4 px short of a plateau's front edge and 3 px short of its side rims instead of standing right on the drop.
  - **Ledge hop:** at a plateau's front edge, facing down, `[E] Jump down` shows and Interact hops Neo down to the ground (`LedgeEdge`, master plan "Contextual One-Way Ledge Hopping"). Not offered onto water or into a solid prop.
  - **Invisible barriers removed:** the side walls beside the top of the front steps are gone, and from the plateau's corner Neo steps straight onto a hillside slope (`terrain_height()` now counts that corner cell as plateau level).
  - **Behind the hillside steps:** the diagonal back wall is replaced by straight walls along the plank tops (per the user's outline), so Neo stops flat and no longer slides sideways. The plank overlay is cut along the same lines, so it hides exactly the part of him it covers, with no hair or pixels showing through. Up mid-flight now hops him off behind the steps; down still hops him to the ground in front.
  - **Ari:** her sprite draws at `z_index` 30, above every prop, tree and building.
  - Tests: `verify_field` 55/55 (new checks: edge gap, walking past the top of the front steps, corner onto the slope, ledge prompt and hop, no sliding behind the steps, hop up off the flight).
- **16 px fix list, round 5 (Claude Code, 2026-11-27; one fix at a time, user tests each):**
  - **1. Front steps' sides:** the face beside each front staircase reaches 10 px into the opening (`STEP_INSET`), so Neo's whole body stays on the planks, never over the cliff face.
  - **2. Side slopes (`StairSlope` rework):** the steps are a lane covering the planks' full height (`LANE_TOP` −11 to `LANE_BOTTOM` +13 px around the diagonal), entered at either end at any height (flat `APRON` 6 px past each end). Only left/right walks the flight; each step follows the diagonal exactly, so Neo's height in the lane never changes and walking back returns him to the same pixel (no centring, no drift). Up/down moves within the lane; its edges are plain walls (no sliding), and a fresh push past one mid-flight hops him off. The player keeps his own unslanted velocity between frames (`Player`), and the slope reshapes walk, run and roll speed alike. The cliff under the flight starts 17 px below the diagonal (`FACE_DROP`); the plateau's face starts past the slope's top end and the side rim opens just above the lane. Preview: `docs/previews/fix2_slope_foot/fix2_slope_foot.md`. The Crossroads sign moved off the Overlook slope's foot.
  - **3. Side slopes' outline behind:** the plank overlay that hides Neo behind a flight now also copies the green caps and dark outline within 3 px of the planks (`StairSlope._build_planks` edge pass), so the slope's edge stays drawn over him instead of being cut away.
  - **4. Boots stay on the side slopes' planks:** along the flight the lane's bottom rises from +13 to +5 px below the diagonal (`StairSlope.FLIGHT_BOTTOM`, `lane_bottom()`), so Neo's boots never stand out over the green lip or the cliff under the planks. Stepping on works at any height as before: stepping on low at the foot, he's lifted onto the planks across the apron (`LIFT_SPEED`). The top is unchanged from before: the plateau keeps the full lane, and over the top plank the bottom follows that plank's flat lip (`TOP_EASE_START`..`TOP_EASE_END`); walking back up along it, his feet follow it down to where he left the plateau (`TOP_FOLLOW_LOW`). Preview: `docs/previews/fix_slope_edge/fix_slope_edge.md`.
  - **Tests:** `bash tests/run_tests.sh` now runs only the 16 px suites (field, ui16, house16, vibe, water); the 64 px ones run with `bash tests/run_tests.sh legacy`. `verify_field` freezes the Peapods through the cliff and stairs checks so peas can't knock Neo off his line.
- **Reference techniques library (Claude Code, 2026-11-28; docs only, no code changed):** added `docs/reference_techniques_tmc_moonstone.md` and master plan section 8. It analyses *The Minish Cap* (decompiled source) and *Moonstone Island* (shipped data) for movement numbers, traversal methods, overworld and dungeon construction, enemy AI patterns and tool design, as `RT-…` proposals mapped to Neo's systems. **Nothing is decided:** agents must ask the user before adopting any item and record the decision in master plan section 8B. Open questions are in section 8 of the reference file.
- **Reboot plan rewrite (Claude Code, 2026-11-28; docs only, no code or art changed):** `docs/reboot_plan.md` now sets the R1.5 "style v2" target. It's based on measurements of the local REA extractions:
  - **Link:** 17–18×22 px, 15 colours, a black outline with about 27 % sel-out edges, uneven frame timing, idle = hold + blink.
  - **Moonstone player:** 4-frame walk at 10 fps, origin at the feet, a separate shadow, outline-free ground, one shared atlas layout, animated tiles from a table.
  - **Neo:** 24/180 = 13.3 % of the view height, the same as Link's 13.8 % on the GBA.

  New sections:
  - 11.3 Neo palette slots;
  - 11.4 Option A → v2 polish list;
  - 12 sprite structure and animation timing, with a per-frame `durations`/`events` JSON proposal;
  - 13 movement table;
  - 14 overworld look, layers and the screen recipe (it defers to `overworld_terrain_architecture.md` on structure);
  - 15 QA checklists.

  Proposals 7–14 in section 7 were **decided on 2026-11-28** (see section 7).
- **R1.5 Task A1 — Neo v2 model sheet (Antigravity, 2026-11-28, branch `art/neo-v2-model`) — APPROVED by user:**
  - **Branch note:** `reboot/16px` is at older commit `6d5d211` behind `main` (`32b38fd`) and `docs/overworld-terrain-spec` (`c738cce`, where the uncommitted R1.5 docs lived); branched `art/neo-v2-model` from `docs/overworld-terrain-spec` without touching `main` or overwriting approved `assets/style_guide/neo_model_32x32.png`.
  - **Craft differences fixed (comparing Option A next to `tmc/STUDY_link_front_8x_grid.png` and `moonstone/STUDY_player_front_8x_grid.png` at 8×):**
    1. **Pale cyan crown washout → saturated steel-ice hair:** Option A filled a large top dome with near-white `#d6f3ff` over `#86cef5`. Replaced hair base with darker, more saturated `#6cb0de` (+ `#4a88c4` shadow, `#34639c` deep), keeping `#d6f3ff` only as 2 px top-left crown highlights.
    2. **Smooth helmet silhouette → shaggy hair clumps & nape locks:** Both study sheets break up head edges with stepped clusters; Option A's back view was a smooth dome with a flat bottom. Cut crown clump notches into top/sides, added 2 bang locks dipping between the eyes in front, and added 3 pointed nape locks over the collar in back.
    3. **Full near-black cage → lit-edge sel-out:** Unlike Link's coloured top/left outline (~27% sel-out), Option A used 100% `#1b1926`. Applied `#34639c` sel-out on the lit top/left hair edge and `#3c4559` on lit shoulder plates, keeping `#1b1926` on bottom/right edges, boots, and cape hem (`50/201` = `24.9%` sel-out).
    4. **Pasted-on face → 1 px brow shadow under bangs:** Both references tuck the face under a continuous 1 px skin shadow below the hair. Added a continuous 1 px `#bd7b5a` brow shadow row under the bangs in front and side views.
    5. **Noisy torso confetti → single readable armor block:** Option A mixed 5 colours pixel-by-pixel across a 6 px chest. Simplified to a 2 px navy scarf + 1 px collar pin → one clean `#9aaac4` silver chestplate with one `#e2ebf5` highlight → one continuous 1 px `#9e6b44` diagonal strap → brown belt.
    6. **Cape melting into outline → lifted mid-navy + lit rim:** Option A filled most of the cape with `#212e4f` right beside `#1b1926` and notched the sides. Lifted main cape body to `#364a78` with a 1 px `#586885` top-left rim, reserved `#212e4f` for deep folds, and kept ragged notches strictly at the hem.
    7. **Unslotted colours → exact 16-slot palette:** Mapped all pixels to the 16 ordered slots (`0..15`, leaving `16..19` spare) in `assets/palette/neo_slots.json`, using only colours from `assets/palette/neos_quest_16px.hex` (slot 7 `#ffffff` shared by eye sparkle, collar pin, and pauldron glint).
  - **Deliverables:** `assets/style_guide/neo_model_v2_32x32.png` (unchanged Option A preserved at `neo_model_32x32.png`), `assets/palette/neo_slots.json`, `art_raw/scripts/build_neo_v2_model.py`, `art_raw/previews/neo_v2_vs_optionA_8x.png`, `art_raw/previews/neo_v2_meadow_1x_4x.png`, and `art_raw/previews/neo_v2_silhouette_8x.png`.
  - **QA & checks:**
    - Grid & size: `96×32` (`32×32` cells: Front `18×24` at `x=7..24`, Back `18×24` at `x=7..24`, Right `16×24` at `x=7..22`), feet on `y=29`, pivot `(16, 30)`.
    - Colour count: **`16`** opaque colours, `0` off-palette, `0` semi-alpha, `0` open-outline holes, `24.9%` sel-out (`50/201`).
    - Readability & saturation: mean HSV saturation **`0.456`** (higher than Option A `0.414`, Arthur `0.438`, Andres `0.412`, Ira `0.371`, Ari `0.300`); filled-black silhouette clearly reads as Neo; pops on meadow at `1×` and `4×` and against grass luminance (`139.4`).
    - `python art_raw/scripts/style_ref_check.py assets/style_guide/neo_model_v2_32x32.png`: **PASS**.
- **R1.5 Task A2 — Neo v2 idle (hold + blink), idle fidget, and walk (Antigravity, 2026-11-28, branch `art/neo-v2-model`) — ✅ APPROVED by the user (2026-11-28); wired in game (C3) and merged to `main`:**
  - Derived strictly by moving pixels from approved [neo_model_v2_32x32.png](assets/style_guide/neo_model_v2_32x32.png) using only the 16 exact slots in [neo_slots.json](assets/palette/neo_slots.json) (via `art_raw/scripts/build_neo_v2_idle_walk.py`):
    - **`assets/r0_placeholder/neo_idle_v2_32x32.png`** (`96×96`, `3×3` @ `32×32`, rows `down`/`up`/`right`): f0 = approved v2 model pose, f1 = half-blink, f2 = blink (`up` holds model pose). `16` colours, `0` semi-alpha, `height=24`, feet on `y=29`.
    - **`assets/r0_placeholder/neo_idle_fidget_v2_32x32.png`** (`128×96`, `4×3` @ `32×32`): 4-frame breathing + cape breeze re-built on v2 model (head pixel-identical to v2 model, `dy=+1` on exhale f2/f3 with boots locked on `y=29`), `16` colours, `0` semi-alpha, heights `23–24`.
    - **`assets/r0_placeholder/neo_walk_v2_32x32.png`** (`128×96`, `4×3` @ `32×32`): 4-frame `step A / pass +1 px / step B / pass +1 px` walk (head pixel-identical in all 12 cells, bob `-1 px` on passing frames, alternating near/far legs & arm opposition in `down`, `up`, and `right`, stride `36 px` per cycle @ `8 fps` matching *Minish Cap* & *Moonstone* bob/arm-foot timing). `16` colours, `0` semi-alpha, heights `24–25`, feet on `y=29`.
  - **Previews:** `art_raw/previews/neo_idle_v2_8x.gif`, `art_raw/previews/neo_idle_fidget_v2_8x.gif`, `art_raw/previews/neo_walk_v2_8x.gif`, `art_raw/previews/neo_v2_idle_walk_sheets_4x.png`, and `art_raw/previews/neo_v2_idle_walk_meadow_1x_4x.png`.
  - **`style_ref_check.py`:** **PASS** on `neo_idle_v2_32x32.png`, `neo_idle_fidget_v2_32x32.png`, and `neo_walk_v2_32x32.png`.
- **R1.5 Task A3 — Remaining 9 Neo v2 sheets (Antigravity, 2026-11-28, branch `art/neo-v2-model`) — ✅ APPROVED by the user (2026-11-28); merged to `main`:**
  - Remapped and updated all 9 remaining Neo animations to the exact 16 ordered slots in [neo_slots.json](assets/palette/neo_slots.json) via `art_raw/scripts/build_neo_v2_all_sheets.py` without touching the original sheets. Every static-head frame (`0` pixel diffs) matches approved [neo_model_v2_32x32.png](assets/style_guide/neo_model_v2_32x32.png); custom wind-swept, guard-brow, blink, sleep, and tucked roll-ball frames carry the v2 hair silhouette, `#34639c` hair sel-out / `#3c4559` top-left pauldron sel-out (zero extra `#1b1926` outer bumps), continuous 1 px `#bd7b5a` brow shadow, simplified chestplates/diagonal strap, and lifted `#364a78` cape + `#586885` rim while preserving grid counts, dimensions, and socket anchors:
    - **`assets/r0_placeholder/neo_run_v2_32x32.png`** (`192×96`, `6×3`, `16` cols, height `22–23`, `0` semi-alpha, `0` pinholes, feet `y=29`, `style_ref_check`: **PASS**)
    - **`assets/r0_placeholder/neo_swing_v2_32x32.png`** (`160×96`, `5×3`, `16` cols, height `23–25`, `0` semi-alpha, `0` pinholes, feet `y=29`, `style_ref_check`: **PASS**)
    - **`assets/r0_placeholder/neo_roll_v2_32x32.png`** (`192×96`, `6×3`, `16` cols, height `16–22`, `0` semi-alpha, `0` pinholes, bottom `y=29`, `style_ref_check`: **PASS**)
    - **`assets/r0_placeholder/neo_block_v2_32x32.png`** (`128×96`, `4×3`, `16` cols, height `22–23`, `0` semi-alpha, `0` pinholes, feet `y=29`, `style_ref_check`: **PASS**)
    - **`assets/r0_placeholder/neo_shield_walk_v2_32x32.png`** (`128×96`, `4×3`, `16` cols, height `22`, `0` semi-alpha, `0` pinholes, feet `y=29`, `style_ref_check`: **PASS**)
    - **`assets/r0_placeholder/neo_sit_v2_32x32.png`** (`128×96`, `4×3`, `16` cols, height `21–22`, `0` semi-alpha, `0` pinholes, bottom `y=29`, `style_ref_check`: **PASS**)
    - **`assets/r0_placeholder/neo_sleep_v2_32x32.png`** (`128×32`, `4×1`, `16` cols, height `23`, `0` semi-alpha, `0` pinholes, bed bottom `y=28`, `style_ref_check`: **PASS**)
    - **`assets/r0_placeholder/neo_sit_transition_v2_32x32.png`** (`96×96`, `3×3`, `16` cols, height `21–23`, `0` semi-alpha, `0` pinholes, `y=29` / mid-hop `y=27`, `style_ref_check`: **PASS**)
    - **`assets/r0_placeholder/neo_sleep_transition_v2_32x32.png`** (`96×32`, `3×1`, `16` cols, height `22–23`, `0` semi-alpha, `0` pinholes, `y=29` / reclined `y=28`, `style_ref_check`: **PASS**)
  - **Previews:** `art_raw/previews/neo_v2_all_sheets_4x.png` (`1344×1872`, `4×` labeled grid across all 9 sheets on `#729660` backdrop) and 8× animated GIFs for every sheet (`neo_run_v2_8x.gif`, `neo_swing_v2_8x.gif` + Starlight sword/arc, `neo_roll_v2_8x.gif`, `neo_block_v2_8x.gif` + Winged-Star shield/parry, `neo_shield_walk_v2_8x.gif` + shield, `neo_sit_v2_8x.gif`, `neo_sleep_v2_8x.gif`, `neo_sit_transition_v2_8x.gif`, `neo_sleep_transition_v2_8x.gif`).
- **R1.5 Task A4 — "Perfect screen" 16 px v2 tile kit (Antigravity, 2026-11-29, branch `art/perfect-screen-tilekit`; ✅ APPROVED and installed 2026-12-01 with the fixes below):**
  - Built outline-free terrain, cliff terraces, split tree crowns/trunks, animated water/foam/flowers/waterfalls, slot layout, and animation JSON via `art_raw/scripts/build_overworld_v2_tilekit.py` (locked 100% to `assets/palette/neos_quest_16px.hex`, `0` semi-transparent pixels, `0` near-black `#1b1926` on ground/cliffs/water/trees):
    - **`assets/tilesets/overworld_16px/overworld_ground_v2_16px.png`** (`128×96`, `8×6`, `48` tiles, median `4.0` cols, max `7`): calm base grass `(0,0)` + 4 *Minish Cap* 2-tone blade tuft variants `(70/12/8/5/5)`, static `GroundDetail` clover/pebble/crack decals, `4f` swaying daisy & blossom clusters, `16-corner` calm smooth dirt path, `1–3 px` south/east `#4e824c` cast-shadow strips, `4f` tall grass, and cobble plaza.
    - **`assets/tilesets/overworld_16px/overworld_cliffs_v2_16px.png`** (`192×128`, `12×8`, `53` tiles, median `5` cols, max `10`): outline-free (`#335e43` grass overhang rim, `#4a3830` rock borders), scalloped grass lip, 2-row layered rock shelves (`Face_W/M1/M2/M3/Moss/E`, `In_NW..In_SE`, 2-tier stacked faces), front carved stairs (`L, M, R, Single`), and south & east cast-shadow strips.
    - **`assets/tilesets/overworld_16px/overworld_canopy_v2_16px.png`** (`128×96`, `8×6`, `25` tiles, median `5` cols, max `6`): overlapping multi-lobe forest canopy wall (`3×3` + blossom/pine fills, south trunk skirts, north `CanopyOverlay` overhanging lips in `#335e43`).
    - **`assets/tilesets/overworld_16px/anim_cliff_waterfall_v2_4f.png`** (`128×32`, `4 × 32×32`, median `8.0` cols, max `10`) & **`anim_waterfall_splash_v2_4f.png`** (`128×16`, `4 × 32×16` transparent overlay, median `4.0`, max `4`).
    - **`assets/tilesets/overworld_16px/cliff_caves_v2_16px.png`** (`144×32`, `3 × 48×32`: `open`, `cracked`, `opened`, median `7.0` cols, max `8`; `#1b1926` restricted strictly inside open cave arch void).
    - **Split trees (`World` trunks + `CanopyOverlay` `z=5` crowns @ `3 fps`):** **`oak_trunk_v2.png`** (`32×40`, `4` cols), **`oak_crown_v2_4f.png`** (`128×40`, `6` cols), **`pine_trunk_v2.png`** (`24×40`, `4` cols), **`pine_crown_v2_4f.png`** (`96×40`, `5` cols).
    - **`assets/tilesets/water_16px/overworld_water_v2_16px.png`** (`256×80`, `16×5`, `80` tiles, median `6.0` cols, max `8`): `16-corner` calm-grass shoreline + `4f` animated foam & open water `A–D`.
    - **Specs & tables:** **`assets/tilesets/overworld_16px/layout.json`** & **`data/animated_tiles.json`** (`6 fps` water & shore foam, `3 fps` flowers & tall grass, `10 fps` waterfall & splash).
    - **Mock preview & check:** **`art_raw/previews/perfect_screen_mock_1x_4x.png`** (`1312×978`: `1×` `320×180`, `1×` desaturated luminance check showing Neo v2 popping cleanly, and `4×` viewport); `python art_raw/scripts/style_ref_check.py` **PASS** on all `11` PNGs.
  - **User review (2026-11-29): changes requested** for the waterfall, the cliff faces (the thin R_DEEP fissure lines read as cracks), the stairs (flat, no depth) and the chest (flat loaf, lid inflates instead of hinging). The revision prompt is "A4-fix" in `docs/agent_prompts_r1_5.md`.
  - **A4-fix (Claude Code, 2026-11-29): candidate, waiting for approval.** It uses the pixel-art skill. Grids, slots, file names and frame counts are unchanged, and the waterfalls weren't touched. Pre-fix copies are in `art_raw/backups/*_a4_pre_fix.png`.
    - **Cliff faces** (`build_overworld_v2_tilekit.py`, `_stamp_rock_shelves` / `_cliff_face_tile`): every 1 px R_DEEP fissure line is gone.
      - Fixed bands are shared by every face tile: upper row y 7–11 and 12–15, lower row y 0–5 and 6–10. The foot (y 11–13) is the darkest band, with the cast shadow at y 14–15.
      - Each shelf has a 1 px R_LIGHT top, an R_MID fill, a 1–2 px R_SHADE underside and a shaded east end. Block tops step down 0–1 px and the corners are rounded.
      - Joints vary per variant (`SHELF_JOINTS`). The lowest band uses the darker ramp. W/M1–M3/Moss/E, the stacked face (an extra shelf in place of the lip), the stair cheeks and the cave stamps all line up.
    - **Cracked wall** (`cave_cracked`): one bold 2 px R_DEEP crack with an R_LIGHT chipped rim, chips at each turn and 3 rubble pebbles at the foot. It's no longer in the mock, since it hides nothing there.
    - **Stairs** (cols 5–8, rows 0–2): stone steps over 40 px (lip row y 8 → lower row y 15), 8 steps, each a 2 px lit tread over a 3 px riser.
      - The cheeks use the shelf texture, with a 1 px R_DEEP inner edge, a shaded inner wall on the left and a lit one on the right.
      - The left cheek casts a 1–2 px shadow on the steps. The centre is worn lighter (`ebd4a0`), there are moss tufts at the step ends, and the top step slides out from under a scalloped grass lip.
    - **QA:** `overworld_cliffs_v2_16px.png` uses 10 colours (tile median 5, max 10, 0 `#1b1926`). `cliff_caves_v2_16px.png` has a tile median of 6 and a max of 8, with `#1b1926` only inside the open arches. `style_ref_check` **PASS** on both. A rebuild leaves every other A4 file byte-identical.
    - **Chest:** candidate `art_raw/candidates/anim_chest_open_4f.png`, built by `art_raw/scripts/build_chest_claude.py`. It's 80×20, 4 frames of 20×20, with the feet line at y 17 and the same soft shadow.
      - Frame 0 is the closed 3/4 chest: a light lid top, a lid front band, a dark seam, a darker body front, 2 straps, corner caps and a gold plate with a 1 px keyhole. Frame 1: the lid tips back and the seam glows. Frame 2: the lid stands upright with its underside facing us, and the interior is dark. Frame 3: the lid is tipped past upright and a gold glow rises, with a sparkle.
      - 13 colours, QA (shadow excluded) and `style_ref_check` **PASS**.
      - Proposed timing is 80 / 60 / 60 / 140 ms. `overworld_chest.gd` is unchanged.
      - The mock uses the candidate while it exists.
    - **Boards:** `art_raw/previews/a4fix_{cliff_face,cracked_wall,stairs,chest}_before_after_6x.png` (built by `build_a4_fix_boards_claude.py` and `build_chest_claude.py`), `chest_open_claude_8x.gif` (old: `chest_open_a4_old_8x.gif`) and a fresh `perfect_screen_mock_1x_4x.png`.
  - **Tileset polish pass (Claude Code, 2026-11-29): candidate, waiting for approval.** The user asked to polish every tileset before the chest. New drawing code is in `art_raw/scripts/tilekit_polish_claude.py`, imported by the tile-kit builder. Slots, sizes and frames are unchanged. Pre-fix copies are in `art_raw/backups/*_a4_pre_fix.png`.
    - **Ground:**
      - The grass variants use 3–5 px two-tone blade tufts plus a sunlit sheen patch, instead of 1–2 px specks.
      - The `cracked_ground` slot is now a turned-earth dig spot, replacing the noisy R_DEEP line decal.
      - The cobbles are rounded stones in R_SHADE mortar on one tiling 16×16 layout. The 4 variants differ only in a split stone, a chipped face and moss, so they tile in any mix.
      - Tile median 4, max 7.
    - **Canopy:** new trunk skirts (`Skirt_W/M/E`): hanging leaf tips, deep shade, trunks with a lit left side and root flare, and a scalloped shadow edge. I tried a lobe redraw of the canopy fill, but it read as diagonal streaks, so the original puff fill stays.
    - **Trees:**
      - The oak crown is clustered lobes with a lit top-left, contours between lobes and a shaded underside, replacing the speckle.
      - The pine crown is 3 drooping tiers drawn bottom-up, each with a dark scalloped hem and a lit left side.
      - The pine trunk has root flare and bark marks.
      - All keep their 4-frame sway.
    - **Water:** reviewed and unchanged. The shore rim, foam and glints already read well in the mock.
    - **Waterfall edges:** `build_waterfall_claude.py` now cuts the 4 px rock sides from the live cliff tiles (the tall falls use face, stack, stack and face rows). The candidates are the 4 fall sheets in `art_raw/candidates/`. The splashes are unchanged, and the mock uses the candidates.
    - **QA** passes on every changed file, with 0 `#1b1926` on terrain. `style_ref_check` **PASS**. The tall falls have up to 11 colours in a tile (the foam exception).
    - **Boards:** `art_raw/previews/a4fix_{ground,canopy,trees}_before_after_6x.png`, `a4fix_trees_sway_6x.gif`, `a4fix_waterfall_edges_before_after_5x.png` and the refreshed `perfect_screen_mock_1x_4x.png`.
  - **Waterfall-to-pond blend + pond life (Claude Code, 2026-12-01): candidate, waiting for approval.** The user is fine with the cliff faces, stairs and dirt path as they are in the A4-fix "after" versions.
    - **Blend:** in the mock the pond now runs up to the cliff foot under the fall (3 extra water vertices at y 3, normal 16-corner tiles). The splash mound sits 5 px higher, on the water. New overlays `art_raw/candidates/anim_waterfall_apron_v2_4f.png` (4 x 64x16) and `anim_waterfall_apron_3w_v2_4f.png` (4 x 80x16): broken foam arcs spreading 2 px per frame (FOAM -> ICE -> SHAL) and a W_DEEP reflection under the cliff foot. QA and `style_ref_check` **PASS**.
    - **Pond life:** the existing `water_16px` lily pads, fish shadows, reeds, leaves, ripples and sparkles, unchanged, placed clear of the foam.
    - Builder `art_raw/scripts/build_waterfall_pool_claude.py`; `build_overworld_v2_tilekit.py` gained `compose_screen(frame, under)` for animated mocks. Previews: `perfect_screen_water_alive_4x.gif`, `waterfall_pool_before_after_6x.png`, `perfect_screen_mock_1x_4x.png`.
  - **✅ A4 APPROVED by the user and installed (2026-12-01).** This covers the A4-fix, the polish pass and the pond blend; their "waiting for approval" notes above are closed.
    - Copied from `art_raw/candidates/` into `assets/tilesets/overworld_16px/`: the chest, the 4 refreshed-edge waterfall sheets and the 2 new foam aprons. Replaced files are in `art_raw/backups/*_a4_pre_install.png`.
    - `layout.json`, `data/animated_tiles.json` (`waterfall_apron`, `waterfall_apron_3w`) and `manifest.json` (chest timing) are updated. A tile-kit rebuild leaves the installed PNGs byte-identical. `build_r1_environment_pack.py` no longer overwrites the chest.
    - `overworld_chest.gd` plays the approved 80 / 60 / 60 / 140 ms timing. `equipment_chest.gd` still uses its own even fps.
    - All 6 16 px suites passed (0 failed).
- **C4 + C5 (Claude Code, 2026-12-01): overworld terrain engine and the perfect screen.** Merged to `main`; the F6 check is still the user's to do.
  - **C4:** `scripts/levels/overworld_terrain.gd` (`OverworldTerrain`) builds from 3 ASCII maps: layers `Ground`, `GroundDetail`, `Cliffs`, `CanopyBase`, `CanopyOverlay` (z 5), collision, ledge hops and `height_at()`. `TileAnimations` drives `data/animated_tiles.json`. `W` runs of 2 / 3 over 2 / 4 rows pick the 4 fall sheets with splash and apron; runs of 1 or 4+ are a `push_error`. `CanopyTree` splits trunk and crown (60 % fade). `WaterLife` gained `keep_clear` (1 tile around falls) and `reed_min_water`.
  - **C4 finished (2026-12-01):** `Ambient` (`scripts/components/ambient.gd`): butterflies, birds that fly off within 40 px and come back later, falling leaves, water sparkles and grass rustles. `B` features build 5x2 and 3x4 bridges from the approved `village_16px` art, with their rails redrawn on `CanopyOverlay` (`add_overhead()`, which also serves eaves or archway tops). Houses need no split: y-sorting already hides Neo behind them, and no current art has an overhang he walks under from the front.
  - **Still open:** feature `G` (cave mouth, not part of C4) reports an error. `vibe_test` is unchanged, and Dawnhearth Field isn't ported.
  - **Checked by eye and fixed (Claude Code, 2026-12-01):** stress maps of inner corners, 4-row faces, cobble and terraces.
    - Inner rim corners were rotated 180° and showed as loose specks. The sheet's `In_NW` has its nook in the south-east.
    - 4-row faces had a false base halfway up: the sheet's `lower_join` repeats the base shadow, so both middle rows now use `upper_join`.
    - The opaque rim fill hid dirt, cobble, decals and grass variants on plateaus; it's no longer painted.
    - Tier-2 faces now shade the terrace under them (`TerraceShadows` layer). Cobble variants are hashed, with the glint and moss stones rare.
    - `perfect_screen`: the top boundary now keeps Neo fully on screen on the terraces.
    - Art gaps left (need new art, the user's call): cobble has no edge tiles, so plazas have hard square edges; inner-corner joints have a 1–2 px nub.
    - All 16 px suites passed (`verify_terrain` 36/36).
- **R1.5 Task A5 — ambient life (Claude Code, 2026-12-01): ✅ APPROVED by the user and installed in `assets/sprites/ambient_16px/`.** Butterfly (2 colours, 4f), bird (hop 2f, take-off 3f, fly 2f), falling leaf (4f), water sparkle (3f), grass rustle (3f) and `manifest.json` in `art_raw/candidates/ambient_16px/`, built by `art_raw/scripts/build_ambient_life_claude.py`. At most 6 colours each; QA and `style_ref_check` **PASS**. Previews: `ambient_a5_sheets_8x.png`, `ambient_a5_6x.gif`.
  - `ambient.gd` loads only the installed pack; the candidate fallback is removed.
  - **C5:** `scenes/levels/perfect_screen.tscn` (open it and press F6). It's a new scene instead of a rebuild of `vibe_test`, so the R0 sandbox and its tests keep working. Test: `tests/verify_terrain.gd` (in the default `run_tests.sh`).
  - **Recipe checklist (where to find each item):**
    1. Landmark: the waterfall, top left.
    2. Two heights + shortcut: the east terrace (front stairs, then `[E] Jump down` beside them).
    3. Bending path: from the west edge, up to the stairs, and out east.
    4. Secrets: the cracked wall under the chest (inspect it from below); the tall grass clump, bottom left (drops Sols or hearts).
    5. Unreachable hook: the chest on the west terrace, top.
    6. Ambient life: butterflies, birds and falling leaves (A5); pond fish, lily pads and reeds; swaying trees, flowers and grass.
    7. Open ground: the meadow between the pond, the path and the cliffs (not measured).
- **Claude Code pixel-art skill (2026-11-29):** added `.claude/skills/pixel-art/`.
  - `SKILL.md` covers the workflow, craft rules and recipes.
  - `pixkit.py` holds the shared helpers: palette-locked `C()`, `paint_rows`, `outline` with sel-out, `scroll`, `qa`, `no_copy_check` and the preview, GIF and compare boards.
  - Claude Code can now build art the way Antigravity does, writing candidates to `art_raw/candidates/` and only replacing files in `assets/` after the user approves.
  - **First candidate:** `art_raw/candidates/anim_cliff_waterfall_v2_4f.png` + `anim_waterfall_splash_v2_4f.png`, built by `art_raw/scripts/build_waterfall_claude.py`.
    - It has a seamless 4-frame loop (a 16 px pattern scrolled 4 px per frame), 2 px ribbons, a rounded crest with a curl band, edge spray and a churning foam foot.
    - 11 colours; QA and style_ref_check **PASS**.
    - Preview: `art_raw/previews/waterfall_A4_vs_claude_6x.gif`.
  - **Replaced on 2026-11-29 by a "soft cloud" version.** The user prefers Moonstone Island's waterfall style, so `build_waterfall_claude.py` now draws an original waterfall in that design language:
    - a calm body;
    - travelling foam bands with scalloped undersides;
    - a 3-lobe foam mound that boils, with droplets and ripples.

    It's drawn from scratch in Neo's palette, with no reference pixels.
    - QA and `style_ref_check --tiles` (it now also compares against the animated reference tiles) **PASS**.
    - Preview: `art_raw/previews/waterfall_cloud_claude_6x.gif`.
    - **Extended on 2026-11-29 (Claude Code):** the same builder also makes a 3-tile-wide fall (`anim_cliff_waterfall_3w_v2_4f.png`, 192×32), stepped tall falls for 4-row stacked cliffs (`anim_cliff_waterfall_tall_v2_4f.png` 128×64, `anim_cliff_waterfall_3w_tall_v2_4f.png` 192×64) and a 3-wide splash (`anim_waterfall_splash_3w_v2_4f.png`, 192×16). QA and `style_ref_check --tiles` **PASS**. Preview: `art_raw/previews/waterfall_family_claude_5x.gif`.
    - **APPROVED by the user (2026-11-29) and swapped in:** all 6 files are in `assets/tilesets/overworld_16px/`; the A4 originals are in `art_raw/backups/*_a4_original.png`. `layout.json` and `data/animated_tiles.json` list `cliff_waterfall_3w`, `cliff_waterfall_tall`, `cliff_waterfall_3w_tall` and `waterfall_splash_3w` (4 frames, 10 fps). `build_overworld_v2_tilekit.py` no longer draws waterfalls; it loads these, so a rebuild keeps them (rebuild verified byte-identical). Placement spec: `overworld_terrain_architecture.md` 3.B + the `W` legend; added to the C4 prompt. `OverworldTerrain` doesn't exist yet, so no code places falls today.
- **Terrain art v3 + map maker v2 + playable Dawnhearth v2 (Claude Code + Antigravity wrap-up on branch `feat/map-maker-v2-terrain-v3`, 2026-12-02):**
  - **Art (built, installed as new `*_v3*` files; the v2 files are untouched, and `OverworldTerrain.art = "v2"` switches back):** brighter Moonstone-style grass (every ground greens shifted one notch, new tuft patterns), carved stone stairs, bridges drawn from one design (front 3x4 and side 4x3 share a 34 px deck), a chunky auto-connecting fence set (16 pieces), a field-style garden gate and a heavy palisade woods gate with a padlock, tilled soil (16-corner autotile) with 12 crop sprites, lush tall grass, a dark forest floor. Scripts: `art_raw/scripts/build_*_v3_claude.py`; previews in `art_raw/previews/`.
  - **Map maker v2 (`scenes/tools/map_maker.tscn`, `docs/map_maker.md`, `data/maps/dawnhearth_field_v2.gd`):** picked up after Claude Code's 5-hour limit on the 4 worker forks, moved onto branch `feat/map-maker-v2-terrain-v3`, fixed remaining regressions (NUL group-separator sentinel in `sprite_browser.gd`, lambda captures in `map_maker.gd` and `maker_clip.gd`, fractional UI scale restored for `play()`, `Ctrl+F` search focus, `snap_offset` lookup, drag-laying `cell+scatter` sprites, `.floor()` in `dab()`, `"detail"` layer toggling `terrace_shadows`, protected `dawnhearth_field_v2.gd` 234-object load without `MAP_MAKER = 1`, `verify_map_maker.gd` dynamic `art` read, unclipped play hint in `map_play.gd`), folded `docs/map_maker_v2_contract.md` into `docs/map_maker.md` (contract removed), and wired `verify_catalog`, `verify_map_data`, `verify_map_widgets`, and `verify_map_maker` into `tests/run_tests.sh`.
  - **Playable Dawnhearth Field applied (`scenes/levels/dawnhearth_field.tscn`, `scripts/levels/dawnhearth_field.gd`):** now builds directly from `data/maps/dawnhearth_field_v2.gd` through `OverworldTerrain` (`v3` art, readable `ForestTree` names) and `MapBuilder` (`Builder.play_object()`, `"Glow"` lamppost lights, solid clothesline posts), adding Arthur's enterable front door (`from_house` at `(162, 210)` -> `arthurs_house_16.tscn`), chimney smoke, authentic locked-door cottage notes, Peapod guard gate unlock (`EastGate`), `WaterLife`, and dynamic `Ambient` life. Whole-field stitch preview updated in `docs/images/dawnhearth_field_map.png`. Waiting for the user's approval to merge `feat/map-maker-v2-terrain-v3` into `main`.
  - **Tests (`bash tests/run_tests.sh` on `feat/map-maker-v2-terrain-v3`):** `verify_anim_events` 14/14, `verify_field` 48/48, `verify_ui16` 17/17, `verify_house16` 80/80, `verify_water` 24/24, `verify_terrain` 51/51, `verify_catalog` 88/88 (`256` entries across `19` groups), `verify_map_data` 35/35, `verify_map_widgets` 102/102, `verify_map_maker` 115/115 (`verify_vibe` 38/39: `FAIL walks at ~72 px/s (106 px in ~50 frames)` render-frame pacing flake while Godot Editor/Map Maker are open, matching the earlier `PROGRESS.md` note; `roll->walk cruise 72` and `rock bounces the sword back` passed).
- **Next up (16 px reboot, branch `reboot/16px`; Neo first):**
  - **Section 7 decided (2026-11-28):** keep 320×180; every character ≤ 20 colours in fixed slots (Neo's 16 slots plus 4 spare, the gold pin shares slot 7); sel-out on lit hair and shoulder edges; idle = hold + blink with `idle_fidget` every 3rd cycle; animation JSON gets `durations` + `events`; no near-black on ground; `CanopyOverlay` holds crowns, eaves and rails, and a crown fades to 60 % while Neo is under it; a fixed atlas slot layout per terrain family.
  - **Claude Code:** A4 is approved and installed (2026-12-01); C4 and C5 are built (see above). **A5** is approved and installed. Next: the user checks `perfect_screen.tscn` with F6.
  - ~~**The user / Antigravity / Claude Code:** review Task A4~~ (done) (`art_raw/previews/perfect_screen_mock_1x_4x.png` + `assets/tilesets/*/*_v2*` + `layout.json` + `data/animated_tiles.json`) on branch `art/perfect-screen-tilekit`. Approve merge to `main`, then **C4** (`OverworldTerrain` layers & `animated_tiles.json`) / **C5** (build the `20×11` perfect screen) and **A5** (ambient life).
  - **The user / Antigravity / Claude Code:** Task A3 (`art_raw/previews/neo_v2_all_sheets_4x.png`, 8× animated GIFs, and the 9 `assets/r0_placeholder/*_v2_32x32.png` sheets) is **APPROVED (2026-11-28)**, merged to `main` and wired in game (C3, 2026-11-29). The A3+ v3 motion pass is wired too (C3, 2026-12-01). Ready for Antigravity to start **R1.5 task A4** (terrace & waterfall ground tiles) when prompted.
  - **Claude Code (proposed `data/neo_r0_animations.json` timing for C1 / C3 once A2 is approved):**
    - `idle` hold `2.5–4.0 s` randomized in code, blink `80 ms + 50 ms`; `idle_fidget` every 3rd idle cycle; `walk` `8 fps`. Socket anchors in `data/neo_r0_socket_anchors.json` remain valid (`32×32`, foot pivot `(16, 30)`).
    ```json
    {
      "name": "idle",
      "sheet": "res://assets/r0_placeholder/neo_idle_v2_32x32.png",
      "cols": 3,
      "fps": 20,
      "loop": true,
      "durations": [50.0, 1.6, 1.0],
      "events": { "1": ["blink"] }
    },
    {
      "name": "idle_fidget",
      "sheet": "res://assets/r0_placeholder/neo_idle_fidget_v2_32x32.png",
      "cols": 4,
      "fps": 4,
      "loop": false
    },
    {
      "name": "walk",
      "sheet": "res://assets/r0_placeholder/neo_walk_v2_32x32.png",
      "cols": 4,
      "fps": 8,
      "loop": true,
      "events": { "0": ["footstep"], "2": ["footstep"] }
    }
    ```
  - ~~**Claude Code:** C1, C2, C3~~ (done 2026-11-28; see below). Next for Claude Code: C4 (overworld layers + animated tiles), after the A4 tile kit.
  - **The user:** test in F5 (`vibe_test.tscn`). Check:
    - the idle: stand still for a hold and blink, and a fidget every 3rd cycle;
    - the v2 walk;
    - the roll: the burst, then flowing into a walk or run;
    - rolling into the cliff face north of the clearing, which should bounce you back;
    - the shield walk at 43 px/s (the vibe test gives no shield: try it in Dawnhearth Field, where F6 starts with sword and shield, or after the house chest).
    A2 is approved (2026-11-28), so the v2 idle/walk wiring stays.
    After the A3 + v3 wiring (2026-12-01), also check at 1× in F5: run (Shift), sword swing in all 4 directions with the sword socket lined up to the hands, roll, block (K) and parry, shield walk, sitting on a chair and lying in bed (Arthur's house) including the hop in/out.
- **R1.5 Task A3+ — Neo v3 motion study, step 1 (Claude Code, 2026-11-29, branch `art/neo-v3-motion-study`; study only, no art changed) — ⏳ waiting for the user's OK and priority order:**
  - **What it is:** A3 only recoloured the 9 action sheets, so their motion is still Option A. This study puts every v2 sheet at 8× next to the *Minish Cap* and *Moonstone Island* references and measures what the references do and what Neo lacks. The references are craft only: no pixels, poses, colours or timings are copied.
  - **How it was measured:** the reference GIFs were scaled back to 1× and their checker background keyed out. Each frame was measured for top and bottom row, width, foot span, head x and silhouette change versus frame 0 ("Δsil", the number of pixels that change between filled and empty). Neo's sheets got the same numbers. The boards (git-ignored, they hold reference frames) are `art_raw/previews/study_v3/cmp_run.png`, `cmp_swing.png`, `cmp_guard.png`, `cmp_up.png` and `neo_<anim>_v2_board_8x.png`.
  - **What the references do (scale: Link ≈ 22–24 px tall, the Moonstone player ≈ 33–37 px, Neo 24 px):**

    | Reference | Frames · timing | Bob / squash | Legs and arms | Follow-through |
    |---|---|---|---|---|
    | TMC walk down | 10f × 50 ms (0.5 s) | top row moves 2 px (16–18); feet lift 2 px | Δsil up to 106 px (~30 % of the body); foot span 4 px (feet together) → 12 px | head locked; hands swing out past the body edge |
    | TMC walk side | 10f × 50 ms | 2 px bob; width 19–23 | foot span 7 px at contact → 17–18 px at full stride; Δsil up to 153 | the head leads by +1 px on the stride frames; the cap tip trails |
    | TMC walk up | 10f × 50 ms | 2 px bob; height 22–25 | the lifted foot shows its light sole; arms stick out at the sides; Δsil up to 106 | back of the head locked |
    | TMC uneven timing a / b | 50·30·30·50·60·100 / 60·60·60·**30**·60… | — | — | fast middle frames, the last frame longest; one 30 ms snap frame inside an even cycle |
    | Moonstone sprint down | 4f × 100 ms | **3 px** bob (top 11–14): stretch on the push-off frame, squash on contact | one knee lifted and foreshortened per contact; arms pump outside the body; Δsil 29–54 | the hood trails 1 px on the stretch |
    | Moonstone axe down | 7f × 80 ms (560 ms) | anticipation **stretch +5 px** (≈ 14 %) arms overhead, then the body drops 7–9 px over 4 frames | the impact is shown as 3 nearly identical frames (Δprev 26–38) = a ~240 ms held impact | recovery is a separate rest pose |
    | Moonstone up ledge | 4f × 120 ms | body rises 10 px over 3 frames; stretch h32 → 36 | arms reach out to the sides, one leg raised | — |
    | Moonstone walk down / up | 4f × 100 ms | 1 px bob | arms visible beside the body in the back view | — |

    There is **no sword swing, block, roll or sit** in the reference set. For those, the principles above (anticipation stretch, held impact, longest recovery, 1–2 px bob, limbs outside the silhouette) are carried over in words only.
  - **What Neo's v2 sheets lack (measured):**
    - **Run, block, shield walk and sit all stand 2 px shorter than the approved model** (top row y 8, height 22, while idle and walk are y 6, height 24). Neo visibly shrinks 2 px when he starts to run or raises the shield.
    - **run (6f, 3 rows):** 4 of 6 frames per row are near copies of frame 0 (Δsil 4–16 px down, 8–16 up, 11–30 right). Only frames 2 and 5 change (Δsil 51–62), and only by a 1 px rise. The foot span never changes in the down row. There's no lean, the arms are hidden under the cape in the down view, and the right view's legs barely open. For comparison, the TMC side walk opens 7 → 18 px.
    - **swing (5f):** Δsil is only 45–59 down and 45–53 up; the right row is better (92–109), mostly from the cape. There's no anticipation stretch: the height goes 24 → 23 and never rises. There's no lean into the strike, and the hands don't follow the socket arc (`swing_hand_socket` right goes (13,21) wind-up → (20,22) → (21,24) → (20,25) → (19,25)). In game it plays at an even 15 fps; reboot plan 12.3 wants 40·30·30·60·100 ms.
    - **block (4f):** frame 3 is pixel-identical to frame 0 in the down row (1 px off up, 6 px right). Frame 1 differs only by 2–10 px of feet. Only frame 2 (the parry) moves, by a 1 px rise. Also, in game `block` loops all 4 columns at 3 fps, so the parry pose flashes during a plain guard every 1.3 s (a wiring note for C3, not art).
    - **shield_walk (4f):** Δsil is 4–27 px; only the boots shift, there's no bob, and the shoulders and cape never move.
    - **up-facing rows (all sheets):** the hair mass runs from y 6 to ≈ y 19 (≈ 14 of 24 px), and the cape covers the rest down to the boots. You can see no arms or hands, and only 2 px of each boot, so every up row reads as a blob that slides. The references show the arms at the sides and lift the soles 1–2 px.
    - **roll (6f):** the best of the nine. The tuck ball is 16 px tall versus 21 standing. But frame 4 (down/up) is a shrunken "mini Neo" with a head ≈ 8 px wide versus 13, which is off-model. The ball's hair is a smooth dome with no clumps (11.4 #2), and there's no landing squash: frame 5 goes straight back to a full 22 px stand.
    - **sit, sit_transition, sleep, sleep_transition:** they work. The hop is 2 px, sitting drops 1 px and the sleep breath is 4–9 px. Only the up rows have the same blob issue. Low value.
  - **Proposed v3 targets (to be drawn only after approval; all keep the grid, feet y 29, pivot (16,30), the 16 slots and sel-out, and no sword or shield in the body):**
    1. **run:** a 6f contact → down (−1 px) → up (+1 px, feet lifted 1 px) cycle ×2, so the bob range is 2 px around the 24 px model height. The down view gets arms pumping outside the cape (2 px gloves) and a lifted knee. In the right view the foot span opens ≈ 6 → 14 px, the head leads +1 px, the cape lags one frame and lifts on the up frames, and the back hair clumps trail 1 px. Timing stays an even 14 fps (a loop), 46 px per cycle.
    2. **swing:** f0 wind-up (crouch −1, arm back at the socket), f1 stretch +1 into the step, f2 impact (lean 1–2 px into the swing, front foot +2 px), f3 held follow-through (cape and hair overshoot 1–2 px), f4 long recovery. Hands follow the existing `swing_hand_socket` points, so no anchor changes. Timing `durations` ≈ 40·30·30·60·100 ms, `hit_on` on f1 and `hit_off` on f3.
    3. **block + parry:** guard f0/f1 is a braced stance (feet +2 px wider, 1 px breathe, leaning back behind the shield socket). Parry f2 is a 1 px lunge and stretch toward the shield; f3 is a distinct half-recovery, not a copy of f0. The JSON proposal would loop only columns 0–1 for `block` and play 2–3 for `parry`; that needs a frame-range option, which is C3's call.
    4. **shield_walk:** a braced shuffle with shoulders locked to the shield socket, a 1 px bob on the passing frames, feet alternating 2–3 px and the cape swaying 1 px opposite. 6–8 fps.
    5. **up rows (done inside each sheet above):** the hair mass is trimmed to end around y 16, showing the scarf and shoulder plates, with 2 px gloves at the sides that swing, the boot soles lifting 1–2 px, the back locks bouncing 1 px and the cape hem swinging.
    6. **roll:** redraw f4 on-model, add 2–3 hair clumps to the ball and a 1 px landing squash on f5.
    7. **sit/sleep and transitions:** only the up-row fix, or leave them as they are.
  - **Suggested priority:** run → swing → block/parry + shield_walk (one guard pose shared by both) → roll f4 fix → sit/sleep up rows. The 2 px height restore is part of each.
  - **The user:** OK the study and give the order (or cut items) before any drawing starts. Each approved animation then gets `art_raw/scripts/build_neo_<anim>_v3_claude.py` → `art_raw/candidates/neo_<anim>_v3_32x32.png`, an 8× GIF next to v2, QA and no-copy PASS, and a stop for approval.
- **R1.5 Task A3+ step 2 — Neo run v3 (Claude Code, 2026-11-29, branch `art/neo-v3-motion-study`) — ✅ approved (side view = v2 sheared to full height + Option 1 both-arm hands), now `assets/r0_placeholder/neo_run_v3_32x32.png` (commit ae16be4; wiring is C3's):**
  - **Order:** the user OK'd the study and chose to start with run.
  - **Builder:** `art_raw/scripts/build_neo_run_v3_claude.py`. It draws every frame from the approved v2 model grids, so the head is the exact v2 head moved as a block. It uses only the 16 `neo_slots.json` colours, keeps the sel-out on the hair and shoulder plates, and draws no sword or shield.
  - **Output:** `art_raw/candidates/neo_run_v3_32x32.png` (192×96, 6×3, same grid as v2).
  - **Previews:** `art_raw/previews/neo_run_v3_vs_v2_8x.gif` (v2 and v3 side by side per direction), `neo_run_v3_vs_v2_board_8x.png` and `neo_run_v3_meadow_1x_4x.png`. All of these are in the git-ignored `art_raw`, copied into the main folder.
  - **The cycle (per row):**
    - f0 contact: the leading foot is planted 1 px wider and the back foot is raised 2 px.
    - f1 down: the body drops 1 px, the weight goes onto the planted leg and the other foot passes.
    - f2 up: the body rises 1 px, the push-off toe stays on the ground and the swing knee is driven up.
    - f3–f5: the same with the other leg.
  - **What changed in pixels:**
    - **Height:** Neo is back to the model's 24 px (23/24/25 with the bob) instead of 22, so he no longer shrinks when he starts to run. The bottom outline is on y 29 in every frame and a boot is always on the sole row.
    - **Bob:** a 2 px range (−1 on the up frames, +1 on the down frames), against 1 px on 2 of 6 frames before.
    - **Silhouette change versus frame 0:** down is now 31–68 px (was 4–53), up 32–80 (was 8–53) and right 18–64 (v2's own side motion plus the hands).
    - **Down view:** the 2 px gloves pump. One fist goes in front of the belly while the other elbow pokes out past the cape, and they swap at the other extreme. The swing knee rises toward the viewer and the cape edges flare 1 px when they lag high.
    - **Up view:** the arm swung back shows its glove outside the cape. The kicked heel shows its sole 1–2 px up, in front of the cape. The cape sways toward the planted side, and its hem lags one frame, so it stretches and swings.
    - **Right view (the user's call, 2026-11-29: keep the v2 side run):** the approved v2 side frames are kept pixel for pixel (lean, swept hair, cape, legs) with two changes:
      - **Full height without breaking the lean (fixed after the user's 2026-11-29 review):** a plain repeated row put a vertical kink into v2's diagonal lean line, and a fist on the chest made a bulge there. In v2 the front edge steps back about 1 px per row from the chest down. So now one chest row and one thigh row are repeated, and each insert also shifts everything above it 1 px forward (a shear). The slant runs on in one straight line from the head to the back foot. The torso goes from 5 to 6 rows and the legs from 3 to 4. Heights are 24 / 24 / 25 (they were 22 / 22 / 23) and the feet stay on y 29. The head is v2's, unchanged, sitting 2 px further along the lean.
      - **Hands: both arms (Option 1, picked by the user, 2026-11-29).** With only the near arm swinging, Neo looked one-armed. Three options were mocked up (`art_raw/previews/neo_run_v3_side_arm_options_8x.png` / `_6x.gif`): both arms wide, both tucked, and v2's swept-back arms. The user picked **both arms wide**:
        - f0 and f5: the near elbow is thrown back (its glove is up behind the shoulder, above the cape) while the far fist pokes out past the belly;
        - f1 and f4: the near glove hangs at the hip and the far arm is hidden;
        - f2 and f3: the near forearm comes forward with the fist 2 px past the chest, while the far glove shows up behind the shoulder.
        - The far arm only fills empty pixels, so the body always stays in front of it. The outline from the chin down is rebuilt.
        - Single-option GIF: `art_raw/previews/neo_run_v3_side_option1_8x.gif`.
      - The comparison of "shear the chest only" and "shear the chest and legs" is in `art_raw/previews/neo_run_v3_side_shear_variants_8x.png`. Chest + legs was picked because it keeps v2's line.
  - **Checks:** the builder's verify step PASSES (bottom y 29, heights 23–25, the front and back heads = the v2 model block, the side head = the v2 run head). `qa` gives 16 colours, 0 off-palette and 0 semi-alpha pixels. `style_ref_check.py` gives **PASS**.
  - **Timing proposal (not wired):** a loop keeps even timing, and the 46 px stride per cycle at 108 px/s is unchanged:

    ```json
    { "name": "run", "sheet": "res://assets/r0_placeholder/neo_run_v3_32x32.png", "cols": 6, "fps": 14, "loop": true,
      "events": { "0": ["footstep"], "3": ["footstep"] } }
    ```

  - **Not changed:** the up view keeps the approved v2 back-of-head hair. Trimming that hair mass would change the approved model, so it would need its own OK.
  - **The user:** review the GIF and board. On approval, the candidate is copied to `assets/r0_placeholder/` (as `neo_run_v2_32x32.png` or a new `_v3` name, your call) and swing is drawn next.
- **R1.5 Task A3+ step 2 — Neo swing v3 (Claude Code, 2026-11-29, branch `art/neo-v3-motion-study`) — ✅ approved after revision 1 (2026-12-01), now `assets/r0_placeholder/neo_swing_v3_32x32.png` (wiring is C3's):**
  - **Builder:** `art_raw/scripts/build_neo_swing_v3_claude.py` (reuses the run v3 helpers). The head is the exact v2 model head, moved as a block. Only the 16 `neo_slots.json` colours are used, and no sword or shield is drawn into the body.
  - **Output:** `art_raw/candidates/neo_swing_v3_32x32.png` (160×96, 5×3, same grid as v2).
  - **Previews:** in the git-ignored `art_raw/previews/`, copied into the main folder:
    - `neo_swing_v3_vs_v2_8x.gif`: v2 and v3 side by side with the sword placed at the socket, at the proposed timing;
    - `neo_swing_v3_vs_v2_slowmo_8x.gif`: the same at 3× slow motion;
    - `neo_swing_v3_vs_v2_board_8x.png`: v2, v3, and v3 with the sword, per direction.
  - **Beats (every row):**
    - f0 wind-up: crouches 1 px, twisted away from the strike.
    - f1 launch: stretches 1 px and steps in. The height range is now 23–25; v2 went 24 → 23 and never rose.
    - f2 impact: crouches 1 px, leans into the strike, wide lunge.
    - f3 hold: the pose is held while the cape overshoots.
    - f4 recovery: settles back to level while the cape catches up.
    - The cape lags the body by one frame.
  - **What changed in pixels:**
    - **Hands:** the sword glove (2×2) sits on `swing_hand_socket` in every down and right frame, so no anchors change. The up view hides the hilt behind his back (socket z −1), so the gloves show only at the silhouette edges.
    - **Down view:**
      - the head and shoulders twist +1 px → 0 → −1 px;
      - the gap between the feet opens from 2 px to 6 px on the impact;
      - the off hand rests on the belly at the wind-up, then is thrown out to the left on the strike;
      - the cape flares opposite as one solid shape.
    - **Up view:** the shoulders turn with the sword, the cape sways the other way one beat late, and the feet widen.
    - **Right view:**
      - he leans back 1 px to cock (sword hand behind him at (13,21)), then leans forward 1 px on the strike;
      - the near foot steps out with its toe lifted on f1, then plants in a 9 px lunge;
      - the cape whips back and up on f2, then falls on f3;
      - the off arm reaches forward for balance on the wind-up;
      - the top of the cape hangs from the shoulders in every frame, and only its lower part lags, so no outline line opens between the cape and the back.
    - **Silhouette change versus f0:** down 82–114 px (v2: 26–59), up 66–100 (v2: 22–53), right 71–107 (v2: 60–109; the side view moved before as well, but mostly through the cape).
  - **Checks:**
    - the builder's verify step PASSES: bottom y 29, heights 23–25, head = v2 model block, a glove on each down/right socket;
    - `qa`: 16 colours, 0 off-palette, 0 semi-alpha;
    - `style_ref_check.py`: **PASS**.
  - **Timing proposal (not wired; C3 owns `data/neo_r0_animations.json`).** 40·30·30·60·100 ms (fast wind-up, held impact, longest recovery), with the hitbox on from f1 to f3:

    ```json
    { "name": "swing", "sheet": "res://assets/r0_placeholder/neo_swing_v3_32x32.png", "cols": 5, "fps": 25, "loop": false,
      "durations": [1.0, 0.75, 0.75, 1.5, 2.5],
      "events": { "1": ["hit_on"], "3": ["hit_off"] } }
    ```

  - **Revision 1 (the user's review, 2026-12-01):**
    - The trailing hair clumps (front and side views) read as off pixels, so they were removed from every frame.
    - The outline line across the side-view cape (a gap where the lagging cape dropped away from the shoulders) is closed.
    - The front-view cape flare on f2–f3 is now solid, with no loose strands.
  - **Known limits:**
    - In the down view at f0, the existing socket (21,22, 30°) puts the blade across the face. The same happens in v2; changing it means an anchor change, which is C3's call.
    - The up-view cape stays a broad block (the hair-mass trim needs its own OK; see the run entry).
  - **The user:** review the GIF and board. On approval the candidate is copied to `assets/r0_placeholder/neo_swing_v3_32x32.png`, and block/parry + shield_walk is drawn next.
- **R1.5 Task A3+ step 2 — Neo block/parry + shield_walk v3 (Claude Code, 2026-12-01, branch `art/neo-v3-motion-study`) — ✅ approved after revision 2, now `assets/r0_placeholder/neo_block_v3_32x32.png` and `neo_shield_walk_v3_32x32.png` (wiring is C3's):**
  - **Builder:** `art_raw/scripts/build_neo_block_v3_claude.py` (reuses the run and swing v3 helpers). The head is the exact v2 model head, moved as a block. Only the 16 slots are used, and no shield or sword is drawn into the body.
  - **Outputs:** `art_raw/candidates/neo_block_v3_32x32.png` and `neo_shield_walk_v3_32x32.png` (each 128×96, 4×3, same grids as v2).
  - **Previews:** each animation has `art_raw/previews/neo_<anim>_v3_vs_v2_8x.gif` (v2 and v3 with the shield placed at its socket, at the in-game timing; the block GIF plays guard ×2 → parry → guard) and `neo_<anim>_v3_vs_v2_board_8x.png` (v2 / v3 / v3 + shield per direction).
  - **block (the game already loops cols 0–1 as `block` and plays 2–3 as `parry`):**
    - **f0 guard:** a braced stance with the feet 2 px wider than idle and the body crouched 1 px.
    - **f1 guard:** a 1 px breathe up. The shield socket doesn't move, so the shield stays steady while the body breathes under it.
    - **f2 parry:**
      - a 1 px stretch;
      - the front-view feet widen again (lunge), and the side view steps the near foot forward and leans 1 px into the shield;
      - the sword hand is thrown back (out to the left in the front view, behind the hip in the side view, out to the side in the back view).
    - **f3 settle:** a 1 px squash with the feet back in the guard stance. The cape overshoots, flaring wider in the front view and swinging back in the side view. It is no longer a copy of f0.
    - **Hands:** the shield hand (his left) sits on `block_shield_socket` [guard, parry] in the front and side views. In the back view the shield is hidden behind him (z −1), so only the sword hand shows, at his right side.
  - **shield_walk:**
    - a braced 4-frame shuffle (contact → passing 1 px up → contact → passing);
    - in the front and back views one foot lifts on each passing frame; in the side view the feet swap front and back, and the passing foot lifts its toe;
    - the shield arm stays locked on the guard socket, the sword hand swings 1 px, and the cape sways opposite the feet.
  - **Silhouette change versus f0:**

    | | down | up | right |
    |---|---|---|---|
    | block | 23–84 px (v2: 0–42) | 16–77 (v2: 0–36) | 15–88 (v2: 2–78) |
    | shield_walk | 18–55 (v2: 12) | 8–55 (v2: 4–6) | 7–47 (v2: 10–27) |

    In the side view f2 mirrors the f0 stance, so its silhouette is nearly the same as f0.
  - **Height:** back to the model's 24 px in the front and back views (23–25 with the bob; v2 was 22). The side view kneels on purpose (22–23).
  - **Checks:**
    - the builder's verify step PASSES: bottom y 29, heights 23–25, head = v2 model block, a glove on each down/right shield socket;
    - `qa`: 16 colours, 0 off-palette, 0 semi-alpha, for both sheets;
    - `style_ref_check.py`: **PASS** for both.
  - **Timing proposal (not wired; C3 owns `data/neo_r0_animations.json`).** `block` stays frames [0, 1] at 3 fps, looping. `parry` gets a fast snap and a longer settle. `shield_walk` slows to a braced shuffle:

    ```json
    { "name": "parry", "sheet": "res://assets/r0_placeholder/neo_block_v3_32x32.png", "cols": 4, "frames": [2, 3], "fps": 12, "loop": false,
      "durations": [1.0, 2.0] },
    { "name": "shield_walk", "sheet": "res://assets/r0_placeholder/neo_shield_walk_v3_32x32.png", "cols": 4, "fps": 8, "loop": true,
      "events": { "0": ["footstep"], "2": ["footstep"] } }
    ```

  - **Revision 1 (the user's review, 2026-12-01): the side view kneels.** The user liked how v2 looked like Neo kneels a little behind the shield, and found the standing v3 side guard and walk unnatural. The side view now crouches like v2:
    - the body sits 2 px lower on the guard and settle frames, and 1 px lower on the breathe and parry frames;
    - the head leans 1 px forward (2 px on the parry);
    - the front thigh runs level out to a forward boot and the back boot folds behind under the cape (side height 22–23);
    - the side shield_walk is a crouched shuffle: the body bobs between 2 and 1 px low, the front foot steps out with its toe lifted, and the back foot drags after it.
  - **Revision 2 (2026-12-01): the side shield_walk no longer crab-walks.** The user said the shuffle (front foot always ahead, back foot dragging) walked like a crab. It is now a crouched step cycle:
    - f0 contact: the near foot is ahead on a bent knee and the far leg reaches back;
    - f1 passing: the far foot swings through with its toe lifted;
    - f2 contact: the far foot is ahead (1 px shorter stride, since it is behind) and the near leg reaches back;
    - f3 passing: the near foot swings through;
    - the far boot stays dark brown so the two legs read apart. The body still bobs between 2 and 1 px low, and the kneeling block guard is unchanged.
    - The front and back views are unchanged.
  - **Known limits (anchors, not art):**
    - In the front view the guard socket (17,21) puts the shield over Neo's mouth and chin, the same as v2.
    - The parry socket moves the shield only 1 px. A bigger shove would mean moving the anchor, which is C3's call.
  - **The user:** review the GIFs and boards. On approval both candidates are copied to `assets/r0_placeholder/` as `_v3` files, and the roll f4 fix comes next.
- **R1.5 Task A3+ step 2 — Neo roll v3 (Claude Code, 2026-12-01, branch `art/neo-v3-motion-study`) — ✅ approved, now `assets/r0_placeholder/neo_roll_v3_32x32.png` (wiring is C3's):**
  - **Builder:** `art_raw/scripts/build_neo_roll_v3_claude.py`.
  - **Output:** `art_raw/candidates/neo_roll_v3_32x32.png` (192×96, 6×3, same grid as v2).
  - **Previews:** `art_raw/previews/neo_roll_v3_vs_v2_8x.gif` (idle → roll → idle, v2 and v3 per direction), `neo_roll_v3_vs_v2_slowmo_8x.gif` (4× slow motion) and `neo_roll_v3_vs_v2_board_8x.png`.
  - **Kept:** f0 (crouch) and f1–f3 (the tucked ball) are the approved v2 frames, pixel for pixel. The builder checks this.
  - **f4, get-up (was an off-model "mini Neo" with an ~8-row head in the down and up views and a shrunken side head):**
    - now the exact model head, 5 px low (top row 11, between the ball's 14 and the stand);
    - the body is the v2 crouch folded 2 px further (the scarf and lower-chest rows dropped);
    - the gloves push off the ground at both sides (the side view: the near hand behind the knee);
    - the side view leans 1 px forward, the same as v2 f0.
  - **f5, landing squash (v2 popped straight to a full stand):**
    - the body is 1 px low (23 px, where idle is 24) and the feet are planted wide;
    - the arms are out for balance (the side view: near arm out in front, far arm back), and the side-view cape lands one beat late.
  - **Skipped on purpose:** the study suggested hair clumps on the ball, but the user turned down trailing hair clumps on the swing, so the ball keeps its v2 dome.
  - **Checks:**
    - the builder's verify step PASSES: bottom y 29, the f4/f5 heads = the model block, f0–f3 = v2;
    - `qa`: 16 colours, 0 off-palette, 0 semi-alpha;
    - `style_ref_check.py`: **PASS**.
  - **Timing proposal (not wired; C3 owns the roll events).** Keep 16 fps and the existing events (speed, i-frames on f1 and off on f4, ease). Only hold the landing a little longer:

    ```json
    "durations": [1.0, 1.0, 1.0, 1.0, 1.0, 1.5]
    ```

  - **The user:** review the GIF and board. On approval the candidate is copied to `assets/r0_placeholder/neo_roll_v3_32x32.png`, and the sit/sleep up rows (the last item) come next.
- **R1.5 Task A3+ step 2 — Neo sit + sit_transition v3, up rows (Claude Code, 2026-12-01, branch `art/neo-v3-motion-study`) — ✅ approved after revision 3, now `assets/r0_placeholder/neo_sit_v3_32x32.png` and `neo_sit_transition_v3_32x32.png` (wiring is C3's). This completes the A3+ motion pass:**
  - **Builder:** `art_raw/scripts/build_neo_sit_v3_claude.py`.
  - **Outputs:** `art_raw/candidates/neo_sit_v3_32x32.png` (128×96) and `neo_sit_transition_v3_32x32.png` (96×96), the same grids as v2.
  - **Previews:** `art_raw/previews/neo_sit_v3_vs_v2_up_board_8x.png` and `neo_sit_v3_vs_v2_up_8x.gif` (sit-in at 14 fps, then the sit loop at 3 fps; v2 and v3 side by side).
  - **Scope:**
    - Only the up-facing rows change. The down and right rows are the approved v2 pixel for pixel, and the builder checks this.
    - `sleep` and `sleep_transition` are down-only sheets with no up row, so they stay v2.
    - The seated heights (22/21 px) are kept on purpose, because he is sitting.
  - **What changed (up rows):** v2 showed no arms from behind, so the seated back read as a hair-and-cape blob.
    - **sit:** both gloves (2×2) rest on the seat just outside the cape edges. They settle 1 px with the body on f2–f3, and on the dozing frame (f3) his right hand slips 1 px further.
    - **sit_transition:** f0 has the hands at his sides; f1 (the hop) pushes them out and down off the seat edge while the cape hem kicks out 1 px; f2 lands with them on the seat.
    - The head and the approved back-of-head hair are unchanged; the builder checks this too.
    - **Revision 1 (the user's review, 2026-12-01):** the whole 2×2 gloves beside the cape looked off from behind. Only a 1×2 sliver of each glove now peeks out on the cape's edge column (x 7 / 24); the rest of the hand stays under the cape. The motions (settle, dozing slip, hop) are unchanged.
    - **Revision 2 (2026-12-01):** the user asked for the hands higher. The slivers moved up 2 px on sit (rows 23–24, beside the shoulder plates; f2–f3 settle to 24–25 and the dozing right hand slips to 25–26) and 1–2 px on sitin (rows 22–23 standing and on the hop, 23–24 landed). Each sliver now finds the silhouette's edge on its own rows, so it hugs the shoulder or cape outline at any height.
    - **Revision 3 (2026-12-01, approved):** on the dozing frame (sit f3) the right hand no longer slips lower; it now matches the left (rows 24–25).
  - **Checks:**
    - the builder's verify step PASSES;
    - `qa`: 16 colours, 0 off-palette, 0 semi-alpha, for both sheets;
    - `style_ref_check.py`: **PASS** for both.
  - **Timing:** unchanged (sit 3 fps loop, sitin 14 fps). Nothing to wire beyond the new sheet paths.
  - **Fix found on the way (roll v3, already approved):**
    - the f4 get-up frame had picked up an extra `#` outline ring outside the hair's own `d` sel-out edge, so the hair was 1 px bigger than the model;
    - the outline pass now never rings the hair's sel-out, and the roll verify step now checks every head pixel including the outline;
    - `assets/r0_placeholder/neo_roll_v3_32x32.png` was rebuilt with only f4 changed (QA and no-copy PASS).
    - Builder imports now prefer this checkout's builders over the main folder's copies, which is how the stale outline helper got in. A rebuild of run, swing, block and shield_walk gives byte-identical sheets.
  - **The user:** review the board and GIF. On approval both candidates are copied to `assets/r0_placeholder/` as `_v3` files. That finishes the A3+ motion pass (run, swing, block/parry, shield_walk, roll, sit). The C3 session wires the `_v3` sheets.
- **R1.5 Task A3+ — Neo run v4 "crouched run" (Claude Code, 2026-12-01, branch `art/neo-v3-motion-study`) — candidate, waiting for approval:**
  - **Why:** the user found the upright run "very off" in the actual game and asked for it rebuilt like the blocking sprites, where Neo kneels a bit.
    - Note: the main folder's game still plays `neo_run_32x32.png` (the v2 recolour). No v3 sheet is wired there yet; C3 owns that.
  - **Builder:** `art_raw/scripts/build_neo_run_v4_claude.py`.
  - **Output:** `art_raw/candidates/neo_run_v4_32x32.png` (192×96, 6×3, same grid as v2/v3).
  - **Previews:**
    - `art_raw/previews/neo_run_v4_crouch_vs_v3_8x.gif` (v3 and v4 side by side per direction);
    - `neo_run_v4_crouch_vs_v3_board_8x.png` (v3, v4, and the block guard for reference);
    - `neo_run_v4_crouch_meadow_1x_4x.png` (1× on the meadow next to the walk).
  - **Front and back views:**
    - the whole body runs 2 px lower, with a bob between 1 and 3 px low (heights 21–23; walk and idle are 24);
    - the head is the exact model block moved down;
    - the torso is foreshortened by 1 row (dropping the lower-chest row), as if he leans toward the camera;
    - the legs are short and bent at the knee;
    - kept from run v3: the pumping gloves, the cape lagging one frame, the lifted heel and the cape sway.
  - **Side view:**
    - the approved v2 side run at its own crouched 22 px height (no stretch), with v2's forward lean;
    - the approved Option 1 both-arm pump on top.
  - **Checks:**
    - the builder's verify step PASSES: bottom y 29, heights 21–23, the front/back head = the model block, the side head = the v2 run head;
    - `qa`: 16 colours, 0 off-palette, 0 semi-alpha;
    - `style_ref_check.py`: **PASS**.
  - **Timing:** unchanged (14 fps loop, footsteps on f0 and f3).
  - **The user:** review the GIF and board. On approval it replaces `assets/r0_placeholder/neo_run_v3_32x32.png` (same name, so C3's wiring doesn't change), with the v3 file backed up in `art_raw/backups/`.
- **R1.5 Task A3+ — Neo run v5, side view rebuilt as a crouched run (Claude Code, 2026-12-01, branch `art/neo-v3-motion-study`) — candidate, waiting for approval; supersedes the run v4 candidate:**
  - **Why:** the user found the side run "very off" in the game and asked for it rebuilt like the blocking sprites, where Neo kneels a bit. Run v4 had kept v2's side frames at their own height. v5 instead builds the side view from the model the way block v3 does.
  - **Builder:** `art_raw/scripts/build_neo_run_v5_claude.py` (reuses block v3's `walk_leg` and the model side torso).
  - **Output:** `art_raw/candidates/neo_run_v5_32x32.png` (192×96, 6×3, same grid as v2/v3).
  - **Previews:** `art_raw/previews/neo_run_v5_side_vs_v3_8x.gif`, `neo_run_v5_side_vs_v3_board_8x.png` (with the block guard for reference) and `neo_run_v5_side_meadow_4x.gif` (1× run and walk crossing a meadow, shown at 4×).
  - **Front and back rows:** the approved run v3 rows, pixel for pixel. Only the side was asked for, and the builder checks this.
  - **Side row (contact / down / up ×2):**
    - the model side torso sits 2 px low (1 px on the up frames) and leans 1 px forward;
    - the head is the exact model block (heights 22–23, like the block kneel at 22–23);
    - the legs bend like the block kneel: the leading leg plants on a level thigh and a bent knee while the trailing leg reaches back; on the down frames the free leg tucks under the body, and on the up frames the swing knee drives forward with its toe lifted while the other toe pushes off the ground;
    - both arms pump opposite the legs: the near fist goes out in front of the chest or back over the cape, and the far glove peeks out on the other side;
    - the cape hangs from the shoulders and streams back, lifting one frame after the body drops.
  - **Checks:**
    - the builder's verify step PASSES: front/back = run v3, side bottom y 29, side heights 22–23, head = model block;
    - `qa`: 16 colours, 0 off-palette, 0 semi-alpha;
    - `style_ref_check.py`: **PASS**.
  - **Timing:** unchanged (14 fps loop, footsteps on f0 and f3).
  - **The user:** review the GIFs and board. On approval it replaces `assets/r0_placeholder/neo_run_v3_32x32.png` (same name, so C3's wiring doesn't change), with the old file backed up in `art_raw/backups/`.
- **R1.5 Task A3+ — Neo run v8, the short v2 side run plus the arm swing (Claude Code, 2026-12-02, branch `art/neo-v3-motion-study`) — APPROVED (after revision 1) and installed as `assets/r0_placeholder/neo_run_v3_32x32.png`, the sheet the game's `run` plays; no JSON change. The plain-v2-side sheet is in `art_raw/backups/neo_run_v3_32x32_v2_side.png`:**
  - **Why:** the user pointed out that a body that leans and bends gets lower. Run v3–v7 stretched the side frames back up to full standing height while leaning, which only made Neo's body longer. v8 keeps the v2 side run exactly (22–23 px: legs, lean, cape, head) and adds only the v3 both-arm pump, drawn at v2's height.
    - f0/f5: the near elbow is thrown back with the glove up behind the shoulder; the far fist peeks out past the belly.
    - revision 1 (the user's arrow): on f0/f5 the back-swung glove now tucks up against the nape, right above the elbow, instead of sticking out over the cape 2 px further back.
    - f1/f4: the near glove hangs at the hip.
    - f2/f3: the near fist is out past the chest; the far glove peeks up behind the shoulder.
    - revision 1 (the user's arrow): on f0/f5 and f2/f3 the glove behind the shoulder moves 2 px in and 1 px up, tucked into the notch under the hair at the nape (it was sticking out over the cape).
  - **Builder:** `art_raw/scripts/build_neo_run_v8_claude.py`. **Output:** `art_raw/candidates/neo_run_v8_32x32.png` (front/back rows = run v3).
  - **Previews:** `art_raw/previews/neo_run_v8_side_board_8x.png`, `neo_run_v8_side_8x.gif`, `neo_run_v8_side_ingame_4x.gif` (v2 running right, v8 running left with `flip_h`, 1× at 108 px/s, shown at 4×).
  - **Checks:** verify PASSES (front/back = run v3; side heights, face side of the head and the boot rows = v2); `qa` 16 colours, 0 off-palette, 0 semi-alpha; `no_copy_check` PASS.
  - **The user:** review. On approval its side row replaces the side row of `assets/r0_placeholder/neo_run_v3_32x32.png` (no JSON change).
- **Neo run side view back to the short v2 run (Claude Code, 2026-12-02, branch `art/neo-v3-motion-study`):** in F5 the v7 side run "still feels wrong", so the user asked for "the old running side view ... the short one".
  - `assets/r0_placeholder/neo_run_v3_32x32.png` now holds the run v3 front and back rows with the **v2 side row** (22–23 px tall, from `neo_run_v2_32x32.png`), pixel for pixel. Same file, grid and frames, so the JSON wiring (14 fps, footsteps on 0 and 3) is unchanged.
  - The v7 sheet is kept in `art_raw/backups/neo_run_v3_32x32_v7_side.png`. The builders for v3–v7 are still in `art_raw/scripts/` if the side run is revisited.
  - Known trade-off: the side frames are about 2 px shorter than the front/back run frames, so turning between side and front/back while running shifts the head by about 2 px.
- **Neo run v7 wired into the game (Claude Code, 2026-12-02, branch `art/neo-v3-motion-study`):** the user asked to "apply the new sideview run animation sprite".
  - `data/neo_r0_animations.json`: `run` now plays `res://assets/r0_placeholder/neo_run_v3_32x32.png` (v3 front/back rows + the approved v7 side row) at 14 fps, looping, with `footstep` events on frames 0 and 3. The block is identical to the `run` block on `feat/neo-v2-c3-wiring`, so the two branches merge cleanly.
  - The old Option A sheet `assets/r0_placeholder/neo_run_32x32.png` (+ `.import`) is removed from the game; a copy is in `art_raw/backups/neo_run_32x32_option_a.png`. Nothing else referenced it.
  - Socket anchors: no change. The run uses only `walk_back_socket`, which is hidden in every direction.
  - Godot creates `neo_run_v3_32x32.png.import` on the next editor open or import pass; commit it then.
- **R1.5 Task A3+ — Neo run v7, the user's own fix on the run v3 side view (Claude Code, 2026-12-02, branch `art/neo-v3-motion-study`) — APPROVED (after revision 2) and installed as `assets/r0_placeholder/neo_run_v3_32x32.png` (same name, so C3's wiring is unchanged; the old sheet is in `art_raw/backups/neo_run_v3_32x32_pre_v7.png`); supersedes the v4–v6 candidates:**
  - **Why:** the user marked up a v3 side frame and asked for three edits: "push the head lil bit forward, remove that chest bump, then move the leg backwards a lil bit as well".
  - **Builder:** `art_raw/scripts/build_neo_run_v7_claude.py` (run v3's side recipe plus the three edits, applied to all 6 side frames).
  - **Output:** `art_raw/candidates/neo_run_v7_32x32.png` (192×96, 6×3, same grid). The front and back rows are run v3, pixel for pixel.
  - **What changed (side row only):**
    - the head block (hair top to chin) moves 1 px toward the run direction;
    - the scarf/chest row's white tip that jutted past the chest row below is trimmed flush;
    - on the split-feet frames (f0, f2, f3, f5) the trailing foot steps 1 px further back and the shin above it grows 1 px at its back edge so the leg stays joined; the passing frames f1/f4 are unchanged.
    - revision 1 (the user circled the legs: "move backwards"): the whole leg block, from the belt row under the tunic to the soles, sits 1 px further back under the body on all 6 side frames, so the head and chest lead the legs.
    - revision 2 (the user drew a straight line from under the chin to the front knee): the chest front follows that line, cutting about 0.7 px back per row from the scarf row to the belt; the forward fist on the arm-pump frames slides back to rest against the new chest front.
  - **Previews:** `art_raw/previews/neo_run_v7_side_board_8x.png` (v3 vs v7), `neo_run_v7_side_8x.gif` (in place at 14 fps), `neo_run_v7_side_ingame_4x.gif` (1× at 108 px/s, shown at 4×).
  - **Checks:** builder verify PASSES (front/back = run v3, bottom y 29, heights 24–25, side head = v3 head +1 px); `qa` 16 colours, 0 off-palette, 0 semi-alpha; `no_copy_check` PASS.
  - **Timing:** unchanged (14 fps loop, footsteps on f0 and f3).
  - **The user:** review. On approval it replaces `assets/r0_placeholder/neo_run_v3_32x32.png` (same name, so C3's wiring doesn't change), with the old file backed up in `art_raw/backups/`.
- **R1.5 Task A3+ — Neo run v6, side view redrawn as a plain running stride (Claude Code, 2026-12-02, branch `art/neo-v3-motion-study`) — candidate, waiting for approval; supersedes the v4/v5 candidates:**
  - **Why:** the user again found the side run "very off" in the game and asked for it rebuilt to feel more natural.
    - The v3 side (v2 frames sheared to full height) leaned so far, with such a big horizontal cape, that Neo looked like he was falling forward, and his legs were a small blur under it.
    - The v5 crouched side barely moved its legs, so at game speed it read as a stiff slide.
    - Note: the main folder's game still plays the old `neo_run_32x32.png`. No v3–v6 sheet is wired there yet; C3 owns that.
  - **Builder:** `art_raw/scripts/build_neo_run_v6_claude.py`.
  - **Output:** `art_raw/candidates/neo_run_v6_32x32.png` (192×96, 6×3, same grid). The front and back rows are the approved run v3 rows, pixel for pixel; the builder checks this.
  - **Previews:**
    - `art_raw/previews/neo_run_v6_side_8x.gif` (v3, v5 and v6 in place at 14 fps);
    - `neo_run_v6_side_board_8x.png`;
    - `neo_run_v6_side_ingame_4x.gif` (all three at 1× crossing a meadow at the real 108 px/s, the middle one running left with `flip_h`, shown at 4×).
  - **Side cycle:** an upright body leaning 1 px forward with the head leading, at the model's full height (24 px; 23 on the down frames, 25 on the push frames). The motion is in the legs and arms:
    - f0/f3 contact: the leading foot planted ahead and the trailing foot back on its toe, a 9 px split;
    - f1/f4 down: the body 1 px low, the planted leg bent under him and the other foot tucked up behind;
    - f2/f5 push: the body 1 px high, the back leg pushing off with its toe on the ground and the front knee driven forward with the foot lifted 2 px;
    - the far leg is drawn darker and 1 px shorter in its stride;
    - the arms swing opposite the legs: the near fist goes back over the cape or forward past the chest, and the far glove peeks out the other side;
    - the cape is a short flag about 5 px behind the back, hanging from the shoulders, with its tail flapping one frame late. No hair clumps.
  - **Checks:**
    - the builder's verify step PASSES: front/back = run v3, side bottom y 29, side heights 23–25, head = model block;
    - `qa`: 16 colours, 0 off-palette, 0 semi-alpha;
    - `style_ref_check.py`: **PASS**.
  - **Timing:** unchanged (14 fps loop, footsteps on f0 and f3).
  - **The user:** review the GIFs. On approval it replaces `assets/r0_placeholder/neo_run_v3_32x32.png` (same name, so C3's wiring doesn't change), with the old file backed up in `art_raw/backups/`.
- **C1–C3 (Claude Code, 2026-11-28): animation JSON v2, movement table, event-driven roll, Neo v2 idle/walk wired:**
  - **C1:** `SpriteSheetLoader` reads optional per-animation `durations` (per-frame multipliers, passed to `SpriteFrames.add_frame`) and `events` (`{"<frame>": ["flag", ...]}`, stored as `SpriteFrames` metadata). Read them with `frame_events()`, `has_events()` and `animation_length()` (which counts durations). Old JSON loads unchanged. `Player` fires each frame's flags once via `_fire_frame_events()` and the `animation_event(event, frame)` signal. New headless suite `tests/verify_anim_events.gd` (fixture `tests/fixtures/anim_events_sample.json`) is in the default `run_tests.sh` list.
  - **C2** (RT-MOV-02/03/04, decided 2026-11-28 and recorded in master plan 8B):
    - `_speed_for_state()` table: walk 72 kept; shield walk 43 (`shield_walk` 9 fps); stubs for charge, tool aim, wade and swim.
    - The 16 px roll is driven by its JSON events. Speed is a multiple of `roll_speed` 135: 110 → 135 → 180 → 180, then `ease` on frame 4. I-frames run on frames 1–3. The hand-over into walk/run is kept.
    - A head-on roll into a wall goes to the new `State.BOUNCE`: about 16 px back (19 measured), dust, a star mark and a 1.5 px shake, 0.25 s. Exports `roll_bounce_*`; it's off for the 64 px Neo. There's no thud sound yet (no audio system), but the `bounced` signal is the hook.
    - The 64 px Neo keeps the time-based roll, because its JSON has no events.
  - **C3:** `data/neo_r0_animations.json` uses `neo_idle_v2_32x32.png` (3f @ 20 fps, `durations` [1, 1.6, 1] = blink 80 + 50 ms, frame 0 flagged `hold`), the new `idle_fidget` (`neo_idle_fidget_v2_32x32.png`, 4f @ 4 fps) and `neo_walk_v2_32x32.png` (8 fps, `footstep` on frames 0 and 2).
    - `Player` holds the idle pose a random `idle_hold_min`–`idle_hold_max` (2.5–4 s) and plays the fidget every `idle_fidget_every` (3rd) hold.
    - Hurt and bounce freeze on the idle pose, so there are no blinks mid-hit.
    - **A3 sheets wired (2026-11-29, branch `feat/neo-v2-c3-wiring`):** run, swing, roll, block, parry, shield_walk, sit, sleep, sitin (`sit_transition`) and sleepin (`sleep_transition`) now point at their `*_v2_32x32.png` files. Grids match the JSON (`cols` × 3 rows; sleep/sleepin 1 row) and every opaque box is the same as Option A (feet y 29, sleep y 28, sit hop y 27), so `durations`, the roll `events` and `data/neo_r0_socket_anchors.json` (foot pivot (16, 30)) stay unchanged and valid. Block loops only frames 0–1 and parry plays 2–3, so the duplicate block frame 3 noted in the v3 motion study doesn't flash during a guard. No Option A sheet is used by the game now (only `tests/fixtures/anim_events_sample.json` still names one).
    - **A3+ v3 sheets wired (2026-12-01, same branch, after merging `art/neo-v3-motion-study`):** run, swing, roll, block, parry, shield_walk, sit and sitin now use the approved `*_v3_32x32.png` sheets; idle, idle_fidget, walk, sleep and sleepin stay v2. Grids match the JSON, and every frame's feet stay on y 29 (sit hop y 27), so `data/neo_r0_socket_anchors.json` is unchanged. Timings follow the motion-pass proposals:
      - run 14 fps, `footstep` on f0 and f3;
      - swing 25 fps with `durations` [1, 0.75, 0.75, 1.5, 2.5] = 40·30·30·60·100 ms (was an even 333 ms, now 260 ms); `hit_on` f1 and `hit_off` f4. The real hit window is still the anchors' `vfx_frame` gate (`ACTIVE_SWING_VFX_FRAMES`, sheet f1–f3), so `hit_off` sits on f4 to match it instead of the proposed f3; nothing listens to these two flags yet;
      - roll keeps 16 fps and its speed/i-frame events, landing f5 held 1.5×;
      - parry 12 fps with `durations` [1, 2] (83 + 167 ms); block still loops f0–1 at 3 fps;
      - shield_walk 8 fps (was 9) with `footstep` on f0 and f2; its speed stays 43 px/s (master plan 8B), so the feet may slide very slightly. Say if you want 38 px/s for exact stride sync.
      - Anchor notes from the motion pass, still open (anchors not moved): the down-view swing f0 blade crosses the face, the down-view guard shield covers the chin, and the parry shoves the shield only 1 px.
  - **Tests:** all 16 px suites pass:
    - `verify_anim_events` 14/14;
    - `verify_field` 75/75;
    - `verify_ui16` 17/17;
    - `verify_house16` 80/80;
    - `verify_vibe` 39/39 (adds the roll curve, i-frames, bounce, shield walk, v2 sheets, hold 2.5–4 s, blink 80 + 50 ms and fidget checks);
    - `verify_water` 24/24.

    One run flaked on the existing render-frame-based walk check, "walks at ~72 px/s" (39 px vs > 40). It passed on re-run, and the check is unrelated to these changes.
  - **The user:** test Option A Neo, weapons, the new 16 px overworld tiles & props in game (**F5** in `vibe_test.tscn`), and review Arthur's House + bidirectional door preview.
  - **The user:** walk into Arthur's house from the meadow and try the chest, shield walk, Arthur, the table chairs, the work stool and bed (hold E to sleep) and the crate; also the new roll feel and walking through tall grass. Say what feels off (sizes, prop spots, the bed sleep pose, the shield position, roll distance).
  - **Claude Code (for `vibe_test.tscn` / R2–R3 wiring):**
    - ~~Neo's run, block, parry, shield walk, sit and sleep sheets and the 16 px shield~~ (done 2026-11-27). ~~Arthur's house exterior, door and interior~~ (done 2026-11-27).
    - Wire the new environment props & downwards indicator arrow (`fences_gates_16x16.png`, `anim_fence_gate_open_4f.png`, `anim_oak/blossom/pine_tree_4f.png`, `anim_meadow/tall_grass_4f.png`, static `signpost_16x20.png`, `anim_indicator_arrow_down_4f.png` / `assets/ui/indicator_arrow_down_16px_4f.png`, `anim_lamppost_4f.png`, `anim_box_break_4f.png`, `anim_vase_break_4f.png`, `anim_chest_open_4f.png`, `rocks_set_16px.png`) using exact cell rects, FPS, and loop flags in `assets/tilesets/overworld_16px/manifest.json`.
    - Wire the 2 remaining Dawnhearth 16 px cottages (`cottage_steep_gable_16px.png`, `cottage_tall_peak_16px.png`) with the shared bidirectional door (`arthurs_house_door_16px.png`, Row 0 = inward `0→4`/`4→0`, Row 1 = outward `0→4`/`4→0`) using `assets/tilesets/buildings_16px/manifest.json`.
  - **Antigravity (next art packs at 16 px):** Arthur's House interior tileset & props, Ari (Whisp), Peapod, and cast NPCs (Arthur, Andres, Ira, Lazira) at 16 px (`reboot_plan.md` section 10).
  - **Claude Code (if requested):** the blend preview (a 320×180 / 240×135 view toggle, ambient life), and R2–R3 wiring once the art is approved.
  - Then R2 (port Neo, the Peapod, Ari, `Fx`, the HUD and dialogue box) and R3 (rebuild Arthur's House and the Blacksmith Yard at 16 px). Phase 2 continues after that.
- **Paused (64 px, kept for reference; re-issued at 16 px in R3):**
  - Wiring `dawnhearth_arthurs_cottage.png` and the remaining Blacksmith Yard art fixes into `blacksmith_yard.gd`, and the optional `neo_shield_walk_64x64.png`.
  - Dawnhearth Houses Order #2 (Villager Cottages A & B, Townhouse, General Store, Inn, Barn) and the `art_raw/rework_queue/` items.
  - Yard ideas: open the east gate into the forest once Region 1 exists; a T-junction tile for the road/clearing joint.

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

- **Art & Code track (`art/r1-5-remaining-polish`) — R1.5 Polish & Remaining Art Items (Promoted to `assets/` & `data/`):**
  - **Neo Hurt (`neo_hurt_v3_32x32.png`), Lift Overhead (`neo_lift_v3_32x32.png`), Camera Item Get (`neo_item_get_v3_32x32.png`), & Hit-Flash Shader:** Promoted to `assets/r0_placeholder/` and registered in `data/neo_r0_animations.json`; `resources/shaders/palette_flash.gdshader` wired into `scripts/player/player.gd` (`PALETTE_FLASH`, ~18 Hz pulse in `_physics_hurt()`, clean reset in `_exit_state(State.HURT)`, `hurt_<dir>` playback). Straight side-view capes verified (`no duck bulge`).
  - **Neo Socket Anchors & Shield-Walk Sync:** Promoted `data/neo_r0_socket_anchors.json` (`swing_down` f0 `[23, 21, 55°]`, `block_down` f0 `y=23`, `parry_down` f2 `[16, 24]`, `parry_right` f2 `[25, 20]`). Kept Neo's original default `up`-row back view untouched.
  - **Named Cast `<= 20` Colour Reductions:** Promoted Arthur (`18` cols, `assets/palette/arthur_slots.json`) and Andres (`18` cols, `assets/palette/andres_slots.json`) across `assets/style_guide/` and `assets/r0_placeholder/`. **Queen Lazira 16 px** & **`48×48` Character Portraits** deferred on hold (`art_raw/candidates/`).
  - **Overworld Terrain Polish & Canopy Crown Fade:** Promoted `assets/tilesets/overworld_16px/overworld_cobble_edges_v3_16px.png` (`128×32`, 16-corner bitmask `[NW=1, NE=2, SW=4, SE=8]`, wired into `scripts/levels/overworld_terrain.gd` as `SRC_COBBLE` and registered in `scripts/tools/map_maker/map_catalog.gd`) and smoothed inner cliff corners in `overworld_cliffs_v3_16px.png`. Added `fade_when_behind` (`60%` alpha fade) to `AtlasProp` (`scripts/components/atlas_prop.gd`) and enabled on `tree_*` in `MapBuilder._prop()`.
  - **Buildings Harmony:** Promoted `0` semi-alpha ground-plinth harmonized building tilesets into `assets/tilesets/buildings_16px/` (`0` off-palette colours, unchanged pixel dimensions).
