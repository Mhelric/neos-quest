# Neo's Quest — Reference Techniques Library: *The Minish Cap* × *Moonstone Island*

> [!WARNING]
> **Status: PROPOSALS ONLY, NOT DECIDED (added 2026-11-28).** Nothing in this file is a final design decision, and nothing here overrides the master plan.
> - **Claude Code and Antigravity:** treat every `RT-…` item as a menu of options. Before you build any of them, **ask the user which option they want, suggest the one you'd pick and why, and wait for their answer.** Record the decision in the master plan (section 8 table) and in `PROGRESS.md`, not here.
> - When a technique conflicts with a locked rule in the master plan (scope caps, controls, art specs), the master plan wins. Flag the conflict to the user instead of quietly picking one.
> - Both games are **study references for techniques and feel only**. Never copy their code, maps, sprites or text into Neo's Quest.

**What this file is:** a breakdown of how the two reference games build their worlds, move their heroes, run their enemies and use their tools, with measured numbers where the data allowed it. Each technique ends in a proposal for Neo's Quest so you can decide quickly.

**How it was analysed (REA, 2026-11-28):**
- *The Minish Cap* (GBA, 2004): the `zeldaret/tmc` decompilation (player, enemy, item, room and collision C source) plus the REA ROM extraction (`REA/tmc_art/PREVIEW.md`). The GBA runs at **60 fps**, so speeds are given in px/frame and converted to px/s (×60). The screen is 240×160, and metatiles are 16×16 like Neo's.
- *Moonstone Island* (PC, 2023, Construct 3): the shipped `data.json` (object behaviours and their settings, layouts, event-sheet names), the `Data/*.json` design tables and the game's text, plus the REA atlas extraction (`REA/moonstone_art/PREVIEW.md`). Speeds are in px/s on a **640×400** view with 16×16 tiles.
- **Confidence tags:** **[measured]** = read directly from code or data. **[inferred]** = read from structure, names or object counts. **[known]** = established gameplay knowledge, not re-checked in code.

**Item IDs:** `RT-MOV` movement · `RT-TRV` traversal · `RT-WLD` overworld and level building · `RT-DGN` dungeons · `RT-ENM` enemies · `RT-TOOL` weapons and tools · `RT-SYS` supporting systems.

---

## 0. Executive summary: the 12 highest-value takeaways

| # | Takeaway | From | Proposal |
|---|---|---|---|
| 1 | Neo's 16 px walk (72 px/s) is already almost exactly Link's (75 px/s). The feel gap is in **state-based speed modifiers**, not the base speed. | TMC | RT-MOV-02 |
| 2 | The roll's speed curve and i-frames are **driven by animation frame flags**, so art and feel stay in sync. | TMC | RT-MOV-03 |
| 3 | Ledge jumps fire **automatically after pushing into the edge for 5 frames** (instantly while dashing), and Neo currently uses `[E]`. | TMC | RT-TRV-01 (decision) |
| 4 | Falling into pits and water uses **one shared "respawn at last safe tile + small damage + i-frames"** routine. | TMC | RT-TRV-04 |
| 5 | **Diving is a timed toggle** (2.0 s) on the roll button while swimming, matching Neo's planned Dive-Under. | TMC | RT-TRV-03 |
| 6 | Every enemy runs the **same 6-slot handler table** (tick, collision, knockback, death, stunned, grabbed by a tool). | TMC | RT-ENM-01 |
| 7 | Enemies are **leashed to a "home box"** from their spawn data and only target Neo on the **same collision layer** (height). | TMC | RT-ENM-02 |
| 8 | **Tools strip enemy defences** (Gust Jar pulls off Peahat propellers, and so on). Every tool is both a puzzle key and a combat answer. | TMC | RT-TOOL-01 |
| 9 | Moonstone builds its world from **hand-made island templates** placed on a **12×12 grid of difficulty rings**, then reskins them per biome and season. | Moonstone | RT-WLD-04 |
| 10 | **One layout, many tilesets:** 25 island tilesets share an identical 100×32 atlas layout, so any map works with any biome or season. | Moonstone | RT-WLD-03 |
| 11 | **Every Moonstone dungeon is built around one gimmick**, made of single-screen rooms (640×352). | Moonstone | RT-DGN-03 |
| 12 | **A companion grants passive traversal perks** (faster in rain, wind at your back, stealth), a cheap way to add variety. | Moonstone | RT-TRV-08 |

---

## 1. Movement feel (RT-MOV)

### 1.1 Measured numbers

