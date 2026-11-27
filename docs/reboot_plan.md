# Neo's Quest: Art Direction Reboot (16 px, Moonshire × Minish Cap)

Status: **R0 vibe test built, 2026-11-26** (branch `reboot/16px`). The 64 px demo is saved as the git tag `legacy-64px-demo`. The art direction is a **Moonshire × Minish Cap blend** (section 9), with **sprites drawn in Minish Cap style**. Current step: **Neo's sprite is being redone first** in Minish Cap style from his character sheet (section 11). Nothing else is drawn until he is approved.

> [!IMPORTANT]
> **Antigravity: read sections 10 and 11 before any art or level task.** Neo comes first. No new 64 px art. Every open 64 px order is paused.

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
2. **Chibi readability.** Neo is about **16–18 px wide × 22–24 px tall** in a **32×32** animation cell, drawn in Minish Cap style: the head is about half his height and big eyes carry the face (section 11). He reads by silhouette: hair, cape and the Starlight sword.
3. **One shared palette.** Pick 32–48 colours once and draw everything from them. Characters and props get outlines; terrain doesn't.
4. **Juice over detail.** Squash and stretch, hit-stop, knockback, particles, screen shake and light do the work that 64 px of detail used to do. Most of these already exist in `Fx` and `HitMaterials`.
5. **Quiet HUD.** Show only what matters, as small badges at the screen edge.

### New size standards

| Thing | Old | New |
|---|---|---|
| Tile | 32×32 | **16×16** |
| Hero and NPC cell | 64×64 | **32×32** (body about 16–18 × 22–24) |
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

**R0 as built (2026-11-26):**

- **Display:** `project.godot` is 320×180 with stretch mode `viewport`, `scale_mode = "integer"` and 2D pixel snapping. The main scene is `scenes/levels/vibe_test.tscn`.
- **Test area:** a 32×22-tile meadow (`scripts/levels/vibe_test.gd`) with a dirt road and clearing, a pond, a cliff plateau, trees, cuttable bushes and tall grass, and rocks that bounce the sword. Dirt and water use 16-variant corner matching.
- **Neo:** `scenes/player/player_r0.tscn` uses the same `Player` script with the 64 px numbers halved (walk 72, run 108, roll 135 px/s). `Player` now reads its art and anchor files from exports, so the 64 px scene is unchanged.
- **Placeholder art:** in `assets/r0_placeholder/`, drawn from code by `art_raw/scripts/build_r0_placeholders.py`. The tileset is built by `scripts/tools/build_r0_tileset.gd`.
- **Turned off:** the 64 px HUD and pause menu don't fit 320×180 yet, so the test area hides them. Esc does nothing there. Shield, enemies and drops are left out.
- **Camera:** smoothing stays on. While walking, Neo moves smoothly on screen with no back-and-forth wobble, and the world scrolls 1–2 px per frame.
- **Tests:** `tests/verify_vibe.gd` passes 19/19. `verify_player` and `verify_run` still pass for the 64 px Neo.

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

1. **Neo's size: a chibi in a 32×32 cell.** First set at about 16×20, then changed to 16–18 × 22–24 with Minish Cap proportions (decision 6). A chibi is the easiest size to get from Gemini without it looking clunky (see section 8).
2. **Game view: 320×180,** scaled by whole numbers.
3. **UI: pixel UI inside the 320×180 view** with a pixel font.
4. **Portraits: 48×48.**
5. **Style: Moonshire × Minish Cap blend** (section 9). The view size (320×180 or 240×135) is chosen after the blend preview.
6. **Sprites are drawn in Minish Cap style, starting with Neo** (section 11, added later on 2026-11-26). Neo is about 16–18 px wide × 22–24 px tall, with a big head and big eyes. His design comes from his character sheet (`art_raw/sources/neo_concept.jpg`), not from the earlier pixel sprites. The first 16 px drafts (16×20 and 16×22 v1–v4) were rejected.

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

## 9. Style blend: Moonshire × Minish Cap (2026-11-26)

Both games work at the same tile scale (16 px tiles), so they blend well. Moonshire gives restraint and readability. *The Legend of Zelda: The Minish Cap* gives a lush, lived-in world and characters with real expressions.

