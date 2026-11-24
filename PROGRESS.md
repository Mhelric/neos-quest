# PROGRESS

## Completed in last session
- Initialized the Godot 4.7 project (`project.godot`, viewport, Nearest filter, 8 collision layers, input map, folder structure, `docs/`, `CLAUDE.md`).
- Imported complete **Phase 1 Neo Sprite, Weapon & VFX Pack** into `assets/sprites/characters/`, `assets/sprites/weapons/`, `assets/vfx/`, and `data/neo_socket_anchors.json`:
  - Neo 64×64 sheets: `neo_idle_64x64.png` (6f), `neo_walk_64x64.png` (8f), `neo_swing_64x64.png` (5f full-body), `neo_block_64x64.png` (2f), `neo_roll_64x64.png` (10f grounded).
  - Weapons & VFX: `sword_starlight_tier1.png`, `sword_sheathed_back.png`, `shield_winged_star.png`, `vfx_slash_arc.png`, `vfx_parry_ring.png`.
- Imported complete **Phase 1 Peapod Enemy Pack** into `assets/sprites/enemies/`:
  - `peapod_idle_64x64.png` (6f), `peapod_scuttle_64x64.png` (6f tripod gait), `peapod_spit_64x64.png` (5f 3-dir), `peapod_stunned_64x64.png` (6f orbiting stars), `pea_projectile_16x16.png` (normal + parried Starlight blue).
- Imported complete cohesive **Arthur's Yard Environment Pack** into `assets/tilesets/`:
  - `arthurs_yard_tileset_32x32.png` (`384 × 256` — seamless painterly meadow grass, transparent-edge feathery dirt path, complete 4-sided rooted cliff plateau, crystal-clear lotus pond, 4-frame animated water).
  - `arthurs_cottage.png` (`156 × 138` — true 45° top-down 3/4 roof depth, cobblestone doorstep, rooted base grass).
  - `arthurs_yard_props.png` (`448 × 320` — all 22 rooted yard props: Oak Tree, Pine Sapling, Stump, 4 intact+cut/broken slashable pairs, orthogonal fences, Signpost, Training Dummy, 3 mossy boulders, Wildflowers; exact AtlasTexture rects documented in `docs/phase1_assets_manifest.md`).
- Added complete hand-pixelled **Phase 1 HUD & UI Pack** into `assets/ui/`:
  - `hud_hearts_16x16.png` (Full / Half / Empty / Dawn Gold), `hud_energy_bar.png` (Prism Frame + Starlight Fill + Low-Energy Flash), `hud_sol_coin_16x16.png` (4f spinning Sol gem), `hud_item_slot_32x32.png` (Standard / Active / Tool frames), `hud_prompt_icons_16x16.png` (`[E]`, `(A)`, Ledge-Hop Arrow, `[!]`).
- Added `docs/phase1_assets_manifest.md` and backed up local art-pipeline sources/scripts/previews in gitignored `art_raw/`.

## Current active file & exact next task
- **Code track — Phase 1, step 1 (Core Autoloads):**
  - Create `scripts/autoload/game_state.gd` to track `has_sword`, `has_shield`, `hearts` and `sols`.
  - Create `scripts/autoload/scene_transition.gd`.
  - Register both as autoloads in `project.godot`.
  - Next after autoloads: build `scripts/tools/sprite_sheet_loader.gd` helper using `docs/phase1_assets_manifest.md` and wire `scenes/player/player.tscn` + `scripts/player/player.gd`.
- **Art track (final Phase 1 piece):**
  - **Arthur's House Interior Tileset (`32 × 32`) + Blacksmith Forge Props + Closed/Open Equipment Chest** (`assets/tilesets/arthurs_interior_tileset_32x32.png` & `arthurs_interior_props.png`).

## Known bugs / pending tests
- No main scene is set yet, so pressing F5 asks you to pick one.
- Open the project once in Godot 4.7 (or run headless import) after merging `feat/phase1-sprites-and-tileset` so Godot generates `.import` sidecar files for the new PNG assets.