| Value | *Minish Cap* [measured] | *Moonstone Island* [measured] | Neo 16 px today (`player_r0.tscn`) |
|---|---|---|---|
| Walk | 1.25 px/f = **75 px/s** (≈4.7 tiles/s) | **100 px/s** (8Direction max speed), accel and decel 1000 px/s² (top speed in 0.1 s) | **72 px/s**, accel 720, friction 900 |
| Walk with shield up / bow drawn | 0.75 px/f = 45 px/s (60 %) | — | `shield_move_speed` 30 px/s |
| Walk while charging the sword | 0.875 px/f = 52.5 px/s (70 %) | — | not modelled |
| Walk while using the Gust Jar | 0.5 px/f = 30 px/s (40 %) | — | — |
| Walk on fire (burning) | 3.0 px/f = 180 px/s (forced panic run) | — | — |
| Slope penalty | −0.3125 px/f on slope tiles | — | `StairSlope` reshapes velocity |
| Roll | starts at 2.0 px/f (120 px/s), +1/16 per frame, peaks at 3.0 px/f (180 px/s), then stops dead | — (no roll) | roll 135 px/s, ends at 35 % |
| Run / sprint | Pegasus Boots dash (fixed high speed, auto-run) [known] | Sprint with a stamina drain (`sprintDown/Left/Right/Up` animations) [inferred] | run 108, dash 165 px/s |
| Swim | 0.75 px/f = 45 px/s (60 px/s with the Swim Butterfly) | swim with flippers [inferred] | not built yet |
| Swim stroke burst (A) | 1.5 px/f = 90 px/s (105 with the Butterfly), decays by 4/256 px/f each frame | — | Swim-Dash (planned) |
| Ledge-jump forward speed | 1.0 px/f = 60 px/s, then a 6-frame landing lock | climb animation `upLedge` [inferred] | `LedgeEdge` hop |
| Movement directions | 8-way movement, 4-way facing (`Direction8FromAnimationState`) | 8Direction behaviour, mode 3 = 8 directions | 8-way movement, 4-way facing |

**Screen-relative pace:** TMC crosses its 240 px screen in about 3.2 s, Moonstone its 640 px view in 6.4 s, and Neo his 320 px view in 4.4 s. Neo sits between the two, so the current base speed is a sound middle ground.

### 1.2 Techniques

- **RT-MOV-01 — Near-instant acceleration.** [measured] Both games reach top speed almost at once (Moonstone in 0.1 s; TMC sets the speed directly with no ramp). Neo reaches it in 0.1 s (72/720), which already matches.
  - *Proposal:* keep it. Use acceleration only for "heavy" states (ice, swimming).
- **RT-MOV-02 — A state-speed table.** [measured] TMC chooses the walk speed every frame from one priority list: swimming → jumping → shield or bow → sword charge → Gust Jar → normal → burning.
  - *Proposal:* add a single `_speed_for_state()` in `Player` that reads a small table, for example walk 72, shield 43 (60 %), charging 50 (70 %), tool aiming 29 (40 %), swim 43, wade 58 (80 %).
  - *Ask the user:* should Neo walk while blocking at 60 % like Link, or stay rooted (the current 30 px/s with no shield-walk sheet)?
- **RT-MOV-03 — Animation-driven roll.** [measured] The roll's speed changes on specific animation frames: frame 0 sets the base, frame 1 accelerates, frame 2 bursts to 150 %, frame 3 stops. Invulnerability lasts while a frame flag is clear. That way the art defines both the timing and the i-frame window.
  - *Option A:* put `speed_scale` and `iframes` per frame in `data/neo_animations.json`.
  - *Option B:* keep the current time-based exports.
  - *Recommended:* A, since the data-driven animation loader already exists.
- **RT-MOV-04 — Roll interruptions.** [measured] The roll ends at once if Neo gets hit, starts falling or is grabbed. On ice he rolls in place, keeping his momentum.
  - *Proposal:* a roll that hits a wall should bounce Neo back with a thud and shake. TMC has a dedicated `PlayerBounce` state (forward 1.0 px/f, z 2.0). This is also how rolling into trees drops apples in Zelda.
- **RT-MOV-05 — Ground surfaces change movement.** [measured] TMC gives every tile a surface type: normal, pit, slope (V/H), ice, shallow water, deep water, swamp, conveyor ×4, ladder, auto-ladder, climb wall, dust, hole, button and minish door. The player looks it up each frame (`UpdateFloorType`).
  - *Proposal:* extend Neo's existing `ground` TileSet custom data into a `surface` enum covering at least `normal, shallow, deep, ice, swamp, conveyor_*, ladder, pit, slope`. It drives speed, footstep sound, particles and state changes from one place.

---

## 2. Traversal methods (RT-TRV)

### 2.1 Catalogue

