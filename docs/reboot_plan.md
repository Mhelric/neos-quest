# Neo's Quest: Art Direction Reboot (16 px, Moonshire-inspired)

Status: **proposal, 2026-11-26**, with the section 7 decisions made. No code or art has changed yet. Next step: the R0 vibe test.

## 1. Why

The 64×64 demo works, but it feels heavy. These are the main reasons:

- **Too much detail per character.** Neo is about 50 art px tall, drawn at 3× on a 1920×1080 canvas, so he is roughly 150–190 screen px tall. Zelda-likes read best when the hero is a small, simple shape that the eye fills in.
- **Mixed pixel sizes.** The game renders at 1920×1080 with `canvas_items` stretch and a zoomed camera. Sprites can sit between pixels, and rotated swords, scaled VFX and hi-res UI text don't share one pixel grid. That breaks the "everything is one picture" feel.
- **Hero vs. world ratio.** Neo is about 1.7 tiles tall. In Moonshire the hero is about 1 tile tall, so the world feels big and the hero feels nimble.

## 2. Reference: Moonshire (Challacade)

Measured from the Steam screenshots (store.steampowered.com/app/2542170):

| | Neo's Quest now | Moonshire (measured) |
|---|---|---|
| Screen px per art px at 1080p | 3 (2.5 with the zoom change on this branch) | about 7.5 |
| Game view | 640×360 world px | about 256×144 |
| Tile | 32 px | 16 px |
| Hero | ~50 px tall in a 64×64 cell | ~13×16 px |
| Tiles visible | 20×11 | 16×9 |

What makes it look the way it does:

- **Chibi heroes:** a hood or hair shape, two dot eyes, no drawn face. They are recognised by silhouette and one strong colour (red hood, blue hood).
- **Soft, muted palette:** sage greens, dusty blues, warm sand and soft pinks. Characters and props have dark outlines. Ground tiles don't; they use soft shading and a lighter rim on cliff and water edges.
- **Oversized held weapons:** the spear, staff and sword are separate sprites that poke well past the body. Our weapon-socket system already does this.
- **Chunky VFX:** big white smoke puffs, swirl rings and short speed lines, all on the same pixel grid.
- **Minimal HUD:** two round badges in the top-left corner (hearts shown as a number, and an item count). Nothing else on screen.
- **Lighting:** dark caves lit by a warm radial light around the hero.
- **Scale ladder:** small enemies are about hero-sized. Bosses and big creatures are about 2× the hero.

We use it as a **reference for scale, readability and mood only**. We don't trace or copy its art, characters or UI.

## 3. Target look (pillars)

1. **One pixel grid.** The whole game renders at **320×180** and is scaled up by whole numbers: ×4 at 720p, ×6 at 1080p, ×8 at 1440p and ×12 at 4K. Sprites, VFX, UI and text all share one pixel size.
2. **Chibi readability.** Neo is about **16 px wide × 20 px tall** (two heads tall) in a **32×32** animation cell. His face is eyes only. He reads by silhouette: hair, cape and the Starlight sword.
3. **One shared palette.** Pick 32–48 colours once and draw everything from them. Characters and props get outlines; terrain doesn't.
4. **Juice over detail.** Squash and stretch, hit-stop, knockback, particles, screen shake and light do the work that 64 px of detail used to do. Most of these already exist in `Fx` and `HitMaterials`.
5. **Quiet HUD.** Show only what matters, as small badges at the screen edge.

### New size standards

| Thing | Old | New |
|---|---|---|
| Tile | 32×32 | **16×16** |
| Hero and NPC cell | 64×64 | **32×32** (body about 16×20) |
| Small enemy cell | 64×64 | **32×32** or 16×16 |
| Mini-boss cell | 96×96 | **48×48** |
| Boss cell | 128×128 | **64×64** (or larger, as a one-off) |
| Portrait | 64×64 | **48×48** (decision 3) |
| Game view | 1920×1080 canvas, camera zoom 3 | **320×180**, camera zoom 1 |

## 4. Godot changes

- **`project.godot`:**
  - `viewport_width/height` = 320×180, with the window override at 1280×720.
  - `stretch/mode = "viewport"`, `stretch/aspect = "expand"` (wider phones see more to the sides) and `stretch/scale_mode = "integer"`.
  - Turn on `rendering/2d/snap/snap_2d_transforms_to_pixel` and `snap_2d_vertices_to_pixel`.
- **Camera:** zoom 1 and keep the smoothing. Known risk: in a 320×180 viewport, slow camera moves can step 1 px at a time and look jittery. Phase R0 tests this. If it looks bad, the standard fix is to render the world one pixel larger in a `SubViewport` and shift it by the sub-pixel remainder.
- **Tuning values about halve,** because the world is half as many pixels: `move_speed` 140 → ~70, `roll_speed` 260 → ~130, the Peapod's `aggro_range` 190 → ~95, and so on. Retune them by feel afterwards.
- **UI moves into the 320×180 world** with a pixel font. The HUD, dialogue box, pause menu and prompts are re-laid out. Their logic stays the same.
- **Docs:** update `CLAUDE.md` (engine settings, cell sizes, camera), the master plan's sections 5 and 7, and the asset manifests.

## 5. What we keep (salvage audit)

Nothing is lost: the current state is tagged in git (see R0), and the 64 px art stays as concept reference.

**Kept as is.** These have no scale dependence:

