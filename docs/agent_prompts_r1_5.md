# Copy-paste prompts: R1.5 style polish (Antigravity = art, Claude Code = Godot)

These prompts drive the plan in [`reboot_plan.md`](reboot_plan.md). Each block is one prompt for one task. Paste it as is, then wait for the result and approve it (or not) before sending the next.

## How the loop works

```
 you decide (section 7)  ->  Antigravity makes art  ->  you approve the previews
          ^                                                     |
          |                                                     v
   you play it (F5)  <-  Claude Code wires it into Godot  <-  approved files
```

- **One task per prompt.** Agents do best with one deliverable and a clear stop point.
- **Always end with "stop and wait for my approval".** Otherwise agents chain tasks and overwrite approved art.
- **Antigravity only writes art, `_v2` files, previews and `PROGRESS.md`. Claude Code only writes code, scenes, JSON wiring and tests.** Both read `CLAUDE.md` and `PROGRESS.md` first.
- **Feedback works best as pixel numbers:** "hair 1 px lower on the left", "eyes 1 px further apart", "frame 3 is 1 px too tall". Avoid "make it nicer".
- **Style references** are in the git-ignored `art_raw/style_refs/`. Antigravity can open them. When you attach them to a prompt, they're uploaded to the model provider, so attach only what's needed.

---

## 0. Decide the open proposals first (Claude Code, one sitting)

```
Read docs/reboot_plan.md, section 7, proposals 7–14. Go through them with me one at a time:
for each, show the options in 2–3 lines with your recommendation and the measured reason,
then wait for my answer. After the last one, write my decisions into section 7
(move them from "Proposed" to "Decided", dated today), and update PROGRESS.md "Next up".
Change nothing else.
```

---

## Antigravity (art)

### A1. Neo v2 model sheet (start here)

Attach `art_raw/sources/neo_concept.jpg`, `assets/style_guide/neo_model_32x32.png`, `art_raw/style_refs/tmc/STUDY_link_front_8x_grid.png` and `art_raw/style_refs/moonstone/STUDY_player_front_8x_grid.png`.

```
Read CLAUDE.md, PROGRESS.md, docs/reboot_plan.md sections 10, 11 and 15, and
art_raw/style_refs/README.md. Check you are on the branch reboot/16px.

Task: R1.5 task 1, Neo v2 model sheet. A polish pass on the approved Option A
(assets/style_guide/neo_model_32x32.png), following the polish list in section 11.4.

Hard rules:
- Same grid as Option A: 96×32, three 32×32 cells (front, back, right), body 18×24,
  feet on y=29, pivot (16,30). Don't change the size or proportions.
- Design comes only from neo_concept.jpg. Colours come only from assets/palette/
  and fit the 16 slots in section 11.3; write assets/palette/neo_slots.json.
- Use the style_refs only for side-by-side comparison of craft (proportions, sel-out,
  shading steps). Never copy pixels, poses or colours from them.

Before drawing, put Option A next to the two STUDY sheets at 8× and list in words
the 5–8 craft differences you will fix (this list goes in PROGRESS.md).

Deliver:
- assets/style_guide/neo_model_v2_32x32.png (do NOT overwrite neo_model_32x32.png)
- assets/palette/neo_slots.json
- art_raw/previews/neo_v2_vs_optionA_8x.png (Option A and v2 side by side, 8×, pixel grid)
- art_raw/previews/neo_v2_meadow_1x_4x.png (1× on the meadow, then the same shot at 4×)
- art_raw/previews/neo_v2_silhouette_8x.png (filled black)

QA: run the section 15 sprite checklist, and
  python art_raw/scripts/style_ref_check.py assets/style_guide/neo_model_v2_32x32.png
It must PASS. Report the colour count, the QA results and the check result in PROGRESS.md.
Then stop and wait for my approval. Don't touch any other sheet.
```

### A2. Neo v2 idle (hold + blink) and walk. Only after A1 is approved

