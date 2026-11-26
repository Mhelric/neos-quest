# Living World Pack — plan

> [!NOTE]
> **Legacy 64 px demo.** This pack was built for the 64 px game. Its systems (running, sitting and sleeping, the dialogue box, barks, ambient life) carry over to the 16 px reboot (`docs/reboot_plan.md`). The art sizes here don't: portraits are now 48×48, character sheets are 32×32 cells, and the `#181822` outline is replaced by the reboot palette.

Status: **planned, next up.** It comes before the bug list and step 5 (the user chose "this pack first").
Goal: the world gets small, subtle bits of life. Neo can run from the start. Important conversations move to a bottom-screen box with pixel portraits.

## Decisions (from the user)

| Topic | Decision |
|---|---|
| Run input | **Shift** on keyboard. The default is **Toggle**; Settings → *Run* switches between Toggle and Hold. |
| Run cost | Running is free. The later **Dash** is a faster, better run that costs a little Energy. |
| Ari's speech | Conversations (E) use the **bottom box with her portrait**. Quick reactions (barks) stay as bubbles over her head. |
| Neo | He speaks **short lines with his own portrait** and emotions. |
| Bed | **E = sit** on the edge. **Hold E = sleep**: fade out, full heal, and later a save plus moving the clock to morning. |
| Breakables | Outdoor props break: grass, bushes, pots and crates (they can drop Sols or hearts). Furniture at home only reacts and never breaks. |
| Stone/metal hits | A "tink", sparks, a tiny screen shake, and Neo's sword bounces back. |
| Order | This pack first, then the bug list, then step 5 (Blacksmith Yard). |
| Portraits | **64×64** pixel busts shown at 3× (192 px), with the same 1 px `#181822` outline as the sprites. |
| Emotions | 6 per important character: `neutral`, `happy`, `angry`, `surprised`, `sad`, `embarrassed`. |
| Art timing | **Code first with placeholders.** Real art drops in later through data files, with no code changes. |

