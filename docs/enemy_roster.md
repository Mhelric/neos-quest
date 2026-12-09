# Enemy Roster: the 20 Base Archetypes

> [!NOTE]
> **Status: roster decided 2026-12-09.** The user kept all 20 types, counted the Sol-Snatcher thief within the 20, and asked for new, creative names, all given below.
> - **Dracons stay friendly** (decided 2026-12-09): no ordinary Dracon enemies; the Dracon Flame-Berserker mini-boss is the only hostile Dracon.
> - **Still pending (engine):** the code behind the roster, RT-ENM-01 / 03 / 04 in master plan section 8B.
> - The **Peapod** keeps its name, because the lore, the boss *Mother Peapod* and the existing code already use it.

The master plan allows **20 base enemy archetypes**, reused across regions as elemental and nocturnal variants with small AI changes. This file is the roster.

## Design rules

- **One archetype means one behaviour loop.** Variants change only data: stats, element, palette and night-only flags. Each variant gets its own `EnemyData.tres` (RT-ENM-03).
- **Every dungeon tool has at least one enemy that it counters**, and each region has an enemy that teaches its new weapon or tool.
- **Friendly races are never generic enemies.** Florakins, Loomwings, Lithorns, Dracons, Serenes, Wingards, Howlers, Grimalkin and the Elves are allies or bond races. Hostile humanoids come only from Goblinkind, the corrupted Royal Guard, rogue Aetherforged constructs and Dark-Elf outlaws. Everything else is corrupted wildlife or Eclipse spawn.
- **Sizes follow master plan section 5:** 16×16 for critters and 32×32 for the rest. Bosses and mini-bosses are separate and already named in master plan section 4.
- **Readable tells:** every attacker winds up for at least 0.35 s before it attacks (RT-ENM-04).

## The roster