| Method | *Minish Cap* (how it works) | *Moonstone Island* (how it works) | Neo's plan today |
|---|---|---|---|
| **Ledge drop** | Automatic: walk into a ledge tile for more than 5 frames (about 83 ms), or instantly while dashing. Collision turns off for a parabolic jump, then a 6-frame landing [measured] | `upLedge` / `climbing` animations [inferred] | Contextual `[E] Jump down` (`LedgeEdge`) |
| **Pits / holes** | Snap to the tile, fall animation, respawn at the last safe spot, −¼ heart, 32 i-frames (0.53 s). **Some pits lead to the room below** (`PL_PIT_IS_EXIT`) [measured] | — | not planned |
| **Deep water (no gear)** | Drown → respawn, the same routine as pits [measured] | "Can't fly here! Try using flippers to swim." [measured text] | Energy-drain swim, drown at 0 |
| **Swimming** | With Flippers: 45 px/s, an A-stroke burst that decays, and a Swim Butterfly upgrade (+33 %) [measured] | Flippers, and you can catch fish while swimming with a perk [measured text] | Energy-limited swim + Swim-Dash |
| **Diving** | Press B while swimming → dive for 120 frames (2.0 s): sprite goes underwater, ignores surface hits, then auto-surfaces [measured] | — | Dive-Under (Region 3) |
| **Shallow water** | Its own surface type (wading) [measured] | — | Wading, slower |
| **Ladders / climb walls** | Surface types `LADDER`, `AUTO_LADDER`, `CLIMB_WALL`; a dedicated `PlayerClimb` state [measured] | `climbing` animation [inferred] | not planned |
| **Stairs** | `PlayerUseStairs` state (scripted walk + room change) [measured] | — | Front stairs + `StairSlope` |
| **Jump / glide** | Roc's Cape: jump over pits, and glide when combined with a dash [known]; a cape frame state exists in code [measured] | Glider, broom and balloon: take off from an island edge facing the sky; **wind** speeds or slows you; not allowed in dungeons or temples [measured text] | not planned (Skavian later) |
| **Dash** | Pegasus Boots: auto-run, breaks objects, cancels the ledge delay [measured/known] | Sprint (costs stamina) [inferred] | Run (free) + Dash (Energy, after Dungeon 1) |
| **Size shift** | Minish portals shrink Link, so the same rooms are replayed as giant mazes (Minish Paths, cracks, rafters) [known/inferred: 4 Minish-only area groups, 9+18+10+… rooms] | — | Ari's Whisp control mode is the closest equivalent |
| **Grapple / pull** | — (Cane of Pacci flips; Mole Mitts dig) [known] | — | Vine-Hookshot |
| **Placed bridges** | — | Craft and place bridges to cross water ("Place bridges to cross water.") [measured text] | — |
| **Teleport** | Ocarina warps to Wind Crests [known] | **Warp Whistle:** once per day to discovered Warp Stones, later upgraded to unlimited (*Song of Stones*). **Aimed short-range teleporter** tool (hold to aim). Blocked inside temples [measured text] | Skavian Feather Flute between Save Statues |
| **Moving platforms** | Floating platforms (`floatingPlatformManager`) [measured] | `dungeonPlatform` on a path/track (MoveTo 40 px/s, pauses) [measured] | — |
| **Wind / current zones** | Fortress/Palace of Winds updrafts [known] | `dungeonWindBlower` / `dungeonWindArea` push the player [measured] | Strong currents (Region 3) |
| **Conveyors / ice / swamp** | Surface types with their own movement [measured] | — | — |
| **Companion perks** | — | The spirit following you gives a passive overworld perk (see RT-TRV-08) [measured text] | Ari's light and hints |

### 2.2 Proposals

- **RT-TRV-01 — Ledge drop: automatic or contextual? (decision needed)**
  - TMC drops you automatically after a short push. The master plan chose `[E]` so players don't fall off cliffs by accident in combat.
  - *Option A:* keep `[E]` (current).
  - *Option B:* TMC-style auto-hop after pushing for about 0.1–0.15 s, with no hop while Neo is in `SLASH`/`SHIELD`/`HURT`.
  - *Option C (hybrid):* both. `[E]` hops at once, and pushing for 0.25 s also hops.
  - *Recommended:* C. It keeps the safety rule and adds the Zelda flow.
- **RT-TRV-02 — Pits as level-design tools.**
  - Add `surface = pit` tiles: fall, respawn at the last safe tile, ½ heart.
  - Mark some pits with `pit_exit = <scene/spawn>` so falling leads to a lower floor, which is the classic Zelda dungeon trick and costs almost no new code.
  - *Ask the user:* do pits belong in Neo's dungeons (they don't appear in the master plan yet)?
- **RT-TRV-03 — Swim-Dash and Dive tuning from TMC.**
  - Swim at 60 % of walk, and press A for a burst at 125 % of walk that decays over about 0.4 s.
  - Dive on the roll button: lasts 2.0 s, auto-surfaces, and has invulnerability only against surface projectiles.
  - These map 1:1 onto the planned `SWIM`, `SWIM_DASH` and `DIVE` states, so it's mostly a tuning decision. The Energy cost replaces TMC's lack of a limit.
- **RT-TRV-04 — One "safe respawn" routine.**
  - TMC reuses `RespawnPlayer()` for pits, drowning and lava, each with a small damage value and 32 i-frames.
  - *Proposal:* one `Player.respawn_safe(damage_half_hearts)` used by `DROWN_RESPAWN`, pits, lava, and any future "void". `last_safe_pos` updates only on `surface = normal` tiles that Neo has stood on for more than 0.2 s.
- **RT-TRV-05 — Wind as a traversal modifier.**
  - In Moonstone, wind direction changes flight speed, and a perk makes the wind always blow at your back.
  - *Proposal for Region 4 (Cloudcrest):* `WindZone` areas that add a constant velocity, both on foot and in the Cyclone Boomerang's path.
  - *Ask the user:* only in Region 4, or as weather everywhere?
- **RT-TRV-06 — Limited-use fast travel that upgrades.**
  - Moonstone's Warp Whistle works once a day, and a later song makes it unlimited.
  - *Option A:* Skavian is unlimited as soon as it's unlocked (current).
  - *Option B:* the Feather Flute starts with a few charges that refill at a Save Statue, and the Wingard quest finale makes it unlimited.
  - *Recommended:* A, because Neo has no day-based economy to hang a daily limit on. B is listed only for completeness.
