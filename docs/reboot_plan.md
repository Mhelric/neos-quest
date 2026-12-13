# Neo's Quest: Art & Feel Reboot — 16 px, *Minish Cap* sprites × *Moonstone Island* structure

Status (2026-11-28):

- **R0, the vibe test, is built.** The 64 px demo is saved as the git tag `legacy-64px-demo`, and reboot work happens on `reboot/16px`.
- **R1, the first art packs, is built.** That covers Option A Neo (18×24) and his 9 sheets, Ari, the Peapods, Arthur, Ira and Andres, the meadow, house, interior and village packs, and the 45→50-colour palette.
- **This rewrite (R1.5) sets the target style.** It's based on measurements of the two reference games, extracted locally with REA and summarised in sections 2 and 12–14. It defines what "perfect" means for Neo and the overworld.
- **Next: a polish pass, Neo first, then one perfect overworld screen** (section 6, R1.5).

> [!IMPORTANT]
> **Antigravity: read sections 10 (your brief) and 11 (Neo's sprite spec) before any art or level task.** Sections 12–14 hold the sprite-structure, movement and overworld rules every asset must follow.
>
> **Nothing in this file overrides an approved asset by itself.**
> - Every "v2" change to something the user already approved (Option A Neo, the meadow pack and so on) is a **polish proposal**. Show before/after previews and get the user's OK before replacing files.
> - Items marked **(ask)** are open decisions. Bring options to the user; don't pick one yourself.

> [!CAUTION]
> *The Legend of Zelda: The Minish Cap* (Nintendo/Capcom) and *Moonstone Island* (Studio Supersoft) are **style and structure references only**. We measured them to learn sizes, colour budgets, frame timing and how the art is put together.
> - **A small curated pack** for side-by-side study lives in the git-ignored `art_raw/style_refs/`. Its README says what each file teaches.
> - Agents may **look at** it to compare proportions, shading and timing. They must never trace, copy pixels, sample colours, copy poses frame by frame, or ship or commit any of it.
> - Every new sprite must pass `python art_raw/scripts/style_ref_check.py <png>` (the no-copy check).

---

## 0. The idea in one page

**What Neo's Quest should feel like:** a bright, hand-crafted handheld Zelda-like.

- **The world feels big and Neo feels small and nimble.** You read every screen at a glance.
- **The ground is calm and soft.** Characters, enemies and objects pop off it.
- **Every screen has something to poke at:** a bush that drops Sols, a crack in a rock, a ledge that's a shortcut, a chest you can see but not reach yet.
- **Movement is snappy.** Neo reaches full speed in a tenth of a second, the roll bursts and stops dead, and pushing into a ledge hops him down.

**Where each idea comes from:**

| Borrow from | What we take | Why |
|---|---|---|
| ***The Minish Cap*** | How **sprites** are drawn and animated: chibi proportions, one small palette per character, near-black outline with lit-edge "sel-out", uneven frame timing, idle = still + blink | It is the gold standard for 16 px character sprites that still show emotion |
| ***Moonstone Island*** | How the **art is structured and produced**: outline-free ground, one fixed atlas layout reused for every biome and season, animated tiles from a data table, a separate shadow object, origin-at-feet frames, 4-frame walks at 10 fps, paper-doll recolouring for crowds | It is a modern indie game built by a small team for exactly this kind of pipeline (and it ships 16 px tiles at a 640×400 view) |
| ***Moonshire*** (Challacade) | The calm **mood**, the quiet HUD, chunky white VFX, warm light around the hero in the dark | Unchanged from the first reboot plan |

**What makes it ours:**

- Neo's ice-blue hair, tattered navy cape and silver plates.
- The Starlight sword on weapon sockets.
- Ari's glow.
- The 13 races.
- The Florakin and Peapod flora theme.
- The story-state world (the blight spreading and being cleared).

---

## 1. Why the reboot happened (short)

The 64 px demo worked but felt heavy:

- Neo was about 50 art px tall, drawn at 3×.
- Pixels were mixed in size: a `canvas_items` stretch plus camera zoom, rotated swords and hi-res UI.
- Neo stood about 1.7 tiles tall.

The fix is **one 320×180 pixel grid** scaled by whole numbers, **16 px tiles** and a **chibi Neo of 18×24 in a 32×32 cell**. At that size Neo takes up the same share of the screen height as Link does on the GBA (section 2).

---

## 2. References — what we measured

All numbers come from the local REA extractions:

- **TMC:** `tmc_art/`, from the decompiled ROM.
- **Moonstone:** `moonstone_art/`, from the shipped `data.json` and atlases.

Neo's numbers are from `assets/style_guide/neo_model_32x32.png` and `data/neo_r0_animations.json`.

### 2.1 Hero sprite

| | *Minish Cap* Link (sprite 1, 239 frames) | *Moonstone* player (4-layer composite) | **Neo Option A (now)** |
|---|---|---|---|
| Body size | **17–18 × 22 px** (median); actions reach 23×25 | about 22 × 28 px, plus a drawn foot shadow | **18 × 24 px** |
| Frame / cell | OAM pieces on one shared canvas | **48×48** (tools 48×63/64); origin (0.5, 0.9) = at the feet | **32×32**; feet pivot (16, 30) |
| Head share | about half the height | head + hair ≈ 2/3 (head layer 16×18, hair 22×16) | about half (11–13 px) |
| Colours | **15 + transparent for all 239 frames** (one GBA palette) | 19–20 per frame (4 layers), 29 with a tool | 16 |
| Outline | **pure black**, on about 73 % of edge pixels; the rest are coloured "sel-out" edges (hair, cap, boots) | dark violet **(24, 20, 37)** all round | **#1b1926** (27, 25, 38) all round |
| Walk | about 10-frame loops at about 50 ms per frame | **4 frames @ 10 fps**; 1 px head bob; feet planted | **4 frames @ 8 fps**; 1 px rise on passing frames |
| Idle | **one pose held about 4.25 s, then a 2-frame blink** (80 / 50 ms) | legs and torso 1 still frame; the head blinks on a code timer | 4 frames @ 4 fps breathing bob |
| Actions | 3–13 frames with **uneven holds**, e.g. 50·30·30·50·60·100 ms | 7 frames @ 12 fps (axe), even timing | even fps (swing 5f @ 15, roll 6f @ 16) |
| Directions | 4 (mirrored side) | 4 drawn | 3 rows + `flip_h` |
| Shadow | separate shadow sprite | separate `playerShadow` object | drawn by the game (`ShadowTexture`) |

**Hero vs. screen:**

- Link is 22 px on a 160 px screen, **13.8 %** of its height.
- Neo is 24 px on 180, **13.3 %**. At 240×135 he would be 17.8 %.
- The Moonstone player is 28 on 400, 7 %.

**So the 320×180 view already gives the *Minish Cap* hero-to-screen ratio,** and shows more width (20 tiles instead of 15).

### 2.2 Tiles

| | *Minish Cap* (Hyrule Field, Minish Woods, Town, Deepwood, Castor Wilds) | *Moonstone* islands (Earth/Water), mine, home, dungeon | **Neo meadow (`overworld_meadow_16.png`)** |
|---|---|---|---|
| Tile | 16×16 metatile = four 8×8 tiles, with flips | 16×16 | 16×16 |
| Colours per tile | median **5–7**, 90th percentile 10–12 | median **3–7**, 90th percentile 6–11 (water up to 49 with foam) | median 5, 90th percentile 8 ✔ |
| Colours per area | 89–128 (8 BG palettes × 16) | 30–62 per interior or dungeon set; 260–390 per island set (4 seasons of detail) | 25 (meadow) |
| Darkest ground colour | black appears (edges of cliffs, walls and objects) | **no black on ground**: the darkest earth colour is (95, 84, 83) | near-black on about 1.9 % of pixels (the cliff box outline) |
| Layers | bottom (ground) + **top** (canopies, roof edges, rails over Link) | ground + overlay tilemaps; trees and props are objects | Ground TileMapLayer + props |
| Atlas layout | per area | **one 100×32 layout shared by all 25 biome × season sets** | per pack |
| Animated tiles | per-tileset animation data | **`animatedTiles.json`** (start, end, block width) | per-strip PNGs |

### 2.3 Movement

The full table is in `docs/reference_techniques_tmc_moonstone.md` section 1.1. The headline numbers:

| | *Minish Cap* | *Moonstone* | **Neo now** |
|---|---|---|---|
| Walk | 75 px/s (4.7 tiles/s) | 100 px/s (6.25 tiles/s) | **72 px/s (4.5 tiles/s)** |
| Time to top speed | instant | 0.1 s (accel 1000) | 0.1 s (accel 720) |
| Stop | instant | 0.1 s (decel 1000) | about 0.08 s (friction 900) |
| Roll | 120 → 180 px/s, then stops dead | — | 135 px/s, ends at 35 % |
| Shield / aim walk | 45 px/s (60 %) | — | 30 px/s |
| Swim | 45 px/s, stroke burst 90 | — | not built |
| Walk stride per cycle | 75 × 0.5 s ≈ **37 px** | 100 × 0.4 s = **40 px** | 72 × 0.5 s = **36 px** ✔ |

---

## 3. Target look (pillars)

1. **One pixel grid.** 320×180, scaled ×4 (720p), ×6 (1080p), ×8 (1440p) or ×12 (4K). Sprites, VFX, UI and text all share it. Nothing rotates or scales off the grid. Rotated swords use pre-drawn angles.
2. **Chibi readability, *Minish Cap* craft.** Characters are about 18×24, with the head about half their height and big eyes. Each character reads by silhouette plus one signature colour (section 11).
3. **Characters pop, ground recedes.**
   - Characters, enemies and props: a near-black outline, saturated 3-tone colours, light from the top-left.
   - Ground: **no outline**, 3–6 colours per tile, lower contrast and saturation than the characters (section 14).
4. **Small palettes, one master palette.**
   - Each character uses **at most 20 colours** (decision 8), ordered in fixed slots so a shader can swap them (hurt flash, poison and so on).
   - Every colour comes from the master palette in `assets/palette/`.
5. **Timing over frame count.** Few frames with uneven holds (anticipation fast, impact held, follow-through long) beat many evenly timed frames (section 12).
6. **Juice over detail.** Squash and stretch, hit-stop, knockback, screen shake, particles and light do the work detail used to do.
7. **Quiet HUD.** Small badges at the edge (Moonshire).
8. **Every screen invites poking** (section 14.4).

### Size standards

| Thing | Cell | Body / footprint |
|---|---|---|
| Tile | 16×16 | — |
| Neo, human NPCs | 32×32, feet pivot (16, 30) | Neo 18×24; adults 19–20 × 24–28 |
| Small enemy | 32×32 or 16×16 | about hero-sized or smaller |
| Companion (Ari) | 24×24 | 20×15 |
| Mini-boss | 48×48 | — |
| Boss | 64×64 or a one-off | about 2× the hero or larger |
| Portrait | 48×48 | — |
| Trees | 32×48 to 48×64 objects (crown on the canopy layer) | trunk footprint 1–2 tiles |
| Houses | multiples of 16 | door 20×28 (as built) |
| Game view | **320×180**, camera zoom 1 | 20 × 11.25 tiles |

---

## 4. Godot setup (done in R0, kept)

- **`project.godot`:**
  - The viewport is 320×180 with the window override at 1280×720.
  - `stretch/mode = "viewport"`, `aspect = "expand"`, `scale_mode = "integer"`.
  - 2D transform and vertex snapping are on.
- **Camera:** zoom 1 with smoothing. If slow pans jitter, render the world one pixel larger in a `SubViewport` and shift it by the sub-pixel remainder.
- **UI:** the HUD, dialogue box and pause menu are re-laid out inside 320×180 with the pixel font (R2).
- **Sprites:** `SpriteSheetLoader` reads `cell_size`, `cols`, `fps`, `loop` and `frames` from JSON. R1.5 proposes per-frame durations and per-frame flags (section 12.4).

---

## 5. What we keep from the 64 px demo

- **Code (about 75 % survives):**
  - autoloads; dialogue data and logic;
  - components (`DoorTrigger`, `Breakable`, `Pickup`, `Seat`, `Signpost`, `EquipmentChest`, `HitSurface`, `HitMaterials`, `WeaponData`, `PixelDissolve`, `ShadowTexture`, the `Level` base);
  - `SpriteSheetLoader`, collision layers, the input map, the test harness;
  - the whole `Player` state machine.

  Speeds, ranges, hitboxes and anchors are retuned, not rewritten.
- **Story and design:** the story bible, the master plan, races, cast and dialogue.
- **The 64 px art is kept as design reference only**, at the tag `legacy-64px-demo`. Never resize it into assets.

---

## 6. Roadmap

**R0, vibe test: done (2026-11-26).**

- 320×180 integer display.
- The `vibe_test.tscn` meadow.
- `player_r0.tscn` (walk 72, run 108, roll 135 px/s).
- Code-drawn placeholders, then Antigravity's art.
- Tests: `verify_vibe` and others, run with `bash tests/run_tests.sh`.

**R1, first 16 px art: done (2026-11-26 → 27).**

- Option A Neo with 9 sheets, the Starlight sword and the shield.
- Ari Option B, the Peapod with 4 variants, Arthur, Ira and Andres.
- The meadow, overworld, house, interior and village packs.
- The 50-colour master palette.
- Arthur's house wired in game.

The details are in `PROGRESS.md`.

**R1.5, style v2 polish (NEW, this rewrite): Neo first, then one perfect screen.** Each step waits for the user's approval.

1. **Neo v2 model sheet.**
   - A polish pass on Option A to section 11.4 (same grid, same size, same pivot).
   - Deliver before/after at 8× and 1× on the meadow.
   - **Decided (2026-11-28): use the v2 Neo** rather than keep Option A as is. Antigravity's `assets/style_guide/neo_model_v2_32x32.png` (A1) is approved as the new Neo model.
2. **Neo v2 idle and walk.**
   - Idle becomes hold + blink (section 12.3).
   - Walk stays 4 frames at 8 fps, with the v2 colours and silhouette.
   - Then re-apply the v2 colours to the other 7 sheets. That is mostly a palette remap, because the slots are fixed (section 11.3).
3. **One perfect overworld screen.**
   - A single 20×11 screen in `vibe_test`, built to section 14: grass variants, an outline-free cliff with cast shadow, a canopy layer, ambient life and a hidden secret.
   - It becomes the benchmark every region is checked against.
4. **Roll the rules out** to the existing packs (meadow, village, buildings), only where the user agrees a change is worth it.

**R2, port the core.**

- New per-frame animation data (section 12.4).
- `Player` speed table and roll curve (section 13).
- Peapod, Ari, `Fx` and hit materials.
- The 16 px HUD and dialogue box.
- All test suites passing.

**R3, rebuild the Phase 1 slice.**

- Arthur's House and the Blacksmith Yard on 16 px tiles, with the chest, cottages and the Ari intro.
- Update `CLAUDE.md`, the master plan, the manifests and `PROGRESS.md`.

**Then Phase 2:** the ledge hop, swimming, the Vine Shrine, the Vine-Hookshot and the Mother Peapod.

---

## 7. Decisions

**Decided (2026-11-26):**

1. **Neo is a chibi in a 32×32 cell.** He was first set at 16×20, then changed to 16–18 × 22–24 with *Minish Cap* proportions. The user chose **Option A (18×24)**.
2. **The game view is 320×180,** scaled by whole numbers.
3. **The UI is pixel UI inside the 320×180 view,** with a pixel font.
4. **Portraits are 48×48.**
5. **The style is a blend:** *Minish Cap* sprites, Moonshire mood, HUD and VFX (section 9).
6. **Sprites are drawn in *Minish Cap* style.** Their design comes from the concept sheets in `art_raw/sources/`, never from older pixel sprites.

**Decided (2026-11-28), proposals 7–14 from this rewrite:**

7. **Keep 320×180.** The 320×180 vs 240×135 question is closed. Neo's screen share already matches the GBA (section 2.1), and 240×135 would make him bigger than Link ever was. The user compared both on real Dawnhearth Field frames (`art_raw/previews/viewport_320x180_vs_240x135.png`).
8. **Characters ≤ 20 colours in fixed palette slots**, for every character (Neo and the named cast), for palette-swap effects and cheap recolours. **This replaces the 16-colour cap in section 11.3:** Neo's 16 slots stay as listed and 4 slots are spare. Arthur and Andres now use 18 each (checked 2026-12-13, 0 off-palette); Ira (19–20) and Ari (13) already fit. The **gold pin keeps sharing** the eye-white/sparkle slot 7 (no own slot).
9. **Sel-out edges on lit edges.** Where the outline borders a lit top or left edge of the hair and the shoulder plates, it uses that material's darkest tone. The outline stays near-black #1b1926 elsewhere: bottom and right edges, boots and cape hem (section 11.2).
10. **Idle = hold + blink** (pose held 2.5–4 s at random, then blink 80 + 50 ms) instead of a constant breathing bob (section 12.3). The old breathing stays as **`idle_fidget`, played every 3rd idle cycle**.
11. **Per-frame `durations` and `events` in the animation JSON** (section 12.4), backward compatible.
12. **Ground has no near-black outline.** Height is shown with a lit rim or grass lip, a dark face and a 1–3 px cast shadow on the south and east sides (section 14.1). Near-black is only for holes, pits, cave mouths and object outlines.
13. **A canopy (top) layer:** `CanopyOverlay` also holds single-tree crowns, roof eaves, bridge rails and archway tops, with trunks y-sorted in the world (section 14.2). **A crown fades to 60 % alpha while Neo is under it.**
14. **A fixed atlas slot layout per terrain family,** mirrored in `assets/tilesets/overworld_16px/layout.json`, so regions and story states are tileset swaps (section 14.3).

---

## 8. Making sprites with Gemini (and code) at this size

Gemini paints big images that only look pixel-styled: the grid is uneven and there are stray colours. Most R1 sprites were in the end built and cleaned by Antigravity's Python scripts in `art_raw/scripts/`. Use each tool for what it's good at:

| Tool | Use it for | Don't use it for |
|---|---|---|
| **Gemini** | Concept at size ("what would Neo look like at 18×24"), pose and expression ideas, 3-view model sketches, colour mood | Final pixels, or animation frames (they drift from frame to frame) |
| **Antigravity scripts** | The final pixel model, palette snapping, moving pixels between frames, QA counts | Inventing a design that isn't on the concept sheet |
| **The user** | Picking options, approving in game | — |

**Pipeline (per character):**

1. **Generate (the user, Gemini).**
   - Attach the concept sheet. Ask for a 3-view (front, back, right side) chibi, *two heads tall*.
   - Ask for a thick dark outline, flat colours, **3 tones per material, light from the top-left**, a plain background and no gradients.
   - Ask for "about 18 px wide × 24 px tall sprite, shown enlarged". The prompt lives in master plan section 7.B.
   - Save the result as `art_raw/sources/<name>_gemini.png`.
2. **Shrink (script).**
   - Detect the drawn grid if there is one. Otherwise box-downscale so the body is 24 px tall.
   - Snap to the master palette, then **re-map onto the character's 16 slots** (section 11.3).
3. **Clean (Antigravity).** Apply the section 11 rules in this order:
   1. silhouette and outline;
   2. eyes;
   3. tone ramps;
   4. sel-out;
   5. remove single pixels.
4. **Animate by moving pixels** from the approved model (section 12). Never ask Gemini for frames.
5. **QA (script + eye):** run the checklist in section 15.

**Distinctness check:** fill the sprite solid black. You should still know who it is from the silhouette and one or two signature colours.

---

## 9. Style blend (updated 2026-11-28)

**The rule:**

- ***Minish Cap*** for how every **sprite** is drawn and animated (characters, enemies, props).
- ***Moonstone*** for how the **world is built**: outline-free ground, atlas layout, data tables, shadows as objects.
- **Moonshire** for **mood, HUD and VFX**.

| Take from *Minish Cap* | Take from *Moonstone Island* | Take from Moonshire |
|---|---|---|
| Big heads, big eyes, near-black outlines with sel-out, 3-tone colours | Outline-free ground: height shown by rim light, dark face and cast shadow | Calm overall mood, no neon |
| ≤ 20 colours per character, in fixed slots (Link: 15) | One atlas layout reused across biomes, seasons and story states | Chunky white VFX, hit-stop, shake |
| Uneven frame timing; idle = still + blink | Walk 4 frames @ 10 fps with a 1 px bob; origin at the feet | Quiet edge HUD |
| Lush ground: patterned grass, flower decals, many variants | Animated tiles from a data table | Warm light around Neo in dark places |
| Canopy/top layer; bridges over paths | Separate shadow object; paper-doll recolouring for crowds | Clean silhouettes |
| Secrets in every screen (grass drops, cracks, dig spots) | Scalloped grass edges over cliffs | |

**Still open:**

- **World density:** the "perfect screen" in R1.5 sets how much ground detail fits before it gets noisy.

---

## 10. Brief for Antigravity (read before any art or level task)

Copy-paste prompts for every R1.5 task (Antigravity and Claude Code) are in [`agent_prompts_r1_5.md`](agent_prompts_r1_5.md).

**Rules:**

1. **Work on `reboot/16px`.** Check with `git branch --show-current` first. Don't commit reboot work to `main` or `art/dawnhearth-houses`.
2. **No new 64 px art.** The 64 px orders stay paused: Houses Order #2, the yard art and `art_raw/rework_queue/`. 64 px sheets are design references only.
3. **Sizes, pipeline and rules:**
   - section 3 (size table);
   - section 11 (character craft);
   - section 12 (sprite structure and animation);
   - section 14 (overworld look) together with `docs/overworld_terrain_architecture.md` (terrain structure and atlas tables);
   - section 15 (QA);
   - plus master plan section 7.B (prompts) and section 5 (viewport, terrain corner sets).
4. **Legacy docs:** `docs/phase1_assets_manifest.md`, `docs/phase2_assets_manifest.md` and `docs/hud_concepts.md` describe the 64 px demo. Use them for names and moods, not for sizes.
5. **Placeholders and drop-in rule:** `assets/r0_placeholder/` holds the live 16 px sheets:
   - `neo_*_32x32.png`, `overworld_16.png`, `props_16.png` + `props.json`;
   - `sword_starlight_r0.png`, `shield_winged_star_r0.png`, `vfx_slash_arc_32x32.png`, `vfx_parry_ring_24x24.png`;
   - the cast and enemy packs with their `*_manifest.json`.

   A replacement with the same name, grid and frame count drops straight in. A new layout needs a matching JSON (`data/neo_r0_animations.json`, `data/neo_r0_socket_anchors.json`) and a note in `PROGRESS.md`.
6. **Polish passes never overwrite approved files directly.** Write `_v2` files and previews. Swap them in only after the user approves.
7. **Code stays with Claude Code.** If an asset needs a code or scene change, write it in `PROGRESS.md` under "Next up".
8. **Hand-off:** update `PROGRESS.md` at the end of every task. The user approves each asset in game.
9. **Style references (`art_raw/style_refs/`):**
   - Read its `README.md` first.
   - Put your sprite next to the matching reference at the same zoom: for Neo, `tmc/STUDY_link_front_8x_grid.png` and `moonstone/STUDY_player_front_8x_grid.png`. Write down in words what their craft does that yours doesn't, then fix your sprite using **Neo's design and Neo's palette only**.
   - Never trace, copy pixel clusters, sample their colours or copy a pose frame by frame.
   - Run `python art_raw/scripts/style_ref_check.py <each new png>`. Every deliverable must **PASS** before you show it to the user. Report the result in `PROGRESS.md`.
   - Don't use the REA folder directly, and never copy reference files outside `art_raw/`.

**R1.5 tasks, in order. Each waits for the user's approval of the one before:**

1. **Neo v2 model sheet:** a polish pass on Option A to section 11.4.
   - Deliver `assets/style_guide/neo_model_v2_32x32.png` (96×32) and `assets/palette/neo_slots.json`.
   - Deliver `art_raw/previews/neo_v2_vs_optionA_8x.png` and a 1× shot on the meadow.
2. **Neo v2 idle (hold + blink) and walk.**
   - Deliver `neo_idle_v2_32x32.png` and `neo_walk_v2_32x32.png` (same grids).
   - Include the proposed per-frame durations as a JSON snippet in `PROGRESS.md` for Claude Code.
3. **Neo v2 remap of the other 7 sheets** (run, swing, roll, block, shield walk, sit, sleep, plus the transitions) through the slot table. Fix any silhouette that the v2 hair changes.
4. **Perfect-screen tile kit** (section 14), in the fixed slot layout of `overworld_terrain_architecture.md`:
   - grass base + 4 pattern variants + flower decals;
   - an outline-free cliff set with a scalloped grass lip and cast-shadow tiles;
   - canopy tiles for the oak and pine crowns;
   - `data/animated_tiles.json` rows for water and flowers.
5. **Ambient life sprites:** butterfly 2–4f, bird hop and fly, falling leaf, water sparkle, grass rustle. All 8×8 or 16×16, ≤ 6 colours.
6. **Mood board:** references only, kept in `art_raw/` (git-ignored).

---

## 11. Neo's sprite spec — *Minish Cap* style (v2, 2026-11-28)

### 11.1 Design source

- **The only design reference is `art_raw/sources/neo_concept.jpg`.** The approved **Option A** (`assets/style_guide/neo_model_32x32.png`) is the base for v2. Don't start again from scratch.
- *Minish Cap* is the **style** reference: how the sprite is drawn, never what it looks like. Don't use pointed ears, a cap or a green tunic.

**What must read at 1×, most important first:**

1. **Hair:** messy, shaggy, **ice-blue**, with bangs over the forehead. This is his silhouette and his signature colour.
2. **Big light-blue eyes.**
3. **A dark navy scarf** with a 1 px gold pin on his right collar.
4. **Silver shoulder plates and chestplate** over a navy tunic, with one brown strap.
5. **A long, tattered navy cape:** at his sides from the front, filling the back view.
6. A brown belt, dark olive trousers, silver knee guards, brown boots and dark gloves. Each can be 1–2 px or merge.

The sword and shield are never drawn into the body; they come from the sockets.

### 11.2 Drawing rules (measured from *Minish Cap*)

- **Size:** 18 × 24 inside 32×32. The body is centred on x = 16, the bottom outline is on y = 29 and the feet pivot is (16, 30). This matches Link's 17–18 × 22–25 exactly, so **don't change the grid**.
- **Proportions:**
  - head with hair 11–13 px;
  - torso about 6 px;
  - legs 3–4 px;
  - stub arms with 2 px hands;
  - two boots with a 1 px gap.
- **Eyes:** about 2 × 3 px each, a dark pupil with a 1 px white highlight. They sit wide apart and low, just under the bangs. Add a 1 px skin shadow row under the bangs (the hair casts it). Add a 1–2 px mouth only for strong moods.
- **Outline:** 1 px **#1b1926** around the silhouette.
  - **Sel-out (new):** where the outline borders a lit top or left edge of the **hair** (and the shoulder plates), use that material's darkest tone instead. Link has coloured edges on about 27 % of his outline. It softens the sprite and makes the hair glow.
  - Bottom and right edges, the boots and the cape hem stay near-black, so Neo stays grounded.
- **Inner lines:** use the darkest tone of the material (hair against face, armour against tunic), never the outline colour.
- **Colour:**
  - 3 tones per material (highlight, base, shadow), and **4 for the hair**;
  - light from the top-left;
  - fairly saturated;
  - no dithering, no gradients, no single stray pixels.
- **Simplify:** one shape per part.
  - Hair is 3–5 big clumps.
  - The chestplate is one grey block with one highlight.
  - The cape is one navy mass with a ragged hem.
- **No shadow in the sheet.** The game draws it (Moonstone does the same with a separate shadow object).

### 11.3 Palette slots (new)

Neo uses **16 colours** in a fixed order (the cap for every character is 20, decision 8, so Neo has 4 spare slots 16–19 for later gear), recorded in `assets/palette/neo_slots.json`. Every Neo sheet uses only these colours. A hurt flash, poison tint, night tint or Regalia tier recolour is then a slot swap in a shader, the way GBA palettes work.

| Slot | Material | Tones |
|---|---|---|
| 0 | outline #1b1926 | 1 |
| 1–4 | hair (deep / shadow / base / highlight) | 4 |
| 5–6 | skin (shadow / base) | 2 |
| 7 | eye white / sparkle (shared with the metal highlight) | 1 |
| 8–10 | silver (shadow / base / highlight) | 3 |
| 11–13 | navy (deep / base / light): cape, scarf, tunic | 3 |
| 14–15 | brown (shadow / base): strap, belt, boots | 2 |

The olive trousers and gloves borrow the nearest slot. The gold pin keeps sharing slot 7 with the eye-white sparkle (decided 2026-11-28).

### 11.4 Option A → v2 polish list

Found by comparing Option A with the concept and the measured references at 8×:

1. **The hair is too pale.** Its top reads near-white cyan, so it fights bright UI and water and loses the steel-blue of the concept.
   - Move the base one step darker and more saturated, toward the concept's ice/steel blue.
   - Keep the near-white only as a 1–2 px highlight on the top-left clumps.
   - The hair should be the most saturated mass on Neo.
2. **The hair silhouette is a smooth dome,** especially in the back view.
   - Cut 3–5 clumps into the top edge with 1 px notches.
   - Add 2 bang locks pointing down between the eyes, and 2–3 nape locks in the back view.
   - Filled black, the hair alone should say "Neo".
3. **The chest is noisy.** Mixed white, grey and brown pixels break up the torso.
   - Simplify to: a 2 px navy scarf band → a 1 px gold pin → one silver chestplate block with one highlight → one 1 px brown diagonal strap → belt.
4. **The cape merges with the outline** on dark ground.
   - Lift the cape base to a mid-navy.
   - Add a 1 px lighter rim along its outer top edge, and keep the ragged notches only at the hem.
5. **Sel-out on the hair and shoulder plates** (section 11.2).
6. **A skin shadow row under the bangs,** so the face sits under the hair instead of being pasted on.
7. **Keep:** the size, pivot, eye style, boots, the overall layout and every grid.

**Checks:**

- At 1× on the meadow you see the blue hair first, then the eyes, then the cape.
- Filled black, the hair shape still says "Neo".
- Next to Arthur, Ira and Andres he is the most saturated character, and the shortest except for Ari.

---

## 12. Sprite structure & animation logic

### 12.1 Sheet layout (kept)

- **One PNG per animation.** Columns are frames. Rows are **down, up, right**, and left is `flip_h`.
- Mirroring flips the gold pin and the strap in the left-facing view. *Minish Cap* accepts the same flip, so we do too.
- Cell 32×32. Feet on y = 29, pivot (16, 30).
- **The head stays locked** (same pixels) in every walk and idle frame unless the animation moves it on purpose. That keeps the face stable, the trick both references use.

### 12.2 Layers and sockets

| Part | How | Why |
|---|---|---|
| Body | one sheet per animation | simple, matches *Minish Cap* |
| Weapon, shield | **sockets** (`neo_r0_socket_anchors.json`); pre-drawn angles, never rotated off the grid | weapons swap by tier without redrawing Neo |
| Shadow | `ShadowTexture`, a separate node | squashes on jumps and rolls; Moonstone does the same |
| VFX (slash arc, dust, parry ring) | separate sprites on the pixel grid | Moonshire chunky VFX |
| **Crowd NPCs** (Crownhaven, the 13 races) | **(ask)** a Moonstone-style paper doll: legs + torso + head + hair or hat layers, with key-colour recolouring (RT-SYS-04) | many townsfolk from few sheets; never for Neo or the named cast |

### 12.3 Animation set and timing

**Targets.** Frame counts can grow later; timing matters more.

| Animation | Frames | Timing | Notes |
|---|---|---|---|
| **idle** (v2) | 2–3: pose, blink-half, blink | pose held 2.5–4 s (random), blink 80 ms + 50 ms | *Minish Cap* and Moonstone both idle still. The current 4f breathing becomes `idle_fidget`, played every 3rd idle cycle (decided 2026-11-28) |
| **walk** | 4 (step, pass +1 px, step, pass +1 px) | **8 fps** = 0.5 s cycle = 36 px per cycle at 72 px/s | matches Link's stride. **(ask)** Later upgrade to 6f @ 12 fps (same 0.5 s cycle) for a smoother *Minish Cap* walk |
| **run** | 6 | 14 fps | stride ≈ 46 px at 108 px/s |
| **swing** | 5 | **uneven:** 40 · 30 · 30 · 60 · 100 ms | quick wind-up, impact held, long follow-through (like Link's 50 · 30 · 30 · 50 · 60 · 100) |
| **roll** | 6 | uneven + per-frame speed/i-frames (section 13) | the art defines the burst and the stop |
| **block / parry** | 2 + 2 | hold / 10 fps | — |
| **shield walk** | 4 | 6 fps | — |
| **hurt** (new) | 1–2 | 1 frame + a palette flash (slot swap) for 0.15 s | — |
| **item get** (new) | 1 | held while the item shows | arms up, a *Minish Cap* staple |
| **push** (new, Phase 2) | 2–4 | 6 fps | for blocks and the ledge push |
| **fall / drown** (Phase 2) | 4–6 | 10 fps | shared respawn routine (RT-TRV-04) |
| **swim** (Phase 2) | 4 | 8 fps | — |
| sit, sleep, transitions | as built | as built | — |

**Rules:**

- **Stride sync:** px per walk cycle = speed × cycle time. Keep it at **32–40 px** so the feet don't slide. If a speed changes, change the fps, not the art.
- **Squash and stretch:** at most 1 px. Neo's height stays 24 ± 1 in every locomotion frame (Link stays 22–25).
- **Anticipation → action → recovery** for every attack. Recovery is the longest frame.

### 12.4 Animation JSON v2 (proposal for Claude Code)

This extends `data/neo_r0_animations.json`. It stays backward compatible:

```json
{
  "name": "swing", "sheet": "res://assets/r0_placeholder/neo_swing_32x32.png",
  "cols": 5, "fps": 25, "loop": false,
  "durations": [1.0, 0.75, 0.75, 1.5, 2.5],
  "events": { "2": ["hit_on"], "3": ["hit_off"] }
}
```

- **`durations`:** per-frame multipliers. Godot's `SpriteFrames.add_frame(anim, tex, duration)` supports them natively, so `SpriteSheetLoader.add_grid_animation()` only needs to pass them through.
- **`events`:** per-frame flags (`hit_on`, `iframes_on`, `speed:1.5`, `footstep`, `blink`) that `Player` reads on `frame_changed`. They drive hitboxes, i-frames, roll speed (RT-MOV-03) and footstep sounds from the art's timing.

---

## 13. Movement physics & feel

The current values in `player_r0.tscn` already sit between the two references (section 2.3). Keep the base feel. Add the **state table** and **animation-driven roll**.

| Value | Now | Target (proposal) | Reference |
|---|---|---|---|
| Walk | 72 px/s | **72** (decided 2026-11-28) | TMC 75 |
| Accel / friction | 720 / 900 | keep (0.1 s to top speed, 0.08 s stop) | Moonstone 0.1 s; TMC instant |
| Run / dash | 108 / 165 | keep | — |
| Roll | 135 px/s, ends at 35 % | **per-frame curve:** 110 → 135 → 180 (burst) → 0, with i-frames on frames 1–3 | TMC 120 → 180, stops dead |
| Roll into a wall | — | bounce back 1 tile with a thud + small shake (RT-MOV-04) | TMC `PlayerBounce` |
| Shield walk | 30 | **43 (60 %)**, `shield_walk` at 9 fps (decided 2026-11-28, built in C2) | TMC 45 |
| Sword charge (later) | — | 50 (70 %) | TMC 52.5 |
| Tool aiming (later) | — | 29 (40 %) | TMC Gust Jar 30 |
| Wade / swim (Phase 2) | — | 58 / 43, stroke burst 90 decaying over 0.4 s | TMC 45 / 90 |
| Ledge | `[E]` hop over 2-row cliff faces (terrain architecture) | **(ask)** keep `[E]`, or a hybrid: `[E]` or a push of 0.25 s (RT-TRV-01) | TMC auto after 5 frames |
| Facing | 4-way, 8-way move | keep | both refs |

**Implementation shape (for Claude Code, R2):**

- One `_speed_for_state()` table (RT-MOV-02).
- Roll speed and i-frames come from animation `events` (section 12.4).
- One `respawn_safe(damage)` for pits, water and lava (RT-TRV-04).
- A `surface` custom-data enum on tiles drives speed, footsteps and particles (RT-MOV-05).

**Camera feel:**

- Smooth follow within an area, clamped at its edges.
- Area changes use a *Minish Cap*-style scroll transition (Neo walks off one edge, the camera slides a whole screen).
- No look-ahead offset bigger than 16 px, so the camera never shows something Neo can't reach yet by accident.

---

## 14. Overworld look & exploration

> **Terrain architecture lives in [`overworld_terrain_architecture.md`](overworld_terrain_architecture.md).** That file is the binding standard for:
> - height tiers and the 2-row cliff faces;
> - front stairs and the `[E]` cliff hop;
> - the canopy walls with their `CanopyOverlay`;
> - the ASCII map schema and the `OverworldTerrain` passes.
>
> This section adds the **look** rules measured from the references, plus the exploration recipe. Where the two files overlap, the architecture file wins on structure and this file wins on colour and detail.

### 14.1 Ground tiles

- **Colour budget:** median **5** colours per 16×16 tile, never more than **10**, except water foam. Both references measure 5–7 and the current meadow already fits.
- **No near-black on ground.**
  - Terrain edges use the darkest tone of their own material, plus a 1 px lighter rim on the lit (top or left) side.
  - Near-black is only for holes, pits, cave mouths and object outlines.
  - Cliff ledges and canopy lips get crisp borders in their **dark material tone** (the terrain architecture's outline rule), not #1b1926.
  - In the current meadow, the near-black cliff box outline (about 1.9 % of pixels) is the one thing to change.
- **Height = rim + face + shadow.** Every raised thing (cliff, wall, ledge, house) has three parts:
  1. a lit top edge or a **scalloped grass lip** hanging over the face (Moonstone);
  2. a darker face with 1–2 texture tones (stone blocks, cobbles, roots);
  3. a **cast shadow strip** of 1–3 px, one tone darker than the ground, along the base on the south and east sides.

  Light comes from the top-left everywhere, the same as on the sprites.
- **Grass that doesn't tile visibly:** 1 base tile and 4 pattern variants (2-tone blade tufts, *Minish Cap*-style), placed with weights of about 70 / 12 / 8 / 5 / 5. Flowers, pebbles and clover are **decal tiles** on a detail layer, in small clusters, never evenly sprinkled.
- **Paths and water:** keep the 16-variant corner sets.
  - Path edges are soft: a 1 px blend tone, no outline.
  - Water gets a 1 px light shore rim and animated foam.
- **Saturation:** the ground sits one step below the characters in saturation and contrast. Check it by desaturating a screenshot: Neo must still stand out.

### 14.2 Godot layers (top to bottom on screen)

This uses the terrain architecture's layer names and adds two new layers (ground detail and ambient).

| Layer | Node | Holds |
|---|---|---|
| `Ground` (z −10) | `TileMapLayer` | grass, dirt, water, cobble |
| `GroundDetail` (new, z −10, drawn after `Ground`) | `TileMapLayer` | flower and pebble decals, cracks, cast-shadow strips under objects |
| `Cliffs` (z −9) | `TileMapLayer` | cliff faces, rims, stairs, base shadows (with collision) |
| `CanopyBase` (z −8) | `TileMapLayer` | canopy-wall bodies and trunk skirts |
| World (y-sorted) | `Node2D` with `y_sort_enabled` | Neo, NPCs, enemies, props, single-tree **trunks**, house bodies |
| **`CanopyOverlay`** (z 5) | `TileMapLayer` or sprites | canopy leaf tips **plus** (new) single-tree crowns, roof eaves, bridge rails and archway tops. Neo walks **under** them (*Minish Cap* top layer). A crown fades to 60 % alpha while Neo is under it (decided 2026-11-28) |
| Ambient (new) | `Node2D` | butterflies, birds, falling leaves, light shafts, chimney smoke |
| Light | `CanvasModulate` + `PointLight2D` | time of day, warm light around Neo in caves (Moonshire) |

**Bridges and walkways** use the two-height rule (RT-WLD-02): a bridge's rails are on the canopy layer and its deck is walkable on the `raised` height, so a path can run underneath.

### 14.3 Atlas structure

- **A fixed slot layout per terrain family** (RT-WLD-03):
  - the column/row tables in `overworld_terrain_architecture.md` (cliffs, canopy, water and so on) *are* the slot layout;
  - tile (x, y) means the same thing in every region, season and story state (blighted or healed);
  - a region reskin = a new PNG in the same layout.

  Antigravity mirrors those tables once in `assets/tilesets/overworld_16px/layout.json`, plus the new grass-variant and decal slots, and every later atlas follows it.
- **Animated tiles from a data table** (RT-WLD-06), in `data/animated_tiles.json`:

  ```json
  { "atlas": "overworld_water", "start": [0, 4], "frames": 4, "block": [1, 1], "fps": 6 }
  ```

  Water is 4f at 6 fps, shore foam 4f at 6, flowers sway 2–4f at 3, waterfalls 4f at 10.

### 14.4 Exploration: the screen recipe

The overworld is made of **areas**: multi-screen rooms with a free-scrolling camera, as in *Minish Cap*. Areas are sized in whole screens (about 20×11 tiles each) and placed by hand (RT-WLD-04, Option A).

**Every 20×11 screen should have:**

1. **A landmark** you can see from the neighbouring screen: a big tree, a statue, a ruin, a waterfall.
2. **At least 2 height levels,** with a ledge that works as a one-way shortcut.
3. **A path that bends at least once.** No straight corridor across the whole screen.
4. **1–2 secrets:**
   - a bush or grass clump that drops Sols (grass drop tables, RT-WLD-01);
   - a cracked rock;
   - a dig spot;
   - a gap behind a canopy.
5. **One "visible but unreachable" hook:** a chest on a cliff, an island across water or a blocked cave. It promises a later tool. This is the *Minish Cap* backtracking promise.
6. **2–4 bits of ambient life:** butterflies, birds that fly off when Neo gets close, swaying grass, water sparkles, chimney smoke.
7. **Breathing room:** about 30 % of walkable ground is open, so fights and rolls have space.

**Flow:** ground breakables (grass, bushes, pots) are dense near paths and thin in open fields. Enemies sit at path junctions, not in corridors. Every 2–3 screens there's a rest beat: a bench, a sign or an NPC.

**Story states:** each area applies `_apply_story_state()` on load (RT-WLD-05) and swaps tiles, props or atlases for blighted and healed versions. One scene per place, many states.

---

## 15. QA checklists

**Sprite (every character sheet):**

- [ ] Cell and grid match the JSON; feet on y = 29; body centred on x = 16.
- [ ] ≤ 20 opaque colours, all from the master palette (Neo: only `neo_slots.json` colours).
- [ ] No semi-transparent pixels, no holes, no single stray pixels.
- [ ] Outline #1b1926 except the sel-out edges; inner lines use material tones.
- [ ] The head is pixel-identical across walk and idle frames (unless intended).
- [ ] Height stays 24 ± 1 in locomotion frames.
- [ ] Filled-black silhouette still reads as the character.
- [ ] 1× preview on the meadow plus an 8× preview, delivered to `art_raw/previews/`.
- [ ] `style_ref_check.py` reports **PASS**.

**Tiles (every terrain tile):**

- [ ] ≤ 10 colours per tile (median 5); ≤ 6 for ambient-life sprites.
- [ ] No near-black except holes and pits.
- [ ] Light from the top-left; a cast shadow on the south and east sides of raised things.
- [ ] Same slot layout as `layout.json`.
- [ ] Seamless against every neighbour in its corner set (check a 3×3 repeat).
- [ ] Desaturated screenshot: Neo still pops.