**The rule: Minish Cap for every sprite (characters, enemies, props, tiles); Moonshire for the HUD, the VFX and the calm overall mood.**

| Take from Minish Cap | Take from Moonshire |
|---|---|
| Sprite craft: big heads, big eyes, near-black outlines, clear 3-tone colours (section 11) | A calm overall mood: no neon, and the ground stays lower in contrast than the characters |
| Expressive faces: big eyes with whites, a small mouth for strong moods | Chunky white VFX, hit-stop, knockback, screen shake |
| Lush ground: patterned grass, flower clusters, tile variety so no field looks copy-pasted | Quiet HUD: small badges at the screen edge |
| Bouncy animation: squash and stretch on walk, roll and landing | Warm light around Neo in dark places |
| Ambient life: butterflies, birds, swaying grass, water sparkles, chimney smoke | Clean silhouettes that read at a glance |
| Round, characterful trees and houses with layered cliffs and depth | |

**Still open (decided after the blend preview, in game):**

- **View 320×180 vs 240×135.** 240×135 is closer to the GBA feel: everything looks bigger, and it scales ×8 at 1080p and ×16 at 4K. At 720p it runs at ×5 and shows a little more world at the edges. 320×180 shows more of each room.
- **World density.** The preview adds richer meadow tiles and ambient life to the vibe test, to see how much detail fits before it gets noisy.

Both games are **references only**. We match their scale, readability and mood. We never trace or copy their sprites, tiles, characters or UI.

## 10. Brief for Antigravity (read before any art or level task)

**What changed.** The game is moving from 64 px to 16 px art (sections 1–3). The 64 px demo is frozen at the git tag `legacy-64px-demo`. New work happens on the branch `reboot/16px`.

**Rules:**

