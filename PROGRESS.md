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
- Added complete **Arthur's Blacksmith House Interior Pack** into `assets/tilesets/`:
  - `arthurs_interior_tileset_32x32.png` (`384 × 256` — seamless honey-oak floorboards, 3-bay timber & plaster north walls with glowing window, cobblestone hearth pad, and complete dark-oak cutaway room borders + exit doorway jambs).
  - `arthurs_interior_props.png` (`384 × 256` — 14 props: Blacksmith Forge, Anvil, Quench Barrel, Weapon Rack, matched `48 × 56` Closed/Open Dawn-Star Equipment Chest, Neo's Bed, Blueprint & Lantern Table, 2 Stools, Bookshelf, Nightstand, Exit Doormat, Woven Rug).
- **Phase 1 Art Pack is now 100% COMPLETE** (all 25 production PNGs + `data/neo_socket_anchors.json` documented with exact rects/FPS in `docs/phase1_assets_manifest.md`).
- Backed up all local art-pipeline sources, scripts, and visual mockups in gitignored `art_raw/`.

## Current active file & exact next task
- **Code track (Claude Code) — Phase 1, step 1 (Core Autoloads):**
  - Create `scripts/autoload/game_state.gd` to track `has_sword`, `has_shield`, `hearts` and `sols`.
  - Create `scripts/autoload/scene_transition.gd`.
  - Register both as autoloads in `project.godot`.
  - Next after autoloads: build `scripts/tools/sprite_sheet_loader.gd` helper using `docs/phase1_assets_manifest.md`, wire `scenes/player/player.tscn` + `scripts/player/player.gd`, then `scenes/levels/arthurs_house.tscn` + `scenes/levels/blacksmith_yard.tscn` + `scenes/enemies/peapod.tscn`.

## Known bugs / pending tests
- No main scene is set yet, so pressing F5 asks you to pick one.
- `neo_swing_64x64.png` cells (3,0) and (2,2), and `peapod_spit_64x64.png` cell (2,2), have art touching the cell's left/right edge. Check in game for clipping at the swing's widest frame.
- Left-facing uses `flip_h` on the Right row, so socket anchors from `neo_socket_anchors.json` must be mirrored in code (`x -> 64 - x`, `rot_deg -> -rot_deg`).