| # | Name | What it is | Home | Size | Behaviour loop | Counter / what it teaches | Variants |
|---|---|---|---|---|---|---|---|
| 1 | **Peapod** *(exists)* | Corrupted wild seed-pod, cousin of the Florakins | R1 Florawood | 32 | Wanders → pauses → spits a seed only when facing Neo | Shield parry reflects the seed. The Vine-Hookshot strips the Husk-Guard's leaf shield | **Husk-Guard Peapod** (R1 dungeon), **Cinderpod** (R2), **Moonspore Peapod** (R5, night) |
| 2 | **Snagtooth Lancer** | Goblin spear-runner | R1; roads everywhere | 32 | Patrols → spots Neo → "!" → straight spear charge | Sidestep or roll the charge. The hookshot yanks it off balance | **Snagtooth Clubber** (R2), **Snagtooth Torchbearer** (night) |
| 3 | **Mallow** (elemental jelly family) | Wobbly jelly blob that splits when hit | R1, then every region | 16 | Hops → leaps at Neo → splits once when hit | Sword basics. Each elemental Mallow needs its region's tool first | **Mossmallow** (R1), **Embermallow** (R2, bomb first), **Tidemallow** (R3, Gust Jar inhales it), **Stormmallow** (R4, boomerang stun), **Duskmallow** (R5, Lantern) |
| 4 | **Nightflit** | Leathery cave flyer | Caves; overworld at night | 16 | Hangs asleep → wakes near Neo → flies a wavy path → rests | Timing your swings. Arrows and the boomerang knock it down | **Cave Nightflit** (R1), **Cinderflit** (R2), **Gloomflit** (night only, all regions) |
| 5 | **Rootgnasher** | Burrowing thorn-beast | R1 woods, R2 ash fields | 32 | Tunnels under the ground (leaves a dirt trail) → bursts up under Neo → sits exposed | Read the trail and hit it while it's exposed. In R2, a bomb dropped in its hole flushes it out | **Rootgnasher** (R1), **Ashgnasher** (R2) |
| 6 | **Clinkerback** | Slag-armoured rolling beetle | R2 Pyrecrag | 32 | Slow walk → curls up → rolling shell charge | The axe cracks its shell; the sword bounces off with `RECOIL` | **Obsidian Clinkerback** (R2 dungeon), **Coralback** (R3) |
| 7 | **Scorchtoad** | Lava toad that leaves embers | R2 lava fields | 16 | Random hops → hops toward Neo → leaves a short ember patch where it lands | Dodge the landing zone and roll through the gaps | **Scorchtoad** (R2), **Rimetoad** (R3 caves, frost spray) |
| 8 | **Brimstone Gullet** | Vent-dwelling jaw | R2 vents and dungeon | 32 | Hides in a vent → opens its jaw → fire cone → stays open | Throw an Ember Bomb into the open jaw | **Brimstone Gullet** (R2), **Tar Gullet** (Castle sewers) |
| 9 | **Bilge-Bomber** | Hobgoblin dock grenadier | R3 docks and ruins | 32 | Keeps its distance → lobs fused bombs → backs off | The Gust Jar blows the bomb back at it; the spear's reach catches it | **Bilge-Bomber** (R3), **Gulch-Bomber** (R4 canyon road) |
| 10 | **Fumefin** | Puffer that bursts into gas | R3 shallows | 16 | Drifts → puffs up → bursts into a poison cloud | The Gust Jar inhales the gas, then fires it back | **Fumefin** (R3), **Bog Fumefin** (R1 bog, night) |
| 11 | **Ripplejaw** | Ambush biter hidden under the water | R3 deep water | 32 | Hidden under a ripple → surfaces to bite → sinks | Spear thrust while it's up. Dive-Under dodges the lunge | **Ripplejaw** (R3), **Moat Ripplejaw** (Castle) |
| 12 | **Dustfang** | Wild canyon wolf (a beast, not a Howler) | R4 Howling Canyon | 32 | Paces → charges when lined up with Neo's row or column; packs of 2–3 | Sidestep the line; arrows stop a charge | **Dustfang** (R4), **Moonfang** (night: howls to call the pack) |
| 13 | **Squallshrike** | Storm raptor that circles out of reach | R4 Cloudcrest | 32 | Circles high (can't be hit) → dives → climbs again | Stun it with the Cyclone Boomerang → it falls → sword finish | **Squallshrike** (R4), **Ashshrike** (R2 updrafts) |
| 14 | **Glare-Idol** | Watching stone totem | R4 cliffs and dungeon walls | 32 | Stationary → turns toward Neo → fires a bolt when it sees him | Out of sword reach, so it teaches the Bow. Parry also works | **Glare-Idol** (R4), **Brass Glare-Idol** (R5) |
| 15 | **Umbraling** | Eclipse shadow spawn | R5 Sanctum; overworld at night | 32 | In shadow it can't be hit and passes through walls → in light it turns solid | The Prism Lantern's Daylight aura makes it solid. Teaches the Lantern | **Umbraling** (night, overworld), **Eclipse Umbraling** (Castle) |
| 16 | **Gearwarden** | Rogue Aetherforged construct | R5 Sanctum | 32 | Guards a fixed route → locks on → sweeping beam → overheats (open) | Staff burst on its core while it overheats; hide behind pillars | **Gearwarden** (R5), **Gilded Gearwarden** (Castle elite) |
| 17 | **Oathguard** | Hollow corrupted Royal Guard | Castle | 32 | Shield guard → telegraphed swing → opening after a blocked or parried strike | The final test of the shield parry | **Oathguard**, **Oathguard Sergeant** (elite; the Castle mini-boss builds on it) |
| 18 | **Aegis Glutton** | Eclipse maw that eats shields | Castle; R5 Dual-Sanctum | 32 | Creeps forward → swallows Neo → spits him out **without his shield** | Kill it to get the shield back; attack it from the side or with ranged weapons | One variant |
| 19 | **Gloamclutch** | Hand that drops from the dark | Castle; R5 Dual-Sanctum | 32 | Its shadow grows on the floor → drops from above → grabs Neo → sends him back to the room or dungeon entrance | Keep moving. The Lantern reveals it early | One variant |
| 20 | **Glintgrabber** (death thief, counts as one of the 20) | Holds Neo's lost Sols | Neo's death spot | 32 | Waits holding the lost Sols → runs away when Neo gets close → turns and fights when cornered | Chase it down (the master plan's Money-Snatcher rule) | Regional skins named in the master plan: **Goblin Cutpurse** (Florawood and caves), **Forest Bandit** (roads and canyon), **Hobgoblin Raider / Shadow Thief** (ruins and docks), **Dark Elf Rogue Ninja** (Sanctum and Castle) |

## Coverage

- **By region:**

  | Area | Archetypes |
  |---|---|
  | R1 | #1–5 |
  | R2 | #5–8 |
  | R3 | #9–11 |
  | R4 | #12–14 |
  | R5 | #15–16 |
  | Castle | #17–19 |
  | Everywhere | #2, #3, #4, #20 |

- **Tool counters:**

  | Tool | Countered enemies |
  |---|---|
  | Vine-Hookshot | Husk-Guard Peapod, Snagtooth Lancer |
  | Ember Bomb-Censer | Ashgnasher, Brimstone Gullet, Embermallow |
  | Tidal Gust Jar | Bilge-Bomber, Fumefin, Tidemallow |
  | Cyclone Boomerang | Squallshrike, Stormmallow, Nightflit |
  | Prism Lantern | Umbraling, Gloamclutch, Duskmallow |

- **Weapon teachers:**

  | Weapon | Teaching enemies |
  |---|---|
  | Shield parry | Peapod, Glare-Idol, Oathguard |
  | Axe | Clinkerback |
  | Spear | Bilge-Bomber, Ripplejaw |
  | Bow | Dustfang, Glare-Idol |
  | Staff | Gearwarden |

- **Night-only content:** Gloomflit, Moonfang, Moonspore Peapod, Bog Fumefin, overworld Umbraling and Snagtooth Torchbearer.
- **Variant total:** about 45 enemy variants from 20 scripts.