1. **Work on the branch `reboot/16px`.** Check with `git branch --show-current` before you start. Don't commit reboot work to `main` or `art/dawnhearth-houses`.
2. **No new 64 px art.** Every open 64 px order is **paused**: Dawnhearth Houses Order #2 (`docs/art_requests_houses.md`), the Blacksmith Yard art (`docs/art_requests_yard.md`) and the rework queue (`art_raw/rework_queue/`). They will be re-issued at 16 px. The 64 px sheets stay in the repo as design references, not as assets to resize.
3. **Sizes and pipeline:** use the master plan, section 7.B (16 px chibi pipeline) and section 5 (viewport, cells, terrain corner sets). The size table is in section 3 above.
4. **Legacy docs:** `docs/phase1_assets_manifest.md`, `docs/phase2_assets_manifest.md` and `docs/hud_concepts.md` describe the 64 px demo. Use them for names, moods and designs, not for sizes.
5. **Placeholders:** `assets/r0_placeholder/` holds code-drawn stand-ins (`neo_*_32x32.png`, `overworld_16.png`, `props_16.png` + `props.json`, `sword_starlight_r0.png`, `vfx_slash_arc_32x32.png`, `vfx_parry_ring_24x24.png`). Final art can replace a file with the same name, grid and frame count, so it drops straight in. A new layout needs a matching JSON (`data/neo_r0_animations.json`, `data/neo_r0_socket_anchors.json`) and a note in `PROGRESS.md`.
6. **Code stays with Claude Code** (see the master plan's routing table). If an asset needs a code or scene change, write it in `PROGRESS.md` under "Next up".
7. **Hand-off:** update `PROGRESS.md` at the end of every task. The user approves each asset in game.

**R1 tasks for Antigravity, in this order.** Each step waits for the user's approval of the one before it.

1. **Neo, in Minish Cap style.** Follow section 11 exactly. This is the only task until the user approves Neo's idle and walk in game.
2. **Neo's other sheets:** swing, roll, block, sit and sleep (section 11, step 4).
3. **Palette:** rebuilt from Neo's approved colours (section 11), delivered as a swatch PNG plus a `.hex` list in `assets/palette/`.
4. **Size line-up:** Ari, a Peapod, Arthur and a door next to the approved Neo, on a 16 px grid.
5. **Meadow tile sample:** grass with pattern variants, a dirt corner set, a water corner set and a cliff, in the same layout as `assets/r0_placeholder/overworld_16.png`, so it drops into the vibe test.
6. **Mood board:** references only, kept in `art_raw/` (git-ignored).

## 11. Neo's sprite: Minish Cap style (2026-11-26)

The first 16 px Neo drafts (16×20, then 16×22 v1–v4) were rejected. They read as a detailed drawing shrunk down, not as a Minish Cap sprite. Neo is redone first. Nothing else (other characters, tiles, the mood board) starts until the user approves his idle and walk in game.

**Design source:** `art_raw/sources/neo_concept.jpg`, his character sheet, is the **only** design reference. Don't start from the R0 placeholder, the 64 px sheets or the earlier 16 px drafts. *The Legend of Zelda: The Minish Cap* is the **style** reference: how the sprite is drawn, never what it looks like. Don't copy any Minish Cap character (no pointed ears, no cap).

**What to keep from the character sheet, most important first.** At this size, items 1–5 must read. Item 6 can be 1–2 pixels each, or merge.

1. Messy, shaggy ice-blue hair with bangs falling over the forehead. This is his silhouette.
2. Big light-blue eyes.
3. A dark navy scarf wrapped round the neck, with a small gold pin on his right collar.
4. Silver shoulder plates and a silver chestplate over a dark navy tunic, with one brown strap across the chest.
5. A long, tattered navy cape: seen at his sides from the front, and filling the back view.
6. A brown belt, dark olive-brown trousers, silver knee guards, brown boots and dark gloves.

The sword and shield are **not** drawn into the body. They come from the weapon sockets.

**Minish Cap sprite rules (what makes it look right):**

- **Size:** about 16–18 px wide × 22–24 px tall inside the 32×32 cell. Centre the body on x = 16 with the bottom outline on y = 29; the feet pivot is (16, 30).
- **Proportions:** the head, hair included, is about **half** his height (11–13 px). The torso is about 6 px and the legs 3–4 px. Arms are short stubs with 2 px hands. Feet are two small boots with a 1 px gap.
- **Eyes:** two big eyes, each about 2 px wide × 3 px tall (a dark pupil and a white highlight), set wide apart and low on the face, just under the bangs. The eyes are the face. Add a 1–2 px mouth only for strong expressions.
- **Outline:** 1 px **near-black** around the whole silhouette. Lines inside the sprite (hair against face, armour against tunic) use the darkest tone of that material, not the outline colour.
- **Colour:** 3 tones per material (highlight, base, shadow), clear and fairly saturated, with light from the top-left. Use about 12–16 colours for the whole sprite. No dithering, gradients or single stray pixels.
- **Simplify:** one shape per part. Hair is a few big clumps with 1 px highlights, not strands. Armour is a light grey block with one highlight, not plates and rivets.
- **No shadow in the sheet.** The game draws Neo's ground shadow.
- **Checks:**
  - At true size (1×) next to the R0 meadow, you can see the blue hair, the eyes and the navy cape.
  - Filled solid black, the hair shape alone still says "Neo".

**Palette:** the draft 44-colour palette in `assets/palette/` is set aside. Neo's approved colours start the new palette, which is clearer and brighter, as in Minish Cap. The ground stays a little calmer than the characters so they stand out.

**Steps (Neo only):**

1. **Gemini (the user):** attach `neo_concept.jpg` and use the Neo prompt in master plan section 7.B. Save the chosen result as `art_raw/sources/neo_minish_gemini.png`.
2. **Antigravity, model sheet:** shrink the Gemini result into three 32×32 cells (front, back, right side) and clean it by hand to the rules above. Deliver:
   - `assets/style_guide/neo_model_32x32.png` (96×32);
   - a 4× preview, plus a 1× shot on the R0 meadow, in `art_raw/previews/`.

   **Stop for the user's approval.**
3. **Antigravity, idle and walk:** animate by moving pixels from the approved model. Idle is 4 frames (a 1 px breathing bob, the cape stirring). Walk is 4 frames (a bouncy step with a 1 px rise on the passing frames, arms swinging, the cape trailing). Both use 3 rows (down, up, right). They replace `assets/r0_placeholder/neo_idle_32x32.png` and `neo_walk_32x32.png`, with the same grid. **Stop for the user's approval in game.**
4. **After approval:** swing (5 frames), roll (6 frames), then block, sit and sleep, the same way.