- **Autoloads:** `GameState` (health, Sols, energy, flags, save dict), `SceneTransition` and `Settings`.
- **Dialogue data and logic:** `DialogueBook` and every JSON file under `data/dialogue/`, `data/drop_tables.json` and `data/hit_materials.json`.
- **Components:** `DoorTrigger`, `Breakable`, `Pickup`, `Seat`, `Signpost`, `EquipmentChest`, `HitSurface`, `HitMaterials`, `WeaponData`, `PixelDissolve`, `ShadowTexture`, `AriIntroEvent` and the `Level` base.
- **`SpriteSheetLoader`:** it already reads `cell_size` from JSON, so new sheets only need new JSON values.
- **Project rules:** collision layers, the input map, the hit/interact/dialogue conventions and the test harness.
- **Story and design:** the story bible, the master plan's design sections, the races, the cast and the dialogue.

**Kept, numbers retuned.** The logic survives; sizes, speeds, ranges and offsets change:

- **`player.gd`:** the whole state machine is kept: combo, parry, roll, run and dash, sit and sleep, recoil. It needs new speeds, hitbox shapes and a new `neo_socket_anchors.json` for the new sheets.
- **`peapod.gd` and `pea_projectile.gd`:** the AI is kept; ranges, speeds and muzzle points change.
- **`ari.gd`:** follow offsets, bob and light radius.
- **`fx.gd`, `fire_effect.gd` and `atlas_prop.gd`:** particle sizes, shake strength and atlas regions.
- **`hud.gd`, `dialogue.gd` and `pause_menu.gd`:** layout is redone at 320×180; behaviour is kept.
- **`tests/verify_*.gd`:** distances and speed thresholds.

**Redone:**

- **All production art:** Neo's 9 sheets, the Peapod, Ari, the 4 cast packs, tilesets, props, the cottage, HUD art, portraits and VFX. The designs carry over: Neo's look, Ari's Whisp form and the 4-legged Peapod are redrawn small, not reinvented.
- **Level layouts:** `arthurs_house.gd`, `blacksmith_yard.gd`, `dev_sandbox.gd` and `build_yard_tileset.gd`, rebuilt on 16 px tiles. The room ideas and layouts carry over.

Rough estimate: **about 75% of the code survives** (most of it untouched or with only numbers changed). The 64 px **art does not carry over as assets**, only as designs.

## 6. Roadmap

**R0: Vibe test.** This is the go/no-go step: nothing is deleted before you've seen it.

1. Commit the pending work on `art/dawnhearth-houses`. Tag it `legacy-64px-demo`, then branch `reboot/16px` from it.
2. Switch to the display settings in section 4.
3. Add placeholder art: a 16 px grass, dirt, water and cliff tile set, one tree, one bush and a simple 32×32 Neo (walk, roll, swing).
4. Build one 20×11-tile test screen. Neo walks, rolls and swings with retuned speeds. Check camera jitter.
5. **You play it and decide:** go on, adjust the scale, or stay at 64 px.

**R1: Style guide** (Antigravity and you):

- Choose the palette, outline rules and a Neo model sheet at the new size (front, back and side, plus a size line-up with Ari, a Peapod, Arthur and a door).
- Set the tile style rules.
- Make a mood board from references (references only).
- AI image tools are weak at 16–32 px. Expect hand-cleaning on every sprite. Downscaling the 64 px art is a starting sketch at best.

**R2: Port the core:**

- New Neo sheets and anchors, retuned `Player`, the Peapod and pea, and Ari.
- `Fx` and hit-material retune.
- New HUD and dialogue box with the pixel font.
- Update the test suites until every one passes.

**R3: Rebuild the Phase 1 slice:**

- Arthur's House and the Blacksmith Yard on 16 px tiles, with the chest, cottage, props and the Ari intro.
- Update `CLAUDE.md`, the master plan, the manifests and `PROGRESS.md`.

**Then Phase 2 continues as planned:** ledge hop, swimming, the Vine Shrine, the Vine-Hookshot and the Mother Peapod.

## 7. Decisions (2026-11-26)

1. **Neo's size: about 16×20 chibi (two heads tall) in a 32×32 cell.** It's the easiest of the three sizes to get from Gemini without it looking clunky (see section 8).
2. **Game view: 320×180,** scaled by whole numbers.
3. **UI: pixel UI inside the 320×180 view** with a pixel font.
4. **Portraits: 48×48.**

## 8. Making sprites with Gemini at this size

Gemini doesn't draw true pixel art. It paints a large picture that looks pixel-styled, with an uneven grid and stray colours. So the job is to generate big, shrink it, then clean it up. The chibi size works best for that:

- **Identity lives in the head.** At two heads tall, the head is about half the sprite. Hair, hood, ears, horns or a hat survive the shrink, and that's what tells the 13 races and the cast apart. Gemini is also good at chibi characters.
- **Short legs are easy to animate.** Clunky AI animation mostly comes from long limbs changing shape from frame to frame. Stubby legs only need a 2–4 frame step and bob. ALttP-like proportions (16×24) have thin 1 px limbs that break when shrunk.
- **The Moonshire-tiny size (14×16) loses too much.** A shrunk Gemini image turns to mush, and the result is nearly a full hand redraw.

**Workflow:**

1. **Generate:** ask Gemini for one model sheet per character showing front, back and side. Ask for chibi, two heads tall, flat colours, a thick dark outline, a plain background and no gradients.
2. **Shrink:** scale it to about 20 px tall, then snap the colours to the project palette with a script.
3. **Clean by hand:** a 1 px outline, 1–2 px eyes, and no stray pixels.
4. **Animate from the cleaned idle frame** by moving pixels, not by asking Gemini for every frame. At this size that's a few pixels per frame, and every frame stays consistent.

**Distinctness check:** fill each sprite solid black. If you can still tell who it is from the silhouette, plus one or two signature colours, it works.