```
A1 is approved: neo_model_v2_32x32.png is the new Neo model.
Task: R1.5 task 2 (docs/reboot_plan.md sections 11, 12.3 and 15).

- Idle v2: frame 0 = the model pose, frame 1 = half-blink, frame 2 = blink. Same 32×32
  grid, rows down/up/right → assets/r0_placeholder/neo_idle_v2_32x32.png.
  Also keep the old 4-frame breathing as neo_idle_fidget_v2_32x32.png, recoloured to v2.
- Walk v2: 4 frames, step / pass +1 px / step / pass +1 px. The head stays pixel-identical
  in every frame; height 24±1 → assets/r0_placeholder/neo_walk_v2_32x32.png.
- Animate only by moving pixels from the approved v2 model.
- Compare your walk with art_raw/style_refs/tmc/link_walk_down.gif and
  moonstone/player_walk_down.gif for bob and arm/foot timing only.

Write the proposed timing as a JSON snippet in PROGRESS.md "Next up" for Claude Code:
idle hold 2.5–4 s random, blink 80 + 50 ms; walk 8 fps.
Deliver an 8× animated preview GIF of each in art_raw/previews/. style_ref_check must PASS.
Then stop and wait for my approval in game.
```

### A3. Recolour the other Neo sheets to v2

```
A2 is approved. Task: R1.5 task 3. Remap run, swing, roll, block, shield_walk, sit, sleep,
sit_transition and sleep_transition to the v2 slots (assets/palette/neo_slots.json).
Write *_v2_32x32.png files next to the originals, with the same grids and frame counts.
Where the v2 hair silhouette changes, fix those frames by hand, so the head matches the
v2 model in every frame where the head isn't moving.
Deliver one contact sheet, art_raw/previews/neo_v2_all_sheets_4x.png.
style_ref_check must PASS on every file. List each file and its QA in PROGRESS.md.
Then stop and wait.
```

### A4. The "perfect screen" tile kit

Attach `art_raw/previews/env_pack_live_mid.png` (the current meadow), `art_raw/style_refs/moonstone/tiles_island_earth_spring_grid@3x.png` and `art_raw/style_refs/tmc/tiles_minish_woods_bottom@3x.png`.

```
Read docs/reboot_plan.md section 14 and docs/overworld_terrain_architecture.md
(the architecture file wins on structure and atlas tables; reboot_plan section 14 wins
on colour and detail).
Task: R1.5 task 4, the tile kit for one perfect 20×11 meadow screen:
- grass: 1 base + 4 pattern variants (2-tone blade tufts) + flower/pebble/clover decals
- cliff: outline-free (dark material tone, never #1b1926), scalloped grass lip,
  2-row face, and a 1–3 px cast-shadow strip on the south and east sides
- canopy crowns for the oak and pine on CanopyOverlay, with trunks kept on the world layer
- data/animated_tiles.json rows for water, shore foam and flowers
- assets/tilesets/overworld_16px/layout.json describing every slot
Colour budget: median 5 per tile, max 10. Light from the top-left. No near-black on ground.
Use the attached refs only to compare how they show height and texture; never copy tiles,
shapes or colours.
Deliver as *_v2 files + art_raw/previews/perfect_screen_mock_1x_4x.png
(a mock 320×180 screen with v2 Neo on it). Then stop and wait.
```

### A5. Ambient life

```
Task: R1.5 task 5 (docs/reboot_plan.md section 10). Ambient life sprites, each ≤ 6
colours, from the master palette: butterfly (2–4f), bird (hop 2f, take-off 3f,
fly 2f), falling leaf (4f), water sparkle (3f), grass rustle (3f). 8×8 or 16×16 cells,
plus a manifest JSON with fps. 4× preview GIFs. Then stop and wait.
```

### A4-fix. Revise the tile kit (cliff face, stairs, chest)

The waterfall part is done and approved (Claude Code, 2026-11-29). This prompt works for Claude Code with the pixel-art skill or for Antigravity.