My own defaults (change them if they're wrong):
- Gamepad run is on **L3** (left stick click).
- Android gets an on-screen run button in Phase 4.

## Systems

### 1. Running (and the Dash hook)
- **Input:** a new input action `run` (Shift, gamepad L3). `Settings.run_mode` is `TOGGLE` (default) or `HOLD`. Its row in the pause menu is *Run: Toggle / Hold*.
- **Player:**
  - New `@export`s: `run_speed` ≈ 210 (walk is 140) and `run_accel`.
  - Run is a flag on the MOVE state, not a new state.
  - Toggle mode switches off when Neo stands still for more than 0.4 s, attacks, shields or talks, so he never sprints into a room by accident.
- **Animation:** `run_<dir>` comes from `data/neo_animations.json`. The placeholder is the walk sheet at about 1.6× fps. Run-dust puffs spawn at the feet every few frames.
- **Dash hook:** after the Dungeon 1 unlock (`GameState.has_dash`), the first ~0.25 s of a run is a burst at about 320 px/s. The burst costs Energy (`dash_energy_cost` ≈ 15) and can cross small gap hazards. Until that unlock only the plain run exists.
- **Roll:** stays on Space / B, unchanged. Rolling out of a run carries a little extra speed.

### 2. Bottom dialogue box + portraits
- **Bottom box:** it lives in the `Dialogue` autoload.
  - Placement: a parchment panel along the bottom of the screen (full width minus margins, about 230 px tall). The portrait frame sits on the left, or on the right when the speaker is on the right side of Neo, so it reads like a back-and-forth.
  - Content: a name tag, the same typewriter text, and the next arrow.
  - The world pauses, as it does now.
- **Who uses it:**
  - Characters listed as important use the bottom box (`data/dialogue/speakers.json`: `ari`, `neo`, `arthur`, `lazira` and so on).
  - Everyone else (random NPCs) keeps the bubble over their head.
  - Barks always use head bubbles.
- **Line format:** a line can name its speaker: `{"speaker": "neo", "text": "...", "mood": "embarrassed"}`.
  - With no speaker, the line belongs to the book's owner.
  - The portrait swaps on every line according to its mood.
- **Moods:** the 6 emotions replace Ari's current `idle/happy/scold/glow` mood keys. Ari's sprite animation is mapped from her mood:

  | Mood | Ari's animation |
  |---|---|
  | `angry` | scold |
  | `surprised` / `happy` | glow / hop |
  | `neutral` / `sad` / `embarrassed` | idle |

  `ari.json` will be rewritten with the new moods and a few Neo reply lines.
- **Portrait data:** `data/portraits.json` maps each speaker to a sheet path and the column of each mood. The sheets are `assets/sprites/portraits/<speaker>_portrait_64x64.png`: a 6×1 strip, one column per mood in the order above.
  - Placeholder until the art exists: the portrait frame shows the character's down-facing idle sprite frame at 4× with a mood-tinted backdrop.
- **Polish:** the portrait does a small pop when the mood changes, and blinks every few seconds.

### 3. Hit effects by material
- **Materials:** every hittable prop gets a `material` (`wood`, `stone`, `metal`, `fabric`, `foliage`, `ceramic`, `grass`). It's an `AtlasProp` export, plus a `HitReaction` component for scripted objects.
- **Hits:** the sword already calls `take_hit` on layer-8 targets. `AtlasProp` gets `take_hit`, which plays the material's reaction from `data/hit_materials.json` (particles, flash, shake, hit-stop, sound id, recoil).

  | Material | Effect |
  |---|---|
  | wood | Brown splinters and a short wobble. Furniture, fences, stools, tables. |
  | stone | Grey chips, white sparks, "tink" + recoil. Boulders, walls, the forge. |
  | metal | Bright orange sparks, a ring flash, "tink" + recoil. The anvil, the weapon rack. |
  | fabric | A soft puff and a few feathers. The bed, the rug. |
  | foliage | Leaves fall and the canopy shakes. Trees and bushes. |
  | ceramic | Shards. Pots. |
  | grass | Clippings. Tall grass. |
- **Recoil:** a new short `RECOIL` state of about 0.12 s. Neo's sword bounces, he's pushed back 6 px, and there's a 2-frame hit-stop. It cancels the rest of the combo.
- **Breaking:** breakables get `Breakable` (`breaks_into_region`, `hits_to_break`, `drop_table`). It swaps to the `_cut`/`_broken` region from the yard props atlas, spawns its particles and rolls its drops. These are tall grass, berry bush, crate and pot. Broken state resets when the area is re-entered, as in Zelda.
- **Particles:** all of them are code-made `CPUParticles2D` using tiny pixel textures generated in code, so no art is needed yet.

### 4. Tree sway and grass
- **Tree sway:** `resources/shaders/wind_sway.gdshader` skews the vertex x by a sine wave, weighted by how high up the sprite each vertex sits, so the trunk base stays planted.
  - Each tree gets a random phase, so trees don't move in sync.
  - It's subtle: about 1–2 px at the canopy top.
  - It's turned on by `AtlasProp.sway = true` (used for the oak, the pine and bushes).
- **Grass when walking:**
  - Tall grass and wildflower props bend away from Neo (a shader uniform for the push amount, eased back).
  - They rustle with 2–3 leaf particles when Neo walks through.
  - Running through them throws a few more.
  - A `GrassPatch` node can scatter decorative tufts over an area for the yard.
- **Footsteps:** small dust puffs on dirt or wood, and grass flecks on grass. The material under Neo comes from the tile's custom data `ground` (needs a custom data layer on both tilesets).

### 5. Sitting (chairs and bed)
- **`Seat` component** (an `Area2D` on layer 8 with `interact`):
  - Exports: `sit_offset` (where Neo's feet go), `sit_facing`, and `kind` (`chair` or `bed`).
  - E walks Neo onto the seat and plays `sit_<dir>`. Any move input stands him up.
  - The house stools get Seats. The bed gets a Seat with `kind = bed`.
- **Bed:** holding E for 0.8 s while seated, or E again while seated, asks "Sleep?". Sleeping does this:
  - Fade to black.
  - `GameState.heal_full()`.
  - A hook for saving and for the day/night clock (stub for now).
  - Fade back in with Neo lying in bed, then he gets up.
- **Ari:** she reacts once per area when Neo sits (talks like `house_sit_bed`), and lands on the bed or table while he's seated.
- **Placeholder pose:** the idle frame lowered by 6 px, with the legs hidden behind the seat by y-sort order. It's replaced by the real `neo_sit_64x64.png`.

### 6. Moving fire
- **Forge fire:** a `FireEffect` node over the forge's fire opening:
  - A flame shader (wobble and colour cycling), masked to the fire region.
  - Rising ember particles.
  - A flicker synced with the existing `ForgeLight`.
- **Reuse:** it's reusable for torches and campfires.
- **Later:** a real 6-frame `forge_fire_anim` strip replaces the shader if Antigravity draws one.

## Build order (each one is tested and pushed on its own)
1. **Run:** the input action, Settings and the pause-menu row, the player run with placeholder anim and dust, and the Dash hook stub.
2. **Bottom dialogue box + portraits:** the speaker registry, placeholder portraits, Neo's lines, and `ari.json` rewritten with the 6 moods.
3. **Hit-effect materials + recoil:** tag every house prop and sandbox boulder or fence, and add `RECOIL`.
4. **Breakables:** add tall grass, bushes, pots and crates to the sandbox, with drops for Sols and a heart pickup (a minimal pickup scene).
5. **Tree sway + grass bending + footsteps:** add an oak, pines and grass patches to the sandbox.
6. **Sitting and sleeping:** the house stools and bed.
7. **Forge fire:** the shader and embers.

Every step gets a headless or rendered verify script, plus screenshots that are checked before pushing. `PROGRESS.md` is updated each time.

## Art brief for Antigravity (placeholders cover all of these until delivered)

| Asset | Path | Grid | Notes |
|---|---|---|---|
| Neo run | `assets/sprites/characters/neo_run_64x64.png` | 8 cols × 3 rows (down/up/right) | Same palette and anchors as walk. Body leans forward, cape trails, feet at y = 61. Needs socket anchors added to `neo_socket_anchors.json`. |
| Neo sit | `assets/sprites/characters/neo_sit_64x64.png` | 2 cols × 3 rows | Col 0 = sitting, col 1 = sitting with a small breath frame. Hips at a seat height of 14 px above the feet line. |
| Neo sleep | `assets/sprites/characters/neo_sleep_64x64.png` | 2 cols × 1 row | Lying in bed, seen from above, breathing. Drawn over the bed prop. |
| Portraits | `assets/sprites/portraits/{neo,ari}_portrait_64x64.png` | 6 cols × 1 row | Columns: neutral, happy, angry, surprised, sad, embarrassed. Bust, facing right (flipped in code), 1 px `#181822` outline, no background. |
| Forge fire | `assets/vfx/forge_fire_6f.png` | 6 cols × 1 row | Optional; the shader is the fallback. It covers the forge's fire opening region. |
| Hit particles | not needed | — | Generated in code. |

## Notes
- The master plan said Dash unlocks after Dungeon 1. That still holds, but Dash is now a **run upgrade** rather than a separate move, because running exists from the start. Update `neos_quest_master_plan.md` §3 when step 1 lands.
- Current dialogue code that will change: `scripts/autoload/dialogue.gd` (bottom box mode), `scripts/components/dialogue_book.gd` (speaker field), `scripts/companions/ari.gd` (mood mapping) and `data/dialogue/ari.json` (moods).