- **RT-TRV-07 — Placeable or growable bridges.**
  - Moonstone lets you build bridges. The Neo equivalent fits the Florakin theme: **seed-bridges.** The Vine-Hookshot or Staff grows a vine bridge across a marked water gap, as a permanent shortcut flag.
  - *Ask the user:* do you want player-made shortcuts at all, or should every shortcut be hand-placed?
- **RT-TRV-08 — Companion-granted passive perks.**
  - Moonstone's following spirit grants one perk (movement +20 % in rain, wind at your back, wild spirits can't see you, a warp-whistle second use, +2 tiles pickup range, stamina drains 10 % slower, and so on).
  - *Neo version:* Ari learns small passive perks from Racial Bonds, for example "Florakin bond: grass drops more Sols", "Serene bond: −15 % swim Energy drain", "Grimalkin bond: enemies notice Neo later".
  - Pick **one active perk at a time** at a Save Statue. This adds build variety without the charm grids the master plan rules out.
  - *Ask the user:* does this cross the "No Equipable Charm/Rune Grids" guardrail? (It's a single slot, not a grid.)
- **RT-TRV-09 — A traversal state machine like TMC's.**
  - TMC's player has more than 30 actions: normal, fall, bounce, item-get, jump, drown, portal, push, pull, lava, roll, in-hole, climb, stairs, parachute, minish, sleep, and so on.
  - Each action is its own small `Init` + `Update` pair, chosen by `action`/`subAction`.
  - *Proposal:* keep Neo's single `State` enum, but give each traversal state its own `_enter_x()` / `_update_x()` pair with no shared flags. That is how TMC avoids flag soup.

---

## 3. Overworld and level construction (RT-WLD)

### 3.1 *The Minish Cap*: hand-authored areas and rooms [measured]

- **Structure:** 92 areas containing **603 rooms**.
  - The overworld uses a few large rooms per area (Hyrule Field has 10). Inside them the camera scrolls freely and clamps at the edges, and crossing a room edge triggers a scroll transition.
  - There are many tiny interiors and caves: house interiors 13–21 per group, 24 generic caves, 18 Minish cracks.
- **Two BG layers + a top layer:** metatiles are 16×16, built from four 8×8 tiles with per-tile flips and palettes. There is a *bottom* layer (ground) and a *top* layer (canopies and roof edges Link walks behind).
- **Two collision layers:** entities carry `collisionLayer`, so bridges and raised walkways stack over ground paths. Enemies only "see" Neo when the layers overlap.
- **Room property lists:** each room has a property list holding entity lists (enemies, objects, NPCs, managers), **tile entities**, and per-room init and state-change callbacks.
- **Tile entities:** cheap markers placed on tiles: room-visit marker, small chest, big chest, bombable wall, sign, hint trigger, music setter, darkness, destructible tile, *grass drop-table changer*, location changer. These give data-driven secrets with almost no per-room code.
- **Flags drive changes:** room state changes (`sub_StateChange_…`) read world flags to swap tiles, open paths or change NPCs. The world changes by story beat, not by separate maps.
- **Managers** handle cross-cutting room logic as small reusable objects: bombable walls, bridges, holes, falling items, light levels, waterfall bottoms, rolling barrels, tile puzzles, secret triggers, weather, steam overlays and so on (about 60 of them).

### 3.2 *Moonstone Island*: templates on a grid [measured]

- **The world** is a single 28800×28800 px layout = a **12×12 grid of 150×150-tile cells**.
- **`worldGrid.json`** gives each cell a ring value from **0 (centre/home) to 5 (outer edge)**, so difficulty and spirit level grow with distance from home. The home cell is tagged `earth`.
- **`islandTemplatesArray.json`** holds **94 hand-made island templates** (150×150 tilemaps). Each has a name ("Mighty Mountain", "Short Stack", …), a size class (L/M/S) and an allowed biome list (`earth, water, poison, electric, fire, dark`).
- **World generation** fills grid cells with templates, picks a biome, then stamps one of the **25 identical-layout biome×season tilesets** onto the template.
  - Resources (trees, rocks, grass), spawners, temples and dungeon entrances are placed from object pools (the `WorldGeneration` layout holds about 430 grass, 146 trees, 89 town objects and the temple exteriors as source stamps) [inferred].
- **Mines:** `minesArray.json` holds **100 hand-made mine floors** (85×47 tiles), picked at random when a mine opens. A mine closes for good once looted (one mine per island; perks add more).
- **Animated tiles** come from a data table (`animatedTiles.json`: start tile, end tile, block width). No per-tile animation setup in the editor.

### 3.3 Proposals

- **RT-WLD-01 — Tile entities for secrets.** Add a `TileMarker` scene (or TileSet custom-data layer) for `small_chest`, `bombable_wall`, `dig_spot`, `grass_drop_table`, `music_zone`, `darkness_zone` and `hint_zone`. Levels place markers and one shared loader spawns the behaviour. This plugs straight into the existing `Breakable` / `Pickup.drop_from_table()`.
- **RT-WLD-02 — Two-layer world for bridges and walkways.** Neo already has `terrain_height()` 0/1/2 and same-level hit rules. Formalise it as TMC's `collision_layer` (`ground`, `raised`) so a bridge can pass over a path and both stay walkable. Enemies, projectiles and sight already respect `Level.height_of()`, so this mostly needs to be written down as the rule.
- **RT-WLD-03 — One atlas layout for all biome, season and day/night variants.** Moonstone's 25 tilesets are pixel-for-pixel the same layout, with tile 2300 meaning "waterfall top" in all of them.
  - *Proposal:* lock `overworld_cliffs_16px.png` / canopy / ground atlases to a **fixed slot layout**. Each region then becomes a palette/tileset *swap* on the same `OverworldTerrain` maps.
  - This also covers "corrupted" versions of regions (story-state reskins) and night variants for free.
  - Antigravity should keep slot positions identical across every region atlas.
- **RT-WLD-04 — Procedural or hand-made? (decision needed)** The master plan's six zones are hand-authored. Moonstone shows a middle path:
  - *Option A (current):* fully hand-made zones with `OverworldTerrain` grids.
  - *Option B:* hand-made zones **plus** small hand-made "pocket" templates (glades, caves, shrines) that are placed procedurally into fixed slots. That suits optional Memory Shard caves and dig caves.
  - *Option C:* Moonstone-style procedural world. This conflicts with the hand-placed, 100 %-completion design and isn't recommended.
  - *Recommended:* A for the main path. Consider B only for optional side caves, if content time is short.
- **RT-WLD-05 — Flag-driven room states instead of duplicate scenes.** Like TMC's per-room state callbacks, each `Level` could have `_apply_story_state()`, run on load, that reads `GameState` flags to swap tiles or props (bridge repaired, blight cleared, Crownhaven grows as travellers arrive). One scene per place, many states.
- **RT-WLD-06 — Data-table tile animation.** Use a JSON table (`start_tile, frames, block_width, fps`) like `animatedTiles.json` to drive waterfall, shore and foam animation in `OverworldTerrain`, instead of hand-making `TileSet` animations per tile.
- **RT-WLD-07 — Difficulty rings for the semi-open hub.** Moonstone ties danger to distance from home. For Regions 2–4 (any order), consider scaling enemy variants by **number of Regalia held**, not distance, so whichever region comes second feels harder.
  - *Ask the user:* do you want order-adaptive difficulty, or a fixed difficulty per region?

---

## 4. Dungeon design (RT-DGN)

### 4.1 *The Minish Cap* dungeons [measured room counts, known structure]

| Dungeon | Rooms (decomp) | Item found → its main use |
|---|---|---|
| Deepwood Shrine | 20 (+1 entry, +1 boss) | Gust Jar → suck up webs, pull things, steer lily pads |
| Cave of Flames | 18 (+2 boss) | Cane of Pacci → flip enemies, launch from holes, flip tiles |
| Fortress of Winds | 26 (+5 outer) | Mole Mitts → dig through soft walls |
| Temple of Droplets | 41 | Flame Lantern → melt ice, light torches, light the way |
| Palace of Winds | 51 | Roc's Cape → jumping and gliding platforming |
| Dark Hyrule Castle | 60 | Everything; the Four Sword clone puzzles |

- **The pattern:** each dungeon grows in size, the item is found mid-dungeon, and the second half and the boss need that item.
- Small keys, a big key, a map and a compass, with secret rooms found through Kinstone fusions or bombable walls.
- Room logic is handled by managers: `tilePuzzleManager`, `bombableWallManager`, `lightLevelSetManager`, `holeManager`, `bridgeManager`, `fightManager` (doors lock until the room is clear), `secretManager`, `rollingBarrelManager` and so on.

### 4.2 *Moonstone Island* dungeons [measured object counts]

- **There are 30 dungeon layouts** (`Dungeon1`–`Dungeon30`), mostly 3200×1760 px = a grid of **single-screen rooms** at 640×352 (40×22 tiles). That works out to about 9–25 rooms each, judging by the `dungeonTiles` tilemap count.
- **One headline gimmick per dungeon**, repeated with escalation:

  | Dungeon | Main element |
  |---|---|
  | D4 / D8 / D18 | falling blocks (about 100–200 per dungeon) |
  | D23 | spike traps (144) |
  | D20 / D22 | teleport pads (35–43) |
  | D21 / D25 | dart turrets with floor triggers |
  | D19 | moving platform tracks |
  | D15 | fake walls |
  | D3 / D4 | wind blowers |
  | D27–D30 | spirit spawners (combat gauntlets) |

- **Shared parts:** buttons/switches, pillar doors, vine doors (cut to open), open doors, treasure chests (loot tables `dungeon`, `dungeon_ultra`, `dungeon_boss`), a **Guardian** with line-of-sight (100 px), light spots and a *DungeonSecret* bonus layout.
- **Other dungeon-like spaces:** four elemental temples with large hand-made layouts (Earth 3200×4000, Water 3200×3200), each with one theme mechanic (Electric: 191 pillars + moving platforms; Water: waterfalls + solid barriers).
- **Infinidungeon:** a single 640×400 screen that appears to re-roll its contents for endless runs [inferred].

### 4.3 Proposals

- **RT-DGN-01 — The "one tool, three acts" dungeon arc (TMC).** For every dungeon:
  1. Rooms that teach the region's weapon.
  2. The Gimmick Tool chest at about 45 % of the way through.
  3. Rooms that use the tool in at least 3 different ways: puzzle, traversal, combat.
  4. A boss whose weak point needs the tool.

  This already matches the master plan's table. Write it down as a checklist per dungeon.
- **RT-DGN-02 — Dungeon size budget.** For a solo developer and a 24 h total:
  - *Option A:* TMC-style growth: D1 about 12 rooms, D2–D4 about 16–20, D5 about 24, Castle about 30.
  - *Option B:* a flat 12–16 rooms each.
  - *Recommended:* A, scaled down from TMC's 20 → 60.
- **RT-DGN-03 — Single-screen rooms on a grid (Moonstone).** Build dungeon rooms as **20×11-tile single-screen rooms** (Neo's exact 320×180 view) with door slots at fixed positions, and a camera that snaps or scrolls per room.
  - Rooms then become reusable **room templates**, much faster to build, test (`verify_*` per room) and rearrange.
  - Big set-piece rooms can be 2×1 or 2×2 screens.
  - *Ask the user:* is a snapping room camera in dungeons OK (the overworld keeps smooth scrolling)?
- **RT-DGN-04 — A dungeon parts kit, built once and reused everywhere.** From both games: `FloorSwitch` (weighted or one-shot), `LockedDoor` (small key / big key / room-clear / switch), `CrackedWall` (bomb or axe), `SpikeTrap` (timed), `DartTurret` + `PressurePlate`, `MovingPlatform` (path + pause), `FallingBlock`, `WindBlower`, `TeleportPad` pair, `PushBlock`, `Torch` (lit and unlit), `FakeWall`, `Chest` with a loot table.
  - Each gets `@export` tuning and a test, so every dungeon is just placement.
- **RT-DGN-05 — "Fight rooms."** TMC's `fightManager` seals the doors until every enemy in the room is defeated. That's a one-script feature that adds tension and makes it easy to gate rewards.
- **RT-DGN-06 — Optional replay dungeon.** Moonstone's Infinidungeon and secret dungeon show that a small re-rolling challenge space is cheap to make.
  - *Possible post-game:* "Prism Trials" (random 1-screen combat rooms) for Star Ore farming. **Out of v1.0 scope unless the user adds it.**

---

## 5. Enemy behaviour (RT-ENM)

### 5.1 *The Minish Cap* architecture [measured]

- **One handler table per enemy,** with 6 slots: `OnTick` (its action state machine), `OnCollision`, `Knockback` (usually the shared `GenericKnockback`), `OnDeath`, `Confused`/stunned (usually the shared `GenericConfused`), and `OnGrabbed` (when the Gust Jar or a similar tool grabs it).
  - An enemy file mostly just writes its own `OnTick` actions and reuses shared handlers for the rest.
- **Home box (leash):** each enemy spawns with a rectangle (`home x/y + half-width/height × 8`) and checks "am I inside my box?" and "is the player inside my box?". Outside it, it turns back toward the box centre. This keeps every enemy near its post with no pathfinding.
- **Targeting filter:** the player can't be targeted while busy, drowning, falling, hidden, frozen, in a minecart, climbing or in a hole. Some enemies target only Minish Link. Distance checks also require **the same collision layer**.
- **Variant tables:** behaviour tweaks are small per-type tables. For example, the Octorok's walk duration is chosen from `{30, 60, 60, 90}` frames, and its spit chance varies by `type`. The golden and boss variants reuse the same file.

### 5.2 Archetypes worth borrowing [measured actions / known behaviour]

| Archetype | Behaviour loop | Neo equivalent / idea |
|---|---|---|
| **Octorok** | Pause 24–80 f → walk in a random or homeward direction for 30–90 f → if facing Neo, roll a spit chance and shoot a rock → pause | Peapod already does this; add the **"only shoot when facing" rule** and the home box |
| **Keese** | Sleep → start flying → fly a wavy path → rest → loop | Night-only Loomwing pests or cave bats |
| **Peahat** | Fly → charge at the target → a tool knocks its propeller off → stunned, grounded → repairs itself | **"Strip the defence" enemy** for the Vine-Hookshot (yank its leaf shield, then it's vulnerable) |
| **Chuchu** | Hops; jumps at the player; the electric variant must be stunned first [known] | Elemental slime for Regions 2–5 (fire one only after Ember Bomb, and so on) |
| **Rope** | Wanders; when lined up on Neo's row or column, charges in a straight line [known] | Canyon Howler wolves, a straight-line charge |
| **Spear Moblin** | Patrols; spots you → charges with the spear [known] | Goblin Raider (Region 1 Goblins) |
| **Darknut** | Shield guard; telegraphed swings; open after a blocked strike [known] | Corrupted Royal Guard (Castle) — a parry check |
| **Like Like** | Swallows the player and **steals the shield**; kill it to get the shield back [measured action names] | Fits the *Money-Snatcher* idea: a "Shield-Snatcher" in the Castle |
| **Tektite** | Hops at random, then toward you [known] | Region 2 lava hoppers |
| **Wallmaster** | Drops from above → sends you back to the dungeon entrance [known] | Night-only Shadow Hand in the Dual-Sanctum |

### 5.3 *Moonstone Island* wild-spirit overworld AI [measured]

- **Vision:** line-of-sight **chase 140 px (360°)**, **food lure 140 px**, pathfinding sight 200 px. The `MoveTo` behaviour handles patrols (`patrolSpeed`, `lastMovingAngle`).
- **Personality flags:** `isAfraidOfPlayer` (runs away), `isFriendly`, `hasBeenSeen`, `isShiny` (rare palette), `isMiniboss`, `isBoss`, `biome`, party leader + 2 members.
- **Perks that change AI:**
  - *Intimidating Presence:* spirits below your level run from you.
  - *Invisible Ivy:* wild spirits can't detect you.
  - Food items lure them.
- **Spawners** (`wildSpiritSpawner`) put roaming groups in place, and spirits persist across visits.
- **Contact starts a turn-based card battle.** That's out of scope for Neo; only the overworld AI rules transfer.

### 5.4 Proposals

- **RT-ENM-01 — Enemy base class with handler slots.** Make `EnemyBase` (`scripts/enemies/enemy_base.gd`) with overridable `_on_tick`, `_on_hit`, `_on_knockback` (shared default), `_on_death` (shared default: Sols drop + puff), `_on_stunned` (shared default), and `_on_tool_grab(tool)` (default: ignore).
  - The Peapod becomes its first subclass, and each new archetype is about 100–150 lines.
- **RT-ENM-02 — Home box + same-height targeting.** Add `@export var home_rect: Rect2` (set from the spawn point) and `func target_in_reach()`, which checks the home box + `Level.height_of()` + Neo's targetable state (not in `LEDGE_HOP`, `DIVE`, `DROWN_RESPAWN`, cutscenes).
- **RT-ENM-03 — Data-driven variants.** One `EnemyData.tres` per variant (speeds, pause range, shot chance, hp, element, night-only, palette). This hits the master plan's "20 archetypes reused with elemental/nocturnal variants" with no new scripts.
- **RT-ENM-04 — Tells before every attack.** TMC enemies always stop and face Neo (Octorok "faces player" check, Peapod `AIM_WINDUP`) before firing. Make "≥ 0.35 s readable tell" a rule for every Neo enemy and boss attack.
- **RT-ENM-05 — Stealth and lure rules (from Moonstone).** Give enemies a sight cone/radius and a "noticed" exclamation bubble (Moonstone has `wildSpiritExclamation`).
  - *Options:* night lowers enemy sight, Grimalkin bond lowers it further, and food or Sols on the ground lures Goblins.
  - *Ask the user:* do you want light stealth in Neo's Quest at all?

---

## 6. Weapons and tools (RT-TOOL)

### 6.1 *The Minish Cap* items [measured from file list + known use]

| Item (`src/playerItem/…`) | Combat use | Traversal / puzzle use | Movement penalty while used |
|---|---|---|---|
| Sword (+ Spin, Dash Sword, Sword Beam, Four Sword clones) | Main damage; charge = spin attack | Cut grass/bushes, hit switches, clones press multiple switches | 70 % speed while charging |
| Shield | Block and reflect | Deflect beams | 60 % speed |
| Gust Jar | Pull small enemies, strip propellers and shields | Suck webs/dust, pull items, propel lily pads (`GustBig` = fire the held object back) | 40 % speed |
| Cane of Pacci | Flip enemies over (stun) | Flip holes into launchers, flip pots | — |
| Boomerang | Stun, collect pickups | Hit far switches | — |
| Bombs | Damage | Break cracked walls | — |
| Bow | Ranged damage | Hit eye switches | 60 % speed |
| Lantern | — | Light torches, light dark rooms, melt ice | — |
| Bottle | Heal | Hold water, fairies | — |
| Roc's Cape | Jump over attacks | Jump pits, glide | — |
| Pegasus Boots | Dash-sword charge | Dash, break things, long ledge leaps | — |

### 6.2 *Moonstone Island* tools [measured from animations and data]

- **Tool animations on the player paper doll:** axe, hammer, hoe, scythe, brush, watering, fishing cast, wand, boomerang, glider/balloon/broom take-off and fly, warp whistle, pickup, place.
- **Stamina** is the shared cost for tool use, sprinting, swimming and flying. At 0 you faint ("I'm out of Stamina!"). It refills from Ando Trees, healing pools, food, sleep and battle perks.
- **Boomerang:** a `Rotate` behaviour at 1200°/s + `MoveTo` along a curved path, so it's a tween-driven throw, not physics.
- **Quick Wheel** (radial selector) + an equipped-tool slot, so many tools are usable without menus.

### 6.3 Proposals

- **RT-TOOL-01 — Every weapon and tool needs 3 uses.** Check each of Neo's 5 Core Weapons and 5 Gimmick Tools against TMC's matrix: **one combat use, one puzzle use, one traversal use**.
  - The master plan already mostly does this (the Spear vaults, the Bow hits eye-switches, the Gust Jar propels rafts).
  - Add a column to the master plan's section 3 table to confirm all three for each item.
- **RT-TOOL-02 — The tool counters an enemy defence.** Each region's tool should have at least one enemy whose defence it removes. For example: Vine-Hookshot yanks Peapod leaf shields (already planned), Ember Bomb-Censer cracks Lithorn armour, the Gust Jar pulls Serene bubble-shields, the Cyclone Boomerang grounds flyers, and the Prism Lantern reveals shadow enemies.
- **RT-TOOL-03 — Movement penalty while using a tool.** Use TMC's percentages: 70 % while charging, 60 % while aiming the Bow or Spear, 40 % while channelling the Gust Jar or Staff. It makes tools feel weighty for free (RT-MOV-02).
- **RT-TOOL-04 — Quick Wheel for 5 tools.** Moonstone's radial wheel (hold LT/Q) suits 5 weapons + 5 tools better than cycling with `switch_item`.
  - *Option A:* cycle (current).
  - *Option B:* a radial wheel on hold, with a tap to cycle.
  - *Recommended:* B once there are 4 or more items. *Ask the user* before changing controls.
- **RT-TOOL-05 — Tween-driven projectiles.** Throws such as the boomerang, arcing Ember cores and the hookshot head read better as authored tweens or curves with hit checks along the way (Moonstone) than as physics bodies. It's also easier for AI agents to tune with exported curves.
- **RT-TOOL-06 — One resource for "everything costs".** Moonstone's Stamina and Neo's Energy Bar are the same idea. Keep Neo's design (auto-recharge, no softlock) and **don't** add Moonstone's faint-at-zero penalty on land. Only swimming should punish an empty bar (already planned).

---

## 7. Supporting systems worth noting (RT-SYS)

- **RT-SYS-01 — Loot tables as `[chance %, min, max]` per item** (Moonstone `loot.json`: dungeon, dungeon_ultra, dungeon_boss, mine, buried…). Neo already has `data/drop_tables.json`; adopt the same three-number format for chests so designers can read it at a glance.
- **RT-SYS-02 — A one-file text/strings table.** Moonstone keeps all UI and description text for every language in one `strings.json`, keyed like `ability_Log Jog`. Neo's dialogue JSONs are per speaker. Consider a `data/strings.json` for UI text now, so a later Android/PC localisation isn't a rewrite.
- **RT-SYS-03 — Hint layer.** TMC has an `ezloHintManager` and hint tile entities, so the companion speaks when you stand in certain spots. That maps directly to Ari's tsundere hints: a `HintZone` marker + a dialogue key + "only once" or "after N seconds stuck".
- **RT-SYS-04 — Paper-doll layering for NPC variety.** Moonstone builds the player from 4 layers (legs, torso, head, hat/hair) and recolours skin and hair with key colours + a ReplaceColor shader. Neo uses socket weapons already. For **Crownhaven's migrating crowds** (13 races), a 2–3-layer paper-doll NPC with recolour keys could make many townsfolk from few sheets.
  - *Ask the user:* only for background crowd NPCs?

---

## 8. Open questions for the user (agents: ask these before building)

1. **Ledge drop:** keep `[E]`, use TMC auto-hop, or both (RT-TRV-01)?
2. **Shield-walk:** walk at 60 % while blocking (needs a shield-walk sheet) or stay rooted (RT-MOV-02)?
3. **Pits** in dungeons, including pits that drop to a lower floor (RT-TRV-02)?
4. **Dungeon camera:** snap per single-screen room, or scroll smoothly (RT-DGN-03)?
5. **Dungeon size budget:** growing (12 → 30 rooms) or flat (12–16) (RT-DGN-02)?
6. **Ari's passive perks** from Racial Bonds, one active slot (RT-TRV-08), or does it cross the no-charms guardrail?
7. **Procedural pockets** for optional caves (RT-WLD-04 Option B), or everything hand-made?
8. **Order-adaptive difficulty** for Regions 2–4 (RT-WLD-07)?
9. **Light stealth** (sight cones, lures) (RT-ENM-05)?
10. **Quick Wheel** instead of cycling items (RT-TOOL-04)?
11. **Wind zones:** only Region 4, or weather everywhere (RT-TRV-05)?
12. **Player-made shortcuts** (vine bridges) (RT-TRV-07)?
13. **Paper-doll crowd NPCs** for Crownhaven (RT-SYS-04)?

---

## 9. Suggested build order (only after the user approves the items)

This order matches the master plan's phases and puts the cheapest high-value systems first.

1. **Phase 1R/2 foundations:** RT-MOV-02 (speed table) · RT-MOV-05 (surface enum) · RT-TRV-04 (safe respawn) · RT-ENM-01/02/03 (enemy base, home box, data variants) · RT-WLD-01 (tile markers) · RT-WLD-06 (animated-tile table).
2. **Phase 2 (Region 1 + Vine Shrine):** RT-TRV-01 (ledge decision) · RT-TRV-03 (swim and dive tuning) · RT-DGN-01/03/04/05 (dungeon arc, room grid, parts kit, fight rooms) · RT-TOOL-01/02 (Vine-Hookshot's three uses + Peapod shield strip) · RT-SYS-03 (Ari hint zones).
3. **Phase 3 (Regions 2–5):** RT-WLD-03 (shared atlas layout for region and season swaps) · RT-WLD-05 (flag-driven room states) · RT-TRV-05/06/07/08 · RT-TOOL-03/04/05 · RT-ENM-05 · RT-SYS-04.

---

*Evidence locations (local, not in the repo):* `REA/tmc_art/PREVIEW.md`, `REA/moonstone_art/PREVIEW.md`, `REA/tools/tmc_extract.py`, `REA/tools/moonstone_extract.py`. The TMC numbers come from the public `zeldaret/tmc` decompilation (`src/player.c`, `src/playerUtils.c`, `src/enemy/*.c`, `src/code_08049DF4.c`, `include/room.h`). The Moonstone numbers come from the shipped `package.nw` → `data.json` and `Data/*.json`.