```
Task A4-fix on the branch art/perfect-screen-tilekit. Use the pixel-art skill
(.claude/skills/pixel-art/SKILL.md) and follow its read-first list. Keep every grid,
slot position, file name and frame count. Don't touch the waterfalls (approved).

Before editing, copy the current overworld_cliffs_v2_16px.png and cliff_caves_v2_16px.png
to art_raw/backups/*_a4_pre_fix.png so you can make before/after boards.

1. Cliff faces (build_overworld_v2_tilekit.py, _stamp_rock_strata and its callers): the 1 px
   dark R_DEEP zig-zag "fissure" lines read as cracks. Remove every thin crack line. Draw
   horizontal rock shelves 4–6 px tall: a 1 px R_LIGHT top edge, an R_MID fill and a 1–2 px
   R_SHADE underside, with shelf lengths and vertical joints varying every 8–14 px. No brick
   grid; the darkest band at the foot. The shelves must still line up across Face_W/M/E,
   the stacked 4-row face and the cave stamps.
2. Cracked secret wall (cave_cracked in cliff_caves_v2_16px.png): the only place a crack is
   allowed. One bold 2 px crack with a lighter chipped rim and 2–3 rubble pebbles at its base,
   on the new shelf texture. Don't place it in the mock unless it hides something.
3. Front stairs (_cliff_stair_tile, cliffs atlas cols 5–8, rows 0–2: Stair_L/M/R/Single):
   they are flat plank stripes. Redraw them as stone steps carved into the cliff:
   - side cheek walls in the new shelf texture, with a 1 px dark inner edge;
   - each step a 2 px lit tread over a 2–3 px shadowed riser;
   - the left cheek casts a 1–2 px shadow across the steps (light from the top-left);
   - a slightly worn, lighter centre, moss tufts at the step ends, and the top step
     blending into the grass lip.
4. Chest (anim_chest_open_4f.png, 4 frames of 20×20, built by build_r1_environment_pack.py;
   it's older approved art, so the new one goes to art_raw/candidates/ first): it reads as a
   flat loaf and the opening inflates the lid instead of hinging it. Redraw it in 3/4 top-down:
   - the lid's top surface (light) plus a front band, a 1 px dark seam, a darker body front;
   - 2 vertical metal straps and corner caps, a centred gold lock plate with a 1 px keyhole;
   - opening: the lid rotates back (its front band shrinks and the darker underside shows),
     the dark interior appears, then a gold glow rises;
   - keep the 1 px #1b1926 outline (it's a prop) and the 20×20 cells and the feet line.
   Propose uneven timing (about 80 · 60 · 60 · 140 ms) but don't change overworld_chest.gd
   until I approve the art.

The A4 kit files are unapproved, so re-run build_overworld_v2_tilekit.py to rewrite them in
place. Then: qa + no_copy_check on every changed file, a before/after compare() board at 6×
for the cliff face, cracked wall, stairs and chest, a chest GIF, and a fresh
perfect_screen_mock_1x_4x.png. Add a PROGRESS.md entry, show me the boards, then stop and
wait for my approval.
```

### Revision prompt (use any time)

```
Revise <file>. Keep everything else identical. Changes:
1. <pixel-level change, e.g. "move both eyes 1 px down">
2. <...>
Re-run the section 15 checklist and style_ref_check, regenerate the 8× preview,
update PROGRESS.md, then stop.
```

### Approval prompt (after you like it)

```
Approved: <file>_v2. Replace the original <file> with it (move the old one to
art_raw/backups/), update PROGRESS.md, and tell Claude Code what JSON or anchor changes
are needed under "Next up". Then stop.
```

---

## Claude Code (Godot and GDScript)

### C1. Per-frame timing and events in the animation loader

```
Read CLAUDE.md, PROGRESS.md and docs/reboot_plan.md section 12.4.
Extend scripts/tools/sprite_sheet_loader.gd so each animation in the JSON can have:
- "durations": per-frame multipliers (pass them to SpriteFrames.add_frame duration)
- "events": { "<frame>": ["hit_on", "iframes_on", "speed:1.5", "footstep", ...] }
It must stay backward compatible: every current JSON loads unchanged.
Expose the events so Player can read them on frame_changed. Add a headless test that
loads a sample JSON with durations and events and checks them. Run bash tests/run_tests.sh.
Don't change any art. Summarise what changed in PROGRESS.md.
```

### C2. Movement: speed table + animation-driven roll

```
Read docs/reboot_plan.md section 13 and docs/reference_techniques_tmc_moonstone.md
RT-MOV-02/03/04. Implement in Player (only the parts I approved in section 7):
- _speed_for_state() table (walk 72, shield walk as decided, later states stubbed)
- roll speed and i-frames driven by the roll animation's "events" (needs C1)
- a roll into a wall bounces Neo back about 1 tile with a small shake
Keep the exports so I can tune them in the inspector. Update verify_vibe (or add a test)
for the roll distance and the bounce. Run all 16 px tests. Then tell me what to try in F5.
```

### C3. Wire Neo v2 (after Antigravity's approval prompt)

```
Antigravity's Neo v2 sheets are approved (see PROGRESS.md). Wire them:
update data/neo_r0_animations.json (new files, idle hold + blink using C1 durations,
with a random 2.5–4 s hold done in code, plus idle_fidget every 3rd idle cycle if I
approved it), keep the socket anchors valid, and run the tests. Tell me what to check in F5.
```

### C4. Overworld layers and animated tiles

```
Read docs/reboot_plan.md section 14 and docs/overworld_terrain_architecture.md.
Add to OverworldTerrain / vibe_test:
- a GroundDetail TileMapLayer for decals and cast shadows
- single-tree crowns, roof eaves and bridge rails on CanopyOverlay (z 5), trunks y-sorted
  in the world, and the crown fade while Neo is under it, if I approved that
- data/animated_tiles.json → runtime tile animation (RT-WLD-06)
- W waterfall runs (overworld_terrain_architecture.md 3.B and the W legend): runs of 2 or 3
  cells pick the 2- or 3-wide fall; a 4-row stacked face picks the stepped _tall fall;
  matching splash below; runs of 1 or 4+ are a push_error. Add a test for all 4 cases.
- keep the pond alive with WaterLife (lily pads, fish shadows, reeds, leaves, ripples,
  sparkles) on the v2 water tiles (it needs the "ground" custom data); under a W run the
  pool reaches the cliff foot, the foam apron draws under the splash, and nothing from
  WaterLife spawns or drifts within 1 tile of the fall
- an Ambient node that spawns the ambient-life sprites (birds fly off when Neo gets close)
Use the v2 tile kit files from PROGRESS.md. Tests must pass. Don't redraw any art.
```

### C5. Build the "perfect screen"

```
Build one 20×11 screen in vibe_test that follows the screen recipe in
docs/reboot_plan.md section 14.4: a landmark, 2 height levels with a ledge shortcut,
a bending path, 1–2 secrets (grass drop table, cracked rock), one visible-but-unreachable
chest, 2–4 ambient life, about 30 % open ground. Use only approved art. Add a short
checklist to PROGRESS.md saying where each recipe item is, so I can find it in F5.
```

---

## Tips

- **Start every new agent chat with:** "Read CLAUDE.md and PROGRESS.md first." Both files point to the reboot plan.
- **When Antigravity drifts** (wrong size, copied look, overwrote a file), reply: "Stop. Re-read docs/reboot_plan.md section 10 rules and redo the last task." Don't patch it by hand in the same chat.
- **Judge sprites at 1× in game (F5)**, not only in the 8× previews. 8× hides problems that 1× shows.
- **Rebuild the reference pack** whenever you re-run an extraction:

  ```
  cd REA/tools
  python -P build_style_refs.py .. "<Neo's Quest>/art_raw/style_refs"
  ```
