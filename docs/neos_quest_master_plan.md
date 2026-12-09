# Neo's Quest — Complete Master Plan & AI Development Playbook (Godot 4.x)

> [!NOTE]
> This is the **complete, locked-in Master Plan** for *Neo's Quest*. It covers the core identity, scope guardrails, all 13 races of Philadeia, the **Prism of Dawn** & **The 5 Prismatic Regalia (Crowned Shards)**, the **5 Core Weapons + 5 Dungeon Gimmick Tools**, the **4 Defy Destiny Endings**, the **Godot 4.x low-res pixel art specs**, the **Roadmap**, and your **Claude Code + Antigravity + Gemini Web App** production workflow.

> [!IMPORTANT]
> **Art direction reboot (2026-11-26) — merged to `main`.** The game moved from 64×64 "HD-pixel" art to a **16 px low-res look** that blends **MOONSHIRE** (Challacade) and **The Legend of Zelda: The Minish Cap**. The whole game now renders at **320×180** with **16×16 tiles** and a **chibi Neo (about 16–18 × 22–24 px, Minish Cap proportions) in 32×32 cells**. Sections 1, 5, 6 and 7 describe the current standard.
> - The story, races, systems, scope and most of the code are unchanged. Only the art scale and style changed.
> - The 64 px demo is preserved as the git tag `legacy-64px-demo`. Do not make new 64 px art.
> - Step-by-step reboot plan: [`reboot_plan.md`](reboot_plan.md). Overworld cliff-wall & terrain standard for all 6 regions: [`overworld_terrain_architecture.md`](overworld_terrain_architecture.md).
> - **Reference techniques (proposals, not decided):** section 8 below and [`reference_techniques_tmc_moonstone.md`](reference_techniques_tmc_moonstone.md) break down how *The Minish Cap* and *Moonstone Island* build their worlds, dungeons, movement, traversal, enemies and tools. Agents must ask the user before adopting any of them.

---

## 1. Core Identity

* **Title:** *Neo's Quest*
* **Genre:** 2D Top-Down Action-Adventure / Metroidvania-lite (*The Legend of Zelda: The Minish Cap* meets *Hollow Knight*)
* **Elevator Pitch:** Explore the vast, multi-racial kingdom of **Philadeia—the Land of New Dawn** as **Neo**, a 17-year-old raised as the son of Philadeia's renowned blacksmith Arthur. Accompanied by a sharp-tongued, amnesiac Whisp fairy named **Ari** (secretly the presumed-dead **Princess Ira**), you must journey across five vibrant regions, forge alliances across 13 distinct species, and conquer ancient dungeons to gather **The 5 Prismatic Regalia (Crowned Shards)** needed to confront the **Dark Demon Lord Andres**. Yet prophecy is not a cage: by fusing **Memory Shards**, uncovering the truth of your real father and **The Prism of Dawn**, and making critical choices, you can **Defy Destiny** across 4 layered endings.
* **Core Gameplay Loop:**
  ```mermaid
  flowchart LR
      A["Explore 2D Overworld & Day/Night Secrets"] --> B["Talk to 13 Races & Fuse Memory Shards"]
      B --> C["Unlock Region's Core Weapon & Enter Dungeon"]
      C --> D["Find Dungeon Gimmick Tool & Solve Ira Whisp Puzzles"]
      D --> E["Defeat Mini-Boss & Dungeon Boss"]
      E --> F["Claim Prismatic Regalia (Crowned Shard)"]
      F --> G["Upgrade Weapons at Arthur's Forge & Recruit Travelers to Hub"]
      G --> A
  ```
* **Visual & Audio Vibe:**
  * **Visuals: *MOONSHIRE* × *Zelda: The Minish Cap*.**
    * **From The Minish Cap:** the sprite craft itself, with big heads, big expressive eyes, near-black outlines and clear 3-tone colours. Also a lush, detailed world (patterned grass, flowers, rounded layered cliffs, solid overlapping forest canopies, shingled roofs, big set pieces), interconnected "outdoor room" exploration loops, bouncy animation that winds up before each move, and lots of ambient life (butterflies, sparkling water, waterfalls, swaying flowers, falling leaves).
    * **From Moonshire:** cliffs used directly as organic overworld walls and carved valleys (with caves punched into cliff faces), a calm overall mood, clean silhouettes that read at a glance, punchy combat effects (hit-stop, chunky smoke puffs, screen shake) and a quiet HUD.
    * **Blend rule:** Minish Cap for every sprite (characters, enemies, props, tiles); Moonshire for the HUD, the VFX and the calm mood. Keep the ground a little calmer than the characters so Neo, enemies and pickups always stand out.
    * **One pixel grid:** the whole game renders at a **320×180** viewport scaled up by whole numbers, so sprites, effects and UI all share one pixel size.
    * **Lighting:** `PointLight2D` (Ari's Whisp glow, torches, Prism beams) and a dynamic **Day/Night lighting cycle** (`CanvasModulate`).
    * Both games are **style references only**. Never trace or copy their sprites.
  * **Story & Structure Vibe:** *Hollow Knight*'s melancholic mystery, deep environmental lore, high-stakes currency recovery on death, 100% completion tracking, and layered multi-ending campaign structure.
  * **Audio Vibe:** Emotional instrumental suites (strings, piano, woodwinds) that shift subtly between Day and Night, paired with punchy combat/parry SFX and expressive character voice blips.

---

## 2. Scope Limitations (Version 1.0 Guardrails)

### Content Caps (v1.0 Hard Limits for ~24-Hour Full Completion)
| Category | v1.0 Cap | Implementation Notes |
| :--- | :--- | :--- |
| **Overworld Zones** | **6 Zones** | Starter Outskirts + 5 Dual-Culture Regalia Regions (semi-open hub structure after Dungeon 1) |
| **Towns / Hubs** | **2 Towns** | **Dawnhearth Village** (Starter Village with Arthur's Forge) & **Crownhaven** (Royal Hub Town that grows as travelers from all 13 races migrate in) |
| **Main Dungeons** | **6 Dungeons** | 5 Prismatic Regalia Dungeons + **Corrupted Philadeia Castle (Final Citadel)** |
| **Bosses & Mini-Bosses** | **6 Main Bosses (+1 True Final Boss) & 6 Mini-Bosses** | 1 Mini-Boss and 1 Main Boss per dungeon, plus **Queen Lazira** as the True Ending Final Boss |
| **Unique Base Enemy Types** | **20 Base Archetypes** | Re-used across regions with elemental/nocturnal variants & AI tweaks (starting with the **Peapod**). **Roster decided 2026-12-09:** [`enemy_roster.md`](enemy_roster.md) (the Glintgrabber death thief counts as one of the 20) |
| **Core Weapons & Upgrades** | **5 Core Weapons (+ Shield & Dash)** | **Sword**, **Axe**, **Spear**, **Bow**, **Staff** — all upgradable across **3 Tiers** at Arthur's Forge |
| **Dungeon Gimmick Tools** | **5 Dedicated Zelda Tools** | **Vine-Hookshot**, **Ember Bomb-Censer**, **Tidal Gust Jar**, **Cyclone Boomerang**, **Prism Lantern** |
| **Races / Species** | **13 Living Species** | Populating the 5 regions and migrating to Crownhaven Hub Town via side quests & Memory Shards |
| **Quests** | **6 Main Quests + 15 Side Quests** | Side quests triggered via dialogue choices and **Memory Shard** lore resonances. 7 are Racial Bond quests (Elves, Whisps, Wingards, Goblinkind, Dracons, Grimalkin, plus *The Archivist's Half*, which fuses the Loomwing and Aetherforged bonds) and 1 is *Ira's Three Trials*; the Philadean, Florakin, Lithorn, Serene and Howler bonds are earned inside main-story beats |
| **100% Completion Collectibles** | **4 Core Pillars** | **Life Fragments** (3 per Heart), **Prism Vessels** (3 per Energy Bar upgrade), **Star Ore** (Weapon upgrades), **Memory Shards & Lore Scrolls** |

### Explicit "In v1.0" vs. "Not in v1.0" List
* **KEPT in v1.0:**
  * **Arthur's Blacksmith Weapon Forging:** Upgrade all 5 Core Weapons across 3 Tiers using **Star Ore** and **Sols** (currency), increasing damage and unlocking a **Hold-Attack Charged Move** for each weapon.
  * **Day/Night Cycle:** Real-time overworld cycle (~12m Day / ~8m Night, frozen inside dungeons) with instant meditation toggle at Save Statues.
* **CUT from v1.0 (Scope Guardrails):**
  * **No XP / Stat-Sheet Leveling:** Neo grows stronger strictly through Heart Containers, Prism Energy Vessels, Arthur's weapon upgrades, and new tools.
  * **No Randomized Loot / Gear Inventory Bloat:** Every weapon and tool is unique and hand-placed.
  * **No Equipable Charm/Rune Grids:** Keeps combat tuning focused on the 5 Core Weapons, 5 Gimmick Tools, and Princess Ira's abilities.
  * **No Survival Crafting, Cooking, Fishing, or Farming Minigames.**
  * **No Full Voice Acting:** Expressive short audio blips/barks only.
  * **No Multiplayer.**

---

## 3. Mechanics & Systems

### Controls, Movement & Animation
* **Movement:** Free 8-directional pixel movement across a 16×16 tilemap grid. Walls, push-blocks, and switches snap cleanly to the grid while Neo moves smoothly in all 8 directions.
* **Facing & Sprites:** 4-directional facing and attack animations (`Up`, `Down`, `Left`, `Right` with horizontal flip for Left/Right—cutting sprite production in half while wide weapon arcs naturally hit diagonal enemies).
* **Mobility Progression:**
  * **Roll (Available from Start):** Quick dodge burst with brief invincibility frames (i-frames) to evade attacks or roll into trees/obstacles.
  * **Run (Available from Start):** Shift / L3 (toggle by default, hold in Settings). Free, no Energy cost.
  * **Dash (Unlocked with 1st Prismatic Regalia in Dungeon 1):** An upgrade to the run. Every run starts with a high-speed burst that costs a little Energy, lets Neo cross gap hazards and chains aggressive combat dodges.
  * **Contextual One-Way Ledge Hopping & Orthogonal Front Stairs (Available from Start):** When Neo stands facing a clear south-facing cliff/ledge edge, a subtle contextual prompt appears; pressing the **Interact / A button (`action_interact`)** hops Neo cleanly down the ledge with a crisp jump arc and shadow (zero extra buttons needed on PC/Android, and prevents accidental cliff fall-offs during combat!). Climbing back up uses strictly **orthogonal front-facing (north–south) carved cliff stairs** (no diagonal stair slopes), **Vine-Hookshot** anchors, or **Spear** vaults.
  * **Water Traversal & Energy-Limited Swimming:**
    * **Shallow Water (Ankle-Deep):** Neo wades slightly slower with water-splash particles and retains full combat & tool usage.
    * **Deep Calm Water (Available from Start):** Neo swims while continuously draining his **Auto-Recharging Energy Bar**; hitting `0` Energy sputters/drowns him for `½ Heart` and resets him safely to the last dry bank. Weapons and tools are stowed while swimming (making water risky!), leaving movement and a quick **Swim-Dash burst** (costs extra Energy). Expanding the Energy Bar with **Prism Vessels** naturally unlocks longer swims and early semi-open hub shortcuts!
    * **Strong Currents, Whirlpools & Dive-Under Dodge (Region 3 Upgrade):** Strong currents and underwater grates remain impassable until Neo earns the **Serenes' Tide-Scale Charm** in **Azureveil Loch (Region 3)**, which cuts swimming Energy drain, lets him swim against strong currents, and unlocks a brief **Dive-Under dodge** (pressing A/Roll while swimming) to duck beneath enemy projectiles and swim under water grates.

### Combat, The 5 Core Weapons & The 5 Dungeon Gimmick Tools
Neo's arsenal separates **Core Weapons** (combat playstyle + physical environment interaction, gifted by regional tribes/Arthur's blueprints and upgradable across 3 Tiers) from **Dungeon Gimmick Tools** (found inside each dungeon's major chest with unique puzzle & combat mechanics).

| Region | Core Weapon (Upgradable 3 Tiers at Arthur's Forge) | Dungeon Gimmick Tool (Found in Dungeon Major Chest) |
| :--- | :--- | :--- |
| **Prologue & Region 1** | **Sword & Shield:** Fast 3-hit slash combo (cuts grass/vines); Tier 2/3 unlocks *Radiant Spin Slash*. **Shield** blocks attacks and reflects projectiles on a **Timed Parry**. | **Vine-Hookshot:** Latches onto Florakin seed-anchors and poles to pull Neo across gaps; yanks small enemies, strips Peapod shields, and grabs distant pickups. |
| **Region 2** | **Axe:** Heavy armor-crushing cleave that shatters cracked basalt boulders, mineral walls, and enemy shields; Tier 2/3 unlocks *Seismic Quake Smash*. | **Ember Bomb-Censer ( & Magma Claws):** Swings/rolls timed explosive ember cores into rock crevices or monster jaws, and burrows into soft volcanic ash vents. |
| **Region 3** | **Spear:** Long-range directional thrust that vaults across narrow water/spike channels and pries floor levers; Tier 2/3 unlocks *Tidal Piercing Charge*. | **Tidal Gust Jar (Air Sucker):** Inhales gas, webs, floating mines, and projectiles, then fires a high-pressure air/water blast to propel lily-rafts or knock enemies back. |
| **Region 4** | **Bow:** Precision ranged arrows that trigger distant cliffside eye-switches and shoot through torches to ignite braziers; Tier 2/3 unlocks *Piercing Gale Shot*. | **Cyclone Boomerang:** Multi-target lock-on curved throw (up to 3 targets) that hits switches around corners, carries fire/wind between braziers, and stuns flyers. |
| **Region 5** | **Staff:** Channels Whisp/Prism magic bursts and powers ancient Phyllis/Syllph monoliths; Tier 2/3 unlocks *Prismatic Nova Beam*. | **Prism Lantern (Lens of Dawn & Dusk):** Projects a localized aura of Daylight or Moonshadow inside puzzle rooms, solidifying shadow bridges and exposing illusions. |

### Auto-Recharging Energy Bar, Health & Economy
* **Health (Hearts):** Neo starts with **4 Hearts**. Collecting and fusing **3 Life Fragments** grants **+1 full Heart Container** (up to **10 Hearts** max at 100% completion).
* **Auto-Recharging Energy Bar:** Powers **Bow arrows, Staff spells, Charged Weapon Attacks, Dungeon Tools, and deep-water Swimming / Swim-Dash bursts** (preventing any dungeon softlock from running out of ammo). Automatically begins regenerating after a brief pause on dry land. Collecting and fusing **3 Prism Vessels** permanently expands the Energy Bar's maximum capacity and recharge rate (naturally letting Neo swim across wider rivers and lakes earlier!).
* **Currency ("Sols"):** Crystal-gold fragments of dawnlight dropped by enemies, chests, and grass tufts. Used at **Arthur's Forge**, regional shops, and the **Grimalkin Bounty Guild**.

### Princess Ira — Controllable Whisp & Hybrid Companion
* **Passive Companion:** Floats beside Neo as a luminous Whisp (`PointLight2D`), illuminating dark caves and providing tsundere commentary and puzzle hints.
* **Direct Whisp Control Mode (Puzzle Partner):** Neo can channel Ira to fly independently across pits, squeeze through tiny grates/vine cracks, and flip internal dungeon switches.
* **Human-Whisp Hybrid Form (Region 5 Awakening):** Late in the story, Ira unlocks the ability to transform between Whisp, Human, and her **Human-Whisp Hybrid Form**, granting a powerful synchronized duo attack and dual-character puzzle actions in the final dungeons. Her **Hybrid Resonance** is raised to its maximum by *Ira's Three Trials* (Dawn, Dusk, and Eclipse-hour dual-character puzzle rooms); maximum Resonance is one requirement for Ending D.

### Death & The Regional Money-Snatcher System
* When Neo dies, he respawns at the last **Goddess Phyllis Save Statue**, and **all carried Sols are snatched** by a regional thief enemy waiting at his death spot (or **right outside the dungeon entrance** if Neo died inside a dungeon or boss room):
  * *Florawood / Caves:* **Goblin Cutpurse**
  * *Roads / Canyon Outskirts:* **Forest Bandit**
  * *Ruins / Docks:* **Hobgoblin Raider / Shadow Thief**
  * *Eclipse Sanctum / Castle:* **Dark Elf Rogue Ninja**
* **Second-Death Rule & Grimalkin Guild Safety Net:** If Neo dies a second time before defeating the thief, the prior stolen pouch is lost—**UNLESS** Neo visits the **Grimalkin Bounty/Informant Guild** in **Crownhaven Hub Town** and pays a finder's fee to recover his stolen stash.

### Day/Night Cycle, Save Statues & Skavian Fast-Travel
* **Real-Time Clock:** Runs on a smooth ~12-minute Day / ~8-minute Night cycle in the overworld (`CanvasModulate` lighting gradient) and **automatically freezes inside dungeons** so time-sensitive puzzles never break.
* **Goddess Phyllis Save Statues:**
  * **Proximity Auto-Save & Heal:** Walking near a statue automatically heals Neo's Hearts and saves progress.
  * **Meditate (Day/Night Toggle):** Interacting with a statue lets Neo meditate to instantly shift between **Day** and **Night**.
  * **Skavian Fast-Travel (Feather Flute):** After completing the Wingard questline and unlocking **Skavian** (the Wingards' giant sky-bird), Neo can play the **Feather Flute** at any discovered Save Statue to summon Skavian and fly directly to any other discovered region statue.

### "Memory Shards" (Minish Cap Kinstone-Style Lore Resonance)
* **How It Works:** Across chests, side quests, and hidden ruins, Neo finds broken halves of glowing crystal **Memory Shards** (splinters of the Prism that remember whatever happened near them).
* **Lore Resonance Fusion:** Key NPCs across all **13 Races** display a resonance thought-bubble when they hold a matching half. Fusing two halves together triggers a **brief playable or visual flashback memory** of **General Andres, Arthur, Princess Ira, or the 13 Tribes** before the catastrophe (and, for the Sentinel Record, the catastrophe itself)—simultaneously unlocking hidden locations on the World Map, inspiring that NPC to travel to **Crownhaven Hub Town**, and progressing toward the **True Ending (Ending D)**.
* **Racial Bonds & The Three Keys:** Each of the 13 races has exactly one bond (a keeper NPC holding a matching half). The Philadean bond is Arthur's **Royal Crest** (**Key 1**), and the Loomwing and Aetherforged bonds fuse together into the **Vault Memory** (**Key 2**). Completing all 13 bonds is one requirement of **Key 3** (Ending D). See the narrative bible's *Appendix A*.

---

## 4. World, Races, Lore & Story Outline

### The Pantheon of 13 Races / Species of Philadeia
| # | Species / Race | Culture, Gimmick & Homeland |
| :--- | :--- | :--- |
| **1** | **Philadeans** | The humans of Philadeia; builders of **Dawnhearth Village**, **Crownhaven**, and **Philadeia Castle**. |
| **2** | **Elves (Light & Dark)** | Dual sister cultures of the **Eclipse Dual-Sanctum**: **Light Elves** weave solar/prismatic architecture by Day; **Dark Elves** master moon-silk, stealth, and ninja arts by Night. |
| **3** | **Whisps** | Small luminous fairy beings born from ambient sparks of the Prism of Dawn. **Princess Ira** was remade as a Whisp by the Prism's last creation-light. |
| **4** | **Lithorns** | Sentient crystal-and-basalt rock folk of **Pyrecrag Caldera & Star-Forge Mines**; master miners of **Star Ore** who taught Arthur's ancestors how to forge. |
| **5** | **Serenes / Serenos** | Tide-singing amphibious Merfolk of **Azureveil Loch & Coral Sanctum**, guardians of the underwater currents and Cerulean Regalia. |
| **6** | **Wingards** | Sky-dwelling avian highlanders of **Cloudcrest Spires**, riders and keepers of the great **Skavian** transport birds. |
| **7** | **Goblinkind** | **Goblins, Moblins, and Hobgoblins**—scrappy tribal scavengers, raiders, and cutpurses roaming the wilds (with a few neutral outcasts). |
| **8** | **Draconas / Dracons** | Proud dragon-blooded lizard warriors of the upper **Pyrecrag Caldera**, practicing an ancient martial code of volcanic fire. |
| **9** | **Howlers** | Fierce all-female huntress and wolf-spirit warrior tribe ruling the red-rock bridges and moonlit cliffs of **Howling Canyon** below Cloudcrest. |
| **10** | **Florakins** | Pint-sized, peaceful botanical seed/plant folk of **Emerald Florawood**—cousins to the corrupted wild **Peapods**. |
| **11** | **Loomwings** | Gentle, lantern-carrying nocturnal moth scholars who emerge at **Night**, tend the Lore Archives in Crownhaven, and preserve the scrolls of Phyllis & Syllph. |
| **12** | **Aetherforged** | Ancient golden-brass and starlight-crystal mechanical constructs built during the Golden Age of Goddess Phyllis to guard sacred temples. |
| **13** | **Grimalkin** | Lynx- and fox-eared nomadic traders and master trackers who operate the **Crownhaven Bazaar** and the **Bounty/Informant Guild** that recovers stolen Sols. |

### Mythological Backstory: The Prism of Dawn, The Twin Dawn Prophecy & The Twin Bloodlines
* **The Twin Goddesses & The Gift of The Master:**
  * **Phyllis & Syllph:** Two divine sisters of polar-opposite nature—**Phyllis** (depicted with flowing gradient-rainbow hair and deep light-blue eyes) and **Syllph, Goddess of Chaos**. Ancient legends mention only briefly that they shared a bitter sisterly rivalry and jealousy issues, without expanding further on their divine past.
  * **The Prism of Dawn & The Twin Dawn Prophecy:** **The Prism of Dawn** was gifted directly to Goddess Phyllis by **The Master / God**, and the land of **Philadeia ("The Land of New Dawn")** was named in her honor. Before leaving the mortal world, Phyllis left the Prism of Dawn as a gift to the *people* of Philadeia (resting on the **Prism Altar** in the vault beneath Philadeia Castle) and entrusted **The 5 Prismatic Regalia (Crowned Shards)** to the ancient elders of the land; in hidden truth the shrines awaken **only for Phyllis's blood**, though over centuries the outer tribes forgot the bloodline law and passed it down simply as the folklore of **"the Bearer of the Dawn"** (keeping Neo's true lineage cryptic across Chapters 1–6!). She carved the **Twin Dawn Prophecy** in two halves: the cracked first half in the vault (*"To the child of my blood, born beneath the Twin Dawn, the Prism will open"*) and the second half kept by Aetherion in the Dual-Sanctum (*"...for a child of my sister's blood is born beside them. What the two choose together will mend the world or break it."*). Her **Dawn Echo**, an imprint left in the Prism's light, can speak in dreams to anyone who is a spark of the Prism. **General Andres** and his son **Neo** are descendants of Phyllis, while **Queen Lazira** and her daughter **Princess Ira** are descendants of Syllph.
* **Queen Lazira's Deception, General Andres's Corruption & The Call to Quest:**
  * **The Twin Dawn & Andres's Entrustment (17 Years Ago):** On one winter morning the sky split into a gold dawn and a violet dawn. That same day **Ira** was born to Queen Lazira and **Neo** to General Andres (whose wife died in childbirth). The instant newborn Neo cried, **Andres's Prism-cut Royal Crest blazed with Phyllis's rainbow light**, proving to Andres that they carried Phyllis's bloodline and that Neo was the child named in an Archive scroll quoting the first half of the prophecy. Fearing anyone craving the Prism would hunt his son—yet **not** suspecting Lazira—Andres came through a winter storm that night to his closest friend, **Arthur** (whose wife **Elowen** and baby had just died in childbirth), entrusting newborn Neo and the **Royal Crest** to him. **Arthur raised Neo without ever telling him he had another real father**, and the village believes Neo is Elowen's son. Andres visited as "Uncle Andres" until Neo was nine, when Lazira's growing obsession with old shrines made him stay away.
  * **The Catastrophe in the Castle Depths (A Few Months Before Ch. 1):** Publicly revered as a saintly monarch, **Queen Lazira** secretly lusted after absolute power. She led a covert royal expedition into the vault beneath Philadeia Castle with General Andres to claim **The Prism of Dawn**, while teenage **Princess Ira** secretly followed them.
  * Lazira read only the cracked first half of the prophecy, realized the Prism would never open for her, and tried to force it anyway. Because she carried the blood of **Syllph (Chaos)** and a heart twisted by greed, the Prism violently rejected her. Its living heart tore loose as the **Eclipse Core**, and the **Eclipse Mark** was seared into Lazira's palms (hidden beneath silk gloves).
  * Seeking a vessel with the bloodline of **Phyllis**, the Eclipse Core fused into **General Andres**, possessing his mind with Lazira's greed and sealing him inside the **Dark Demon Lord's** armor. The Prism Altar stayed behind in the vault, and the Core raised the **Eclipse Barrier** around the castle's inner keep. **The Stalemate:** Although the Barrier and corrupted guards obey Lazira's Eclipse Mark, **Andres's trapped human will and Phyllis blood lock the Core inside his chest**, anchoring him motionless on the throne so Lazira cannot simply command the Core out of him while he lives.
  * The blast killed the royal guard escort and struck **Princess Ira**, compressing her body and soul into a **Whisp** (a spark of the Prism) and sealing her memories; the ley-currents carried her to **Whisp Territory**, where she slept dormant inside a glowing **petal-cocoon** for months while receiving recurring dreams from the **Dawn Echo** of Goddess Phyllis. Lazira saw her daughter swallowed by light, believed her dead, and fled by **the Queen's Road** (an underground causeway to Crownhaven).
  * Lazira evacuated the royal court to **Crownhaven (the Provisional Royal Capital)** and publicly claimed that **both General Andres and Princess Ira were killed**. When her secret **Grimalkin** spies tracked the rumor of Andres's hidden child to Dawnhearth, the **Grimalkin Guild-Master** quietly **burned the file**. Denied proof, Lazira disguised her summons as an innocent, grieving personal plea to **Arthur** (as former Royal Master Blacksmith) to send his finest apprentice/son to aid the nearby Verdant Shrine in honor of Andres—giving Arthur zero reason to suspect a trap while still testing Neo's Phyllis bloodline.
  * **Arthur**, trusting the mourning Queen and believing Andres perished, asks 17-year-old Neo to answer the call. Meanwhile, waking from her petal-cocoon right as the forest blight reaches Whisp Territory—feeling like she is **"not in the right body"** and calling herself **"Ari"** (*Ira* backward)—she tries to fulfill her Dawn Echo dream on her own, gets chased by **Goblins**, and meets **Neo** purely by fate!

### Key Cast
* **Neo:** 17-year-old protagonist raised by Arthur; grows up believing Arthur (and Elowen, who died the day he was born) are his real parents, unaware that his biological father is General Andres ("Uncle Andres," still alive as the Dark Demon Lord) and that he is the Chosen Descendant of Goddess Phyllis born beneath the Twin Dawn.
* **Princess Ira ("Ari"):** Neo's Whisp companion (same age as Neo, born beside him at the Twin Dawn). After sleeping dormant in a Whisp cocoon with locked memories, she wakes calling herself **"Ari"** and feeling uncomfortable in her Whisp body. Guided by the Dawn Echo of Goddess Phyllis, she teams up with Neo after he saves her from Goblins. Beginning slightly tsundere and sharp-tongued, she recovers her identity in the Dual-Sanctum (except the vault night, until she overhears Lazira and unlocks the **Vault Memory**), awakens her **Human-Whisp Hybrid form**, and is destined to become Philadeia's greatest ruler.
* **Arthur:** Neo's adoptive father and Renowned Blacksmith of Philadeia; close comrade of Andres who raised Neo from infancy as his own son, asks Neo to answer the Queen's grieving plea, keeps General Andres's Royal Crest, gets the devastating Act IV realization that Andres is still alive inside the armor, and brings his portable field-forge wagon to the castle courtyard.
* **Dark Demon Lord Andres:** Neo's biological father; possessed by the Eclipse Core and Queen Lazira's greed, locked in a silent stalemate on the throne of Philadeia Castle while his trapped human will holds back the Core from obeying Lazira. His true identity stays hidden until Arthur's Act IV realization, the Vault Memory, or the shattering of his helm in Ending A.
* **Queen Lazira:** The true hidden mastermind behind Philadeia's fall, ruling in exile from Crownhaven while pretending to mourn her "dead" daughter Ira. Wears silk gloves to hide the **Eclipse Mark**, which grants her short shadow rifts and draws the expelled Eclipse Core; her Syllph blood fully awakens only when cornered into absorbing the raw Chaos malice (Avatar of Syllph).

### World Flow & The 5 Prismatic Regalia (Crowned Shards)
**The 5 Prismatic Regalia (Crowned Shards)** are the five sacred royal relics of Goddess Phyllis—refracting the five spectrum wavelengths of the **Prism of Dawn** and entrusted to the elder tribes of Philadeia. They awaken **only for a bearer of Phyllis's blood** and act both as a **5-beam Convergence Key** (to shatter the Eclipse Barrier around Philadeia Castle's inner keep) and as a **Prismatic Resonator** (when tuned by General Andres's **Royal Crest**, capable of refracting and splitting the Eclipse Core's black Chaos malice out of General Andres's soul).

```mermaid
flowchart TD
    P["Prologue: Dawnhearth Village (Arthur's Forge)"] --> R1["Region 1: Emerald Florawood & Overgrown Vine Shrine"]
    R1 -->|"Verdant Regalia (Shard #1) + Vine-Hookshot + Dash"| Hub["Crownhaven Crossroads (Royal Hub Town & Grimalkin Guild)"]
    Hub --> R2["Region 2: Pyrecrag Caldera & Star-Forge Mines"]
    Hub --> R3["Region 3: Azureveil Loch & Coral Sanctum"]
    Hub --> R4["Region 4: Cloudcrest Spires & Howling Canyon"]
    Hub --> R5["Region 5: Eclipse Dual-Sanctum (Temple of the Twin Loom)"]
    R2 -->|"Crimson Regalia (Shard #2) + Axe + Ember Bomb-Censer"| C["Final Zone: Corrupted Philadeia Castle"]
    R3 -->|"Cerulean Regalia (Shard #3) + Spear + Tidal Gust Jar"| C
    R4 -->|"Amber Regalia (Shard #4) + Bow + Cyclone Boomerang + Skavian Flute"| C
    R5 -->|"Violet Regalia (Shard #5) + Staff + Prism Lantern + Hybrid Ira"| C
```

Regions 2–4 can be played in any order; the **Eclipse Dual-Sanctum gate opens only for a bearer of four Regalia**, so the Region 5 revelations always come last.

| Region & Dungeon | Races Featured | Core Weapon & Dungeon Tool | Mini-Boss & Main Boss | Prismatic Regalia Reward |
| :--- | :--- | :--- | :--- | :--- |
| **1. Emerald Florawood** (*Overgrown Vine Shrine*) | Philadeans, Florakins, Whisps, Goblins | **Sword & Shield** + **Vine-Hookshot** (+ **Dash** on boss clear) | *Mini-Boss:* Elder Snapper-Pod<br>*Boss:* **Mother Peapod (Briar-Queen Arachnoflora)** | **The Verdant Regalia** (Emerald Crowned Shard) |
| **2. Pyrecrag Caldera** (*Molten Wyrm Citadel*) | Lithorns & Draconas/Dracons | **Axe** + **Ember Bomb-Censer** | *Mini-Boss:* Dracon Flame-Berserker<br>*Boss:* **Ignis-Valkor, Obsidian Magma-Wyrm** | **The Crimson Regalia** (Ruby Crowned Shard) |
| **3. Azureveil Loch** (*Abyssal Palace of Tides*) | Serenes/Serenos Merfolk & Hobgoblin Raiders | **Spear** + **Tidal Gust Jar (Air Sucker)** (+ **Tide-Scale Charm** for currents & Dive-Under) | *Mini-Boss:* Hobgoblin Dread-Captain<br>*Boss:* **Charybdis-Vane, Siren Leviathan** | **The Cerulean Regalia** (Sapphire Crowned Shard) |
| **4. Cloudcrest & Howling Canyon** (*Tempest Aerie*) | Wingards & Howlers (All-Female Tribe) | **Bow** + **Cyclone Boomerang** (+ **Feather Flute** for Skavian) | *Mini-Boss:* Howler Valkyrie Outrider<br>*Boss:* **Zephyra & The Tempest Storm-Roc** | **The Amber Regalia** (Gold Crowned Shard) |
| **5. Eclipse Dual-Sanctum** (*Temple of the Twin Loom*) | Light Elves (Day), Dark Elves (Night), Loomwings & Aetherforged | **Staff** + **Prism Lantern** (+ **Hybrid Ira Awakening**) | *Mini-Boss:* Umbral Dark-Elf Ninja Master<br>*Boss:* **Aetherion, Twin-Souled Arbiter** | **The Violet Regalia** (Amethyst Crowned Shard) + **Sentinel Record Shard** |
| **6. Philadeia Castle** (*The Eclipse Citadel*) | Corrupted Royal Guard, Moblins, Aetherforged Elites | Full Arsenal + Prismatic Regalia Resonance | *Mini-Boss:* Captain of the Fallen Guard<br>*Boss:* **Dark Demon Lord Andres** → **Queen Lazira, Shadow of the Eclipse** *(Incomplete — Ending B)* or **Avatar of Syllph** *(Complete in Prism Vault — Endings C/D)* | **The Prism of Dawn** |

### "Defy Destiny" — The 4 Layered Endings
The endings hinge on **three Keys** and one choice in the final phase of Andres's boss fight (see [neos_quest_full_story.md](neos_quest_full_story.md) for the full narrative & Continuity Ledger):
* **Key 1 — The Royal Crest:** From Arthur in Dawnhearth after Ch. 7 (prompted by Aetherion's cryptic poetic riddle about *"Creation's heir... one winter sunrise... elder blood of Creation's own line"* and its *"star-stone"*). Arthur breaks his silence, realizes Andres is alive inside the armor, and hands over the Crest needed to tune the Prismatic Resonator.
* **Key 2 — The Vault Memory:** Returning to Crownhaven after Ch. 7, Ira overhears Lazira's cold mask slip as the Royal Loomwing Archivist pulls them into the Archive to recover his **3 hidden Night Cipher Lenses** and decrypt Aetherion's Sentinel Record Shard.
* **Key 3 — The Twin Dawn Lattice:** All 13 Racial Memory Shard Bonds + Ira's full Hybrid Resonance (Three Trials) + Arthur's **Tier-3 Master Sword** (upgrading all 5 weapons counts toward 100% Completion separately).

1. **Ending A — "Pawn of the Crown" (Standard Prophecy Ending — Hero Loses):**
   * *Condition:* No Royal Crest (on a rushed playthrough without Key 1 or Key 2, Neo does **not** know Andres is inside the armor until the helm shatters—preserving the twist! If Neo has Key 2 alone, he lacks the Crest and Andres begs him to strike), or the player chooses the fatal strike anyway.
   * *Outcome:* Andres perishes whispering *"You grew so tall... my son..."* Queen Lazira descends from the gallery, absorbs the entire freed **Eclipse Core** (Creation + Chaos), and blasts Neo and Ira out through the castle gates. Outside, Neo collapses beside his cracked sword as Lazira's gilded knights close in and a false golden light washes over Philadeia—the standard prophecy ends in defeat, leaving Lazira in total control of the kingdom before credits roll.
2. **Ending B — "Blood of the Blacksmith, Heart of the Father" (Redemption Ending):**
   * *Condition:* Key 1 (Royal Crest) in hand; activate **The 5 Prismatic Regalia as a Prismatic Resonator** to refract the curse out of Andres instead of killing him. No Key 2 (Vault Memory).
   * *Outcome:* General Andres is freed and Creation-light returns to the Prism Altar. Exposed before a living Andres, Queen Lazira absorbs only the stray **Syllph Chaos residue** in the Throne Room and fights as an **Incomplete Final Boss (*Queen Lazira, Shadow of the Eclipse*)**. Once defeated, her unstable shadow rift collapses under the Regalia's light and violently banishes her into the void. Neo, Ira, Arthur, and Andres reunite believing she died—with no clue whether she actually survived out in the dark.
3. **Ending C — "Eclipse of the New Dawn" (The Hero's Sacrifice Ending):**
   * *Condition:* Key 1 + Key 2. Knowing Lazira's Eclipse Mark, **Hybrid Ira slams Lazira's shadow rift shut**, driving the cornered Queen down through the Throne Room floor into the subterranean **Prism Vault** where she awakens her **Complete Final Boss Form (*Queen Lazira, Avatar of Syllph*)**. Neo lacks Key 3.
   * *Outcome:* Defeated in the subterranean Prism Vault, Lazira shatters the Containment Matrix. To keep Ira from sacrificing her Syllph soul, **Neo pushes Ira behind his shield and steps into the Prism Altar himself**, channeling the collapse into his body and sword and turning the corruption into rainbow snowfall. Lazira vanishes into the blinding light (fate left intentionally unknown). Andres and Ira recover Neo's quieted sword from the purified Altar to enshrine above Arthur's anvil as **Queen Ira** takes the throne in his honor.
4. **Ending D — "True Dawn of Philadeia" (100% True Ending):**
   * *Condition:* Meet Ending C's path **PLUS** Key 3 (all 13 Racial Memory Shard Bonds, Ira's full Hybrid Resonance, and Arthur's Tier-3 Master Sword).
   * *Outcome:* As a **sky-splitting pillar of collapsing Prism light** erupts above Philadeia Castle, every fused Memory Shard in Crownhaven ignites and chimes in distress—drawing all **13 united racial envoys** into Crownhaven Plaza to raise their Shards in unison. Inside the vault, **Hybrid Ira**, **General Andres** (raising the Royal Crest Neo returned to him), and **Arthur** (who hurried down through the cleared halls) grab Neo's wrists, harmonizing Phyllis and Syllph's bloodlines through Neo's **Tier-3 Master Sword** so Neo lives! Queen Lazira is stripped of power and imprisoned, and Queen Ira leads Philadeia into a golden age.

> [!TIP]
> **Post-Credits Playability (*Zelda* & *Hollow Knight* Style):** After credits roll on **any** ending (including Ending A and Ending C), reloading the save file returns Neo to the final **Goddess Phyllis Save Statue** outside Philadeia Castle (with completed endings stamped on the save slot) so players can keep exploring, collect remaining Memory Shards/Keys, and challenge the Castle again for the other endings.

---

## 5. Technical & Art Specs (Godot 4.x)

* **Engine:** Godot 4.x (GDScript, 2D Renderer: `Forward+` on PC / `Mobile` on Android)
* **Low-Res Pixel Viewport (one pixel grid for everything):**
  * **Base Viewport Size:** `320 × 180` (`display/window/size/viewport_width = 320`, `viewport_height = 180`). The window override is `1280 × 720` (×4).
  * **Stretch:** mode `viewport`, aspect `expand`, `scale_mode = "integer"`.
    * The game is drawn at 320×180 and then scaled up by whole numbers: ×4 at 720p, ×6 at 1080p, ×8 at 1440p and ×12 at 4K.
    * Wider screens such as phones see a little more world at the sides instead of stretching.
  * **Default Texture Filter:** `Nearest` (`rendering/textures/canvas_textures/default_texture_filter = 0`).
  * **Pixel snapping:** `rendering/2d/snap/snap_2d_transforms_to_pixel = true` and `snap_2d_vertices_to_pixel = true`.
  * **Pixel Art Scale:**
    * `16 × 16` world tiles (`TileMapLayer`). The view shows about 20×11 tiles.
    * **`32 × 32` character cells:** chibi Neo is about `16–18 × 22–24` px in Minish Cap proportions (the head is about half his height), about 1.5 tiles tall.
    * `48 × 48` mini-boss frames and `64 × 64` (or larger one-off) boss frames.
    * `48 × 48` dialogue portraits.
  * **Camera Setup:** `Camera2D` with `zoom = Vector2(1, 1)`. Never zoom a pixel viewport; change the viewport size instead. `position_smoothing_enabled = true` (`speed = 8.0`).
  * **Under test** (the blend preview, [`reboot_plan.md`](reboot_plan.md)): a closer `240 × 135` view (×8 at 1080p, ×16 at 4K) that frames the world more like *Minish Cap*. Reboot plan decision 7 (proposed 2026-11-28) recommends **keeping 320 × 180**. Neo already fills 13.3 % of the view height there, the same as Link's 13.8 % on the GBA. Waiting on the user.
  * **Legacy:** the 64 px demo used a 1920×1080 `canvas_items` viewport, 32×32 tiles, 64×64 cells and camera zoom 2.5–3. It is kept only in the git tag `legacy-64px-demo`.
* **Layered Weapon-Socket Player Architecture (Saves ~85% of Sprite Work):**
  * Weapons and tools are **never** baked into Neo's body sheets. Inside `Player (CharacterBody2D)`:
    ```text
    Player (CharacterBody2D)
    ├── ShadowSprite (Sprite2D)                  # Ground oval shadow (stays on floor during Ledge Hop!)
    ├── BackSocket (Node2D)                      # Sheathed weapon; behind the body by child order (in front when facing up)
    ├── BodySprite (AnimatedSprite2D)            # Universal poses: Idle, Walk, Swing_Slash, Thrust_Aim, Block_Parry, Roll
    ├── HandSocket (Node2D)                      # Active weapon/shield/tool, placed per frame from the socket anchors JSON
    │   ├── WeaponSprite (Sprite2D)              # Single 1-frame PNG swapped by WeaponData.tres (all 5 weapons x 3 Tiers!)
    │   ├── ShieldSprite (Sprite2D)              # Single 3-direction Winged-Star Shield PNG (Front / Back / Side)
    │   └── SlashArcVFX (AnimatedSprite2D)       # Crisp 4-frame glowing pale-blue slash/cleave/thrust VFX + Parry Ring
    └── HitboxPivot (Node2D)                     # Rotated by facing direction to align Area2D damage/parry hitboxes
    ```
  * Sockets keep `z_index = 0`. Front/behind is set by their child order around `BodySprite` (`Player._layer_socket`), so held weapons still Y-sort with Neo behind props.
  * The `Player` script is shared by every scale. Its art files (animations JSON, anchors JSON, VFX sheets and shadow size) are `@export`s, so the 16 px Neo is a different scene, not a different script.
  * Held weapons are drawn deliberately **oversized** next to the chibi body, Moonshire-style. For example, the Starlight Sword is about 9×17 px against a Neo about 23 px tall.
  * **Universal Body Pose Reuse:** Only **4 core combat/exploration poses** (`Idle/Walk`, `Swing_Slash`, `Thrust_Aim`, `Block_Parry`) plus compact traversal poses (`Roll`, `Ledge Hop`, `Swim`, `Dive`) power all **5 Core Weapons (× 3 Forge Tiers) + Shield + 5 Dungeon Tools**. When Arthur upgrades a weapon to Tier 2 or Tier 3, GDScript swaps only a single standalone weapon PNG and VFX tint—zero body re-animation!
* **Collision Layer Standard (Bitmask Spec):**
  * `Layer 1`: World / Walls / Obstacles
  * `Layer 2`: Player (`CharacterBody2D`)
  * `Layer 3`: Player Hurtbox (`Area2D`)
  * `Layer 4`: Player Weapon / Shield Parry Hitbox (`Area2D`)
  * `Layer 5`: Enemy Body (`CharacterBody2D`)
  * `Layer 6`: Enemy Hurtbox (`Area2D`)
  * `Layer 7`: Enemy Attack / Projectile Hitbox (`Area2D` — e.g. Peapod seeds)
  * `Layer 8`: Interactables / Chests / Statues / Doors / Push-Blocks / One-Way Ledge Triggers
* **Overworld Terrain & Cliff-Wall Architecture (`OverworldTerrain`, full spec in [`overworld_terrain_architecture.md`](overworld_terrain_architecture.md)):**
  * **Carved-Valley & "Outdoor Room" Grammar:** Every overworld zone uses smooth continuous camera scrolling inside natural terrain walls—**2-tier stepped cliffs** (`0` = valley floor, `1` = walkable terrace/cliff rim, `2` = high scenic cliff wall) paired with **solid overlapping forest-canopy walls**, organic curved water basins, **animated cliff waterfalls**, and **cliff-face caves** (enterable grottos + cracked Axe/Bomb walls).
  * **Readable 2D Terrain-Grid Authoring:** Instead of building maps from rectangular `Rect2i` arrays or opaque `.tscn` tile bytes, zones author `HEIGHT_MAP` (`0`/`1`/`2`/`T`), `SURFACE_MAP` (`.`, `d`, `~`, `c`), and `FEATURE_MAP` (`S` front stairs, `W` waterfall, `G` cave grotto, `X` cracked wall, `B` bridge). A reusable `OverworldTerrain` builder resolves all convex + concave (inner) corners, 2-tier stacked faces, canopy overhangs, Layer 1 collisions, `LedgeEdge` hop zones, and multi-tier `terrain_height(pos)` automatically across all 6 regions (while preserving editor-painted `TileMapLayer` overrides).
  * **Terrain Transitions (16-variant corner sets):** Dirt, water, sand and similar ground types each come as a set of 16 tiles. The map marks which tile **corners** belong to the terrain, and each tile picks its variant from its 4 corners (index = `TL | TR<<1 | BL<<2 | BR<<3`). Every tile carries `ground` custom data (`grass`, `dirt`, `stone`, `wood`, `water`) for footstep dust.
* **TileMapLayer Custom Data & Traversal States (Godot 4):**
  * **Terrain Custom Data Layers:** Tag water tiles with `water_type` (`shallow`, `deep`, `current`) and cliff edges with `ledge_dir` (`Vector2i`, e.g. `DOWN`/`LEFT`/`RIGHT`) so Neo's controller knows when to trigger the contextual `A / Interact` hop prompt, splash particles, or Energy-draining swim state without spawning hundreds of extra Area2Ds.
  * **Expanded Player State Machine:** Phase 1 core (`IDLE`, `MOVE`, `ROLL`, `SLASH`, `SHIELD_HOLD`, `SHIELD_PARRY`, `HURT`) expands cleanly in Phases 2–3 with `LEDGE_HOP` (briefly disables Layer 1 collision during the parabolic jump arc + shadow offset), `SWIM`, `SWIM_DASH`, `DIVE` (temporary invulnerability + passes under water grates), and `DROWN_RESPAWN` (resets Neo to `last_safe_pos` for `½ Heart`).

---

## 6. Four-Phase Development Roadmap

### Phase 1: Vertical Slice / Working Demo
* **Status:** **Built once at 64 px.** That build has all 5 steps below, plus the HUD, dialogue box, Ari and the Living World pack (run, hit materials, breakables, sway, sitting/sleeping, forge fire). It is preserved as the git tag `legacy-64px-demo`. It is now being **rebuilt at 16 px** in Phase 1R: the code carries over and the art is redrawn.
* **Scope:** Playable build featuring:
  * **Arthur's Blacksmith House (Interior)** and the **Blacksmith Front Yard (Exterior)**;
  * Neo's 8-way movement with 4-way chibi sprites in `32×32` cells (`Idle`, `Walk`, `Run`, `Swing_Slash`, `Block_Parry`, `Roll`, `Sit`, `Sleep`);
  * the Layered Weapon-Socket system (Starlight Sword, Winged-Star Shield, Slash Arc & Parry VFX);
  * the Equipment Chest and the **Peapod** enemy.
* **Step-by-Step Build List:**
  1. **Core Autoloads & Project Setup:**
     * `320×180` `viewport` stretch with integer scaling, pixel snapping and the `Nearest` filter.
     * A `16×16` tile grid and `Camera2D` zoom `1`.
     * InputMap actions (PC + Android touch layer ready).
     * `GameState.gd` (tracks `has_sword`, `has_shield`, hearts, health in half hearts, `sols` and energy) and `SceneTransition.gd`.
  2. **Neo Player Controller (`player.tscn` / `player.gd`):** Layered Weapon-Socket node hierarchy (`ShadowSprite`, `BackSocket`, `BodySprite`, `HandSocket`, `HitboxPivot`) + State Machine (`IDLE`, `MOVE`, `ROLL`, `SLASH`, `SHIELD_HOLD`, `SHIELD_PARRY`, `HURT`, `RECOIL`, `SIT`, `SLEEP`).
  3. **Scene 1 — Arthur's House (`arthurs_house.tscn`):** `16×16` interior tilemap, fireplace `PointLight2D`, interactable **Equipment Chest** (grants Starlight Sword & Winged-Star Shield), and front door transition.
  4. **Peapod Enemy & Seed Projectile (`peapod.tscn` / `pea_projectile.tscn`):**
     * Peapod scuttles on 4 spider-like vine legs to maintain mid-range distance (`SCUTTLE`), plants its feet (`AIM_WINDUP`), and fires a `PeaProjectile` (`SPIT`).
     * Holding Shield blocks the seed; pressing Shield within a `0.3s` parry window reflects the seed back at `1.8×` speed (`is_reflected = true`), putting the Peapod into a `STUNNED` state for Neo to rush in and finish with Sword slashes.
  5. **Scene 2 — Blacksmith Front Yard (`blacksmith_yard.tscn`):** Fenced garden with cuttable grass tufts (dropping Sols/hearts) and 2–3 Peapods.

### Phase 1R: 16 px Reboot (Core Slice Merged to `main`; Overworld Cliff-Wall Upgrade Next)
Full reboot history: [`reboot_plan.md`](reboot_plan.md). Overworld cliff-wall blueprint: [`overworld_terrain_architecture.md`](overworld_terrain_architecture.md).
* **R0 — Vibe test (done):** `scenes/levels/vibe_test.tscn` at `320×180` with `16×16` tiles and `32×32` Neo.
* **R1 — Style guide & core cast/tiles (done):** Approved Option A Minish Cap Neo (all 9 sheets + weapons), 45-colour Option A palette, Ari (Whisp), 4 Peapod variants, Arthur, Princess Ira (Human), General Andres, Dawnhearth houses/village/interior packs, and lively water.
* **R2 — Port the core (done):** Retuned `Player` (run, roll, shield-walk, parry, sit, sleep, ledge hop), Peapod, Ari, `Fx`, hit materials, and 16 px Pixel HUD / Dialogue Box / Pause Menu (`verify_ui16`, `verify_house16`, `verify_field`).
* **R3 — Rebuild Phase 1 slice (v1 merged; Cliff-Valley v2 next):**
  * Spacious `20×12` L-shaped **Arthur's House** (`arthurs_house_16.tscn`) and initial **Dawnhearth Field** (`dawnhearth_field.tscn`) merged to `main`.
  * **Next (R3.5 — Overworld Cliff-Wall Architecture Template):** Build the 16 px Overworld Wall Art Kit (convex+concave 2-tier cliffs, animated waterfall, open/cracked cliff caves, solid forest canopy), implement the reusable `OverworldTerrain` 2D grid autotiler, and rebuild **Dawnhearth Field** into a cliff-carved valley with an enterable starter cliff grotto (`dawnhearth_cave_16.tscn`) as the blueprint for Regions 1–6.

### Phase 2: Core Loop & Region 1 Mini-Dungeon
* **Scope:** Pixel HUD at 320×180 (4 Hearts, Auto-Recharging Energy Bar, Equipped Weapon/Tool slots, Sols counter; quiet like Moonshire), **Contextual A-Button One-Way Ledge Hopping**, **Shallow Wading & Energy-Limited Calm-Water Swimming (+ Swim-Dash / Drown Reset)**, Princess Ira Whisp companion (light + controllable grate-squeeze puzzle mode), **Overgrown Vine Shrine (Dungeon 1)**, **Vine-Hookshot** tool chest, **Mother Peapod** boss fight, and **The Verdant Regalia (Crowned Shard #1) + Dash** unlock.

### Phase 3: Full Kingdom Content & Core Systems
* **Scope:** **Crownhaven Hub Town** (with Grimalkin Bounty Guild & Loomwing Archive), **Regions 2–5** (including the **Serenes' Tide-Scale Charm** in Region 3 unlocking strong-current swimming & **Dive-Under** grate/projectile dodges) & **Philadeia Castle**, all **13 Races**, Arthur's 3-Tier Weapon Forge, Goddess Phyllis Save Statues + **Skavian Feather Flute Fast-Travel**, Regional Money-Snatchers (Goblin/Bandit/Thief/Ninja), **Memory Shard** flashback system, Day/Night cycle, and the **4 "Defy Destiny" Endings** (gated by the Royal Crest, the Vault Memory, and the 13 Racial Bonds).

### Phase 4: Polish, Audio & PC/Android Release
* **Scope:** Hit-stop, screen shake, particle effects, Day/Night adaptive soundtrack & combat SFX, Title Screen & 100% Completion menu, Android Virtual Touch Controls tuning, and Windows/Linux + Android APK/AAB exports.

---

## 7. AI Development & Art Pipeline Playbook (Claude Code + Antigravity + Gemini Web)

### A. Dual-Agent Coding Strategy: Maximizing Claude Code & Antigravity Limits
To prevent burning through your **Claude Code** and **Antigravity** limits while keeping code quality sky-high, use **Code-First Godot Architecture** and **Strategic Model Routing**:

#### 1. The "Code-First Godot" Rule (Saves ~70% of Tokens & Prevents Scene Corruption)
* **Never let AI agents generate giant, monolithic `.tscn` files with embedded sub-resources.** Godot `.tscn` files filled with raw TileMap byte arrays or 40 `AnimationPlayer` tracks eat thousands of tokens and break UIDs.
* **Instead:**
  * Keep `.tscn` files minimal (node hierarchy only).
  * Build animations, state machines, and enemy data in **pure `.gd` scripts** and clean `.tres` custom `Resource` files (e.g., `WeaponData.tres`, `EnemyStats.tres`) plus `neo_socket_anchors.json`.
  * Create a procedural/scripted `SpriteSheetLoader.gd` helper that auto-builds `SpriteFrames` from standardized PNG grid sheets at runtime or via an `@tool` script!

#### 2. The Shared Memory Bridge (`CLAUDE.md` + `PROGRESS.md`)
Place two lightweight markdown files in the root of your Godot repository so **Claude Code** and **Antigravity** share the exact same brain when you switch tools upon hitting a usage limit:
* **`CLAUDE.md` (Read by both Claude Code and Antigravity):** Points to this Master Plan, lists the 8 Collision Layers, Layered Weapon-Socket node paths, folder structure, and enforces GDScript 2.0 static typing (`var speed: float = 160.0`).
* **`PROGRESS.md` (The Baton Pass File):** At the end of every coding task (or right when you hit 85–90% of a session limit), have the active agent update `PROGRESS.md` with:
  * *Completed in last session*
  * *Current active file & exact next task*
  * *Known bugs / pending tests*
  When you switch from Claude Code to Antigravity (or vice versa), simply say: *"Read `CLAUDE.md` and `PROGRESS.md` and continue the next task."* Zero tokens wasted re-exploring the repo!
* **Same branch, same folder:** both agents work in the same project folder. Check `git branch --show-current` before starting. Reboot work lives on `reboot/16px`. Never discard the other agent's uncommitted files.

#### 3. Model Routing Matrix (What to Run Where)
| Task Type | Primary Choice | Failover / Quota-Saver Choice | Why |
| :--- | :--- | :--- | :--- |
| **Core Architecture, State Machines & Complex Boss AI** | **Claude Code (Sonnet 4.6)** or **Antigravity (Gemini Pro / High)** | Save **Opus** only for tricky multi-system architectural debugging | Sonnet & Gemini Pro write clean, typed GDScript 4.x state machines at a fraction of Opus quota usage. |
| **Scene Wiring, UI HUD, Dialogue JSONs, Item Resources & Bug Fixes** | **Antigravity (Gemini Flash / Pro)** | Claude Code (Sonnet) | High-volume data files (13 races dialogue, Memory Shard tables, HUD tweaks) consume lots of output tokens—offload these to Antigravity to preserve Claude Code limits for core mechanics! |
| **Sprite Sheet Generation, Animation & Palette Cleanup** | **Antigravity (Image Generator + Python shrink / palette-snap / QA scripts)** | **Gemini Web App** (for character concept sheets and set-piece concepts) | Keeps all asset pipelines inside Antigravity and Gemini Web App so Claude Code uses 0 tokens on art tasks. |

---

### B. Art Pipeline: 16 px Chibi Pipeline (Gemini + Shrink + Hand Cleanup)

At 16–32 px every pixel is placed on purpose. Image generators such as Gemini paint large, pixel-*styled* pictures with an uneven grid and stray colours, so they are a **starting point, not the final asset**.

The rule is: **generate big → shrink → snap to the palette → clean by hand → animate by moving pixels.** Never ask the generator for every animation frame; that's what makes frames "boil".

#### 1. Standardized Sizes

* **Environment tiles:** `16 × 16` on `TileMapLayer`.
  * Terrain transitions (dirt, water, sand, …) are 16-variant **corner sets** (see Section 5).
  * **Overworld Wall Art Kit** (full atlas specs in [`overworld_terrain_architecture.md`](overworld_terrain_architecture.md)):
    * `overworld_cliffs_16px.png` (`192 × 128`, `12 × 8` tiles): outer + **concave inner** plateau rims, 2-row cliff faces with inner-turn joints, **2-tier stackable** rock seams, and strictly orthogonal **front-facing (N/S) carved stairs** (`1`/`2`/`3`-wide).
    * `anim_cliff_waterfall_4f.png` (`32 × 32` × 4f @ 8 FPS) + `anim_waterfall_splash_4f.png` (`32 × 16` × 4f @ 8 FPS) for cliff-face waterfalls.
    * `cliff_caves_16px.png` (`144 × 32`): `48 × 32` cliff-face stamps for open arched grottos, cracked bombable/axe-breakable rock walls, and blasted openings.
    * `overworld_canopy_16px.png` (`128 × 96`, `8 × 6` tiles): *ALttP* / *Minish Cap* solid overlapping forest-canopy walls with outer + concave inner corners and south trunk-shadow skirts.
* **Hero & humanoid NPC sprites (Neo, Arthur, Ira, tribal NPCs):**
  * **Frame cell:** **`32 × 32`**. The body is about `16–18 × 22–24`, centred on x = 16. The bottom outline sits at y = 29, and the pivot (feet) is `(16, 30)`.
  * **Minish Cap proportions:** the head, hair included, is about half the height. The torso is small, the arms are short stubs with 2 px hands, and the legs are 3–4 px with small boots.
  * **Faces:** two big eyes, each about 2 × 3 px (a dark pupil and a white highlight), wide apart and just under the bangs. Add a 1–2 px mouth only for strong expressions.
  * **Design source:** the character's concept sheet in `art_raw/sources/` (for Neo, `neo_concept.jpg`), never an older pixel sprite. The full Neo spec is in `reboot_plan.md` section 11.
  * **3-row layout:** `Row 0 = Facing Down`, `Row 1 = Facing Up`, `Row 2 = Facing Right`. Godot flips (`flip_h`) for **Left**.
  * **Body sheets** (weapons are never drawn in; they come from the sockets). Frame counts are the R0 placeholder counts, and R1 confirms the final ones:
    * `neo_idle_32x32.png`: 4 frames @ 4 FPS (breathing bob).
    * `neo_walk_32x32.png`: 4–6 frames @ 8 FPS (short-legged step + bob). Run reuses it faster until a run sheet exists.
    * `neo_swing_32x32.png`: 5 frames @ 15 FPS (wind-up, strike, follow-through, 2 settle).
    * `neo_roll_32x32.png`: 6 frames @ 16 FPS (crouch, 4-frame tucked ball, recover).
    * `neo_block_32x32.png`: 2 frames (guard + parry thrust). Also `neo_sit_32x32.png` and `neo_sleep_32x32.png`.
    * *(Phases 2–3)* thrust/aim and traversal sheets (`Ledge Hop`, `Swim`, `Dive`).
  * **Data:** each sheet set has `data/<id>_animations.json` (`cell_size [32, 32]`) for `SpriteSheetLoader`, and Neo has a socket anchors JSON giving the hand/back points per frame.
* **Standalone weapons, shields & VFX:**
  * **Weapons & tools:** one small transparent PNG each, drawn blade-up, about `9 × 17` for the sword. They are deliberately oversized next to the chibi body. The hilt pivot sits on the grip.
  * **VFX:** `32 × 32` 4-frame slash arcs, `24 × 24` 4-frame parry rings, and chunky white smoke puffs, all on the same pixel grid.
* **Enemies:** `16 × 16` (tiny critters) or `32 × 32` (Peapod, Goblins).
* **Mini-bosses / bosses:** `48 × 48` mini-bosses and `64 × 64` main bosses (larger one-offs such as Mother Peapod are fine).
* **Dialogue portraits:** `48 × 48`, 6 moods (`neutral`, `happy`, `angry`, `surprised`, `sad`, `embarrassed`). They are for **other characters only, not Neo**.
* **Props & buildings:** drawn at native density. The **foot = bottom-centre** of the image (where `AtlasProp` puts its origin). Add every region to the asset manifest.

#### 2. Palette, Outlines & Light
* **One shared palette** of 32–48 colours, used by every asset. It is built in R1 from Neo's approved colours: clear and fairly saturated, as in Minish Cap. The earlier 44-colour draft in `assets/palette/` is set aside.
* **Outline:** 1 px **near-black** around each character, prop and building silhouette (replacing R0's `#2a2433`).
  * Lines inside a sprite use the darkest tone of that material, not the outline colour.
  * Ground tiles have no outline; they use soft shading and a lighter rim where grass meets dirt, water or a cliff edge.
* **Light:** always from the **top-left**. Use 3 tones per material (highlight, base, shadow), with no gradients, no dithering noise, and no semi-transparent pixels except ground shadows. A character uses about 12–16 colours, **at most 20** in fixed palette slots (reboot plan decision 8, 2026-11-28).
* **Shadows:** a flat dark ellipse under every standing object.
* **Readability test:** fill a sprite solid black. If you can still tell who or what it is from the silhouette plus one or two signature colours, it works.

#### 3. Division of Labor
* **Gemini Web App:**
  1. Character and race **model sheets** in Minish Cap sprite style (front, back, right side), made from the character's concept sheet as an attached image.
  2. Building and set-piece concepts (houses, giant trees, shrines).
  3. Title-screen and ending key-art concepts.
* **Antigravity:**
  1. **Shrink + palette-snap scripts:** scale the Gemini art down to target size, then snap every colour to the shared palette.
  2. **Hand cleanup** to the Minish Cap rules above: a near-black 1 px outline, big 2 × 3 px eyes, 3 tones per material, and no stray pixels.
  3. **Animation:** move pixels from the cleaned idle frame. Never regenerate each frame.
  4. **Tilesets:** 16-variant corner sets, cliffs, plus props and buildings with exact regions in the manifest.
  5. **QA before delivery:** size and grid check, palette check, silhouette test, no stray semi-alpha, and feet on the pivot line. Then Godot-ready PNGs plus the animations / anchors JSON.
* **Claude Code:** wiring, code, levels and test suites (`tests/verify_*.gd`).
* **The user:** approves every asset in game before it counts as done.

#### 4. Ready-to-Use Gemini Prompts (concepts only; final art is shrunk and cleaned)

Attach the character's concept sheet from `art_raw/sources/` to every character prompt. Don't attach screenshots from Minish Cap or other games: Gemini tends to copy the character it sees instead of borrowing the style. The words below describe the style.

* **Neo — model sheet** (attach `art_raw/sources/neo_concept.jpg`):
  > *"Use the attached character sheet as the design reference. Redraw this same character, Neo, as a sprite for a top-down action-adventure game, in the pixel-art style of The Legend of Zelda: The Minish Cap (Game Boy Advance).*
  >
  > *Layout: three sprites side by side on one plain, flat, solid #FF00FF magenta background, with nothing else in the image: front view (facing the camera), back view, and right side view (facing right). All three are the same height, with their feet on the same line and even spacing.*
  >
  > *Pixel style:*
  > *- True low-resolution pixel art. Each sprite is about 18 pixels wide and 24 pixels tall on a 32×32 pixel grid, scaled up so every pixel is a crisp, equal-sized square. No anti-aliasing, blur or half pixels.*
  > *- Chibi proportions: the head and hair take up about half of the sprite's height. Small body, short stubby arms with tiny hands, short legs and two small boots.*
  > *- Big expressive eyes: each eye is about 2 pixels wide and 3 pixels tall, with a dark pupil and a white highlight, set wide apart just under the bangs.*
  > *- A 1-pixel near-black outline around the whole sprite. Lines inside the sprite use a darker shade of that colour, not black.*
  > *- Clear, bright, fairly saturated colours with 3 shades per material (light, base, shadow), lit from the top-left. About 12–16 colours in total. No gradients, dithering, noise or texture.*
  > *- Simple shapes: the hair is a few big clumps with small highlights, and the armour is simple silver shapes with one highlight each.*
  >
  > *Keep his design from the character sheet, simplified:*
  > *- messy, shaggy ice-blue hair with bangs over the forehead (his most recognisable feature)*
  > *- big light-blue eyes*
  > *- a dark navy scarf wrapped around his neck, with a small gold pin on his right collar*
  > *- silver shoulder plates and a silver chestplate over a dark navy tunic, with one brown strap across the chest*
  > *- a long, tattered dark navy cape behind him: visible at his sides in the front view, covering his back in the back view*
  > *- a brown belt, dark olive-brown trousers, silver knee guards, brown boots and dark gloves*
  >
  > *He stands idle, relaxed, with empty hands at his sides. Leave out the sword, the shield, any text or labels, the ground shadow and any scenery. He is an original character: no pointed cap, no pointed ears, no green tunic."*

* **Neo — reroll lines** (send in the same Gemini chat when a result is close but off):
  * Too detailed: *"Simpler and chunkier: bigger head and eyes, fewer colours, fewer small details. Keep everything else the same."*
  * Not crisp: *"Make it true pixel art: every pixel a clean, equal square on a strict grid, with no soft edges or anti-aliasing."*
  * Hair drifting: *"Keep his hair ice-blue and shaggy like the character sheet, in 4–5 big clumps with bangs over the forehead."*
  * Looks like another game's hero: *"Follow the character sheet's design only. Remove anything that looks like a different game character."*

* **Peapod enemy — model sheet** (attach `art_raw/sources/peapod_concept.jpg`; used after Neo is approved):
  > *"Use the attached concept as the design reference. Redraw this creature as a sprite for a top-down action-adventure game, in the pixel-art style of The Legend of Zelda: The Minish Cap (Game Boy Advance). Three views side by side (front, back, right side) on a plain, flat, solid #FF00FF background. True low-resolution pixel art, about 20 pixels tall on a 32×32 grid, every pixel a crisp square, no anti-aliasing. 1-pixel near-black outline, 3 shades per colour, lit from the top-left, no gradients or dithering, no shadow. Creature: 'Peapod', a mischievous plant monster with a round green pea-pod head, a leafy crest and a puckered spitting mouth, on 4 short thorny spider-like vine legs."*

* **Dawnhearth / Arthur's Yard tiles & props** (used after Neo is approved):
  > *"Top-down pixel-art tileset concept on a strict 16×16 grid, in the style of The Legend of Zelda: The Minish Cap (Game Boy Advance): lush and detailed, with clear colours, and the ground a little calmer than the characters. Include patterned meadow grass, a dirt path with soft grass edges, pond water with a sandy bank, a rounded cliff with a layered rock face, a cuttable bush and tall grass (whole and cut), boulders, wildflowers, a round leafy oak, a pine and a wooden fence. Light from the top-left. Near-black outlines on objects only, none on ground tiles. Plain, flat, solid background."*

---

## 8. Reference Techniques Library — *Minish Cap* × *Moonstone Island* (PROPOSALS, NOT DECIDED)

> [!WARNING]
> **Nothing in this section is final.** It lists techniques found by analysing *The Legend of Zelda: The Minish Cap* (decompiled source) and *Moonstone Island* (shipped game data), with options for Neo's Quest. **Claude Code and Antigravity: before building any `RT-…` item, ask the user which option they want, suggest your pick and why, and wait for the answer.** When the user decides, fill in the *Decision* column below and note it in `PROGRESS.md`. If an item conflicts with sections 1–7, sections 1–7 win until the user says otherwise.
>
> Full analysis with measured numbers, sources and confidence tags: [`reference_techniques_tmc_moonstone.md`](reference_techniques_tmc_moonstone.md). Both games are **technique and feel references only**; never copy their code, maps, sprites or text.

### A. Key measured numbers (for tuning, not targets)
| Value | *Minish Cap* (60 fps) | *Moonstone Island* | Neo 16 px today |
| :--- | :--- | :--- | :--- |
| Walk | 75 px/s | 100 px/s (on a 640×400 view), top speed in 0.1 s | 72 px/s |
| Shield / Bow walk | 45 px/s (60 %) | — | 30 px/s |
| Sword charge walk | 52.5 px/s (70 %) | — | — |
| Gust Jar walk | 30 px/s (40 %) | — | — |
| Roll | 120 → 180 px/s burst, speed and i-frames set per animation frame | — | 135 px/s |
| Swim / stroke burst | 45 / 90 px/s (decays) | Flippers needed | planned |
| Dive | 2.0 s timed toggle on B | — | planned (Region 3) |
| Ledge jump | automatic after pushing ~83 ms (instant while dashing) | `upLedge` / climb | `[E]` contextual |
| Pit / drown penalty | respawn at last safe tile, −¼ heart, 0.53 s i-frames | faint at 0 Stamina | drown: −½ heart |
| Enemy sight | home-box leash + same collision layer | 140 px chase, 360° | same-height rule exists |

### B. Proposal index
| ID | Area | Technique (source) | Suggested for Neo | Phase | Decision |
| :--- | :--- | :--- | :--- | :--- | :--- |
| RT-MOV-02 | Movement | Per-state speed table: shield, charge, tool, swim (TMC) | One `_speed_for_state()` table in `Player` | 1R/2 | **Decided 2026-11-28, built (C2):** the table is in; walk stays 72, shield walk 43 px/s (60 %) with `shield_walk` at 9 fps; charge/tool/wade/swim are stubs |
| RT-MOV-03 | Movement | Roll speed and i-frames set per animation frame (TMC) | `speed_scale` / `iframes` per frame in the animations JSON | 1R/2 | **Decided 2026-11-28, built (C2):** Option A. Roll events give 110 → 135 → 180 → ease, with i-frames on frames 1–3. The hand-over into walk/run is kept |
| RT-MOV-04 | Movement | Roll interruptions; bounce off walls (TMC `PlayerBounce`) | Bounce back about 1 tile with dust, a star and a shake | 1R/2 | **Decided 2026-11-28, built (C2):** `roll_bounce_distance` 16 on head-on wall hits only |
| RT-MOV-05 | Movement | Tile surface types: ice, swamp, conveyor, ladder, pit, slope (TMC) | Extend `ground` custom data into a `surface` enum | 1R/2 | *pending* |
| RT-TRV-01 | Traversal | Auto ledge-hop after a short push (TMC) | Keep `[E]`, auto-hop, or **both** (recommended) | 2 | *pending* |
| RT-TRV-02 | Traversal | Pits, including pits that drop to the floor below (TMC) | `surface = pit` + optional `pit_exit` | 2 | *pending* |
| RT-TRV-03 | Traversal | Swim stroke burst + 2 s dive toggle (TMC) | Tune `SWIM`, `SWIM_DASH`, `DIVE` | 2–3 | *pending* |
| RT-TRV-04 | Traversal | One "respawn at last safe tile" routine for pits, water and lava (TMC) | `Player.respawn_safe(damage)` | 1R/2 | *pending* |
| RT-TRV-05 | Traversal | Wind affects movement and flight (Moonstone) | `WindZone` in Region 4 (or weather everywhere) | 3 | *pending* |
| RT-TRV-06 | Traversal | Limited fast travel that is upgraded to unlimited (Moonstone) | Keep Skavian unlimited (recommended) | 3 | *pending* |
| RT-TRV-07 | Traversal | Player-placed bridges (Moonstone) | Florakin vine-bridges on marked gaps | 3 | *pending* |
| RT-TRV-08 | Traversal | The following companion gives a passive perk (Moonstone) | Ari perks from Racial Bonds, one active slot | 3 | *pending* |
| RT-WLD-01 | World | Tile entities for chests, bomb walls, drop tables, hints (TMC) | `TileMarker` + one shared loader | 1R/2 | *pending* |
| RT-WLD-02 | World | Two collision layers for bridges over paths (TMC) | Formalise `ground` / `raised` layers | 2 | *pending* |
| RT-WLD-03 | World | Identical atlas layout across biomes and seasons (Moonstone) | Fixed slot layout for all region atlases; swap tilesets | 3 | *pending* |
| RT-WLD-04 | World | Hand-made templates placed procedurally on a grid (Moonstone) | Hand-made main path; optional procedural side caves | 3 | *pending* |
| RT-WLD-05 | World | Flag-driven room state changes (TMC) | `Level._apply_story_state()` | 2–3 | *pending* |
| RT-WLD-06 | World | Animated tiles from a data table (Moonstone) | JSON table driving `OverworldTerrain` animation | 1R/2 | *pending* |
| RT-WLD-07 | World | Difficulty by distance from home (Moonstone) | Difficulty by number of Regalia held | 3 | *pending* |
| RT-DGN-01 | Dungeons | Tool found mid-dungeon, then used 3 ways, then the boss (TMC) | Checklist per dungeon | 2–3 | *pending* |
| RT-DGN-02 | Dungeons | Dungeons grow 20 → 60 rooms (TMC) | 12 → 30 rooms, or a flat 12–16 | 2–3 | *pending* |
| RT-DGN-03 | Dungeons | Single-screen rooms on a grid, one gimmick per dungeon (Moonstone) | 20×11-tile room templates; snapping camera? | 2 | *pending* |
| RT-DGN-04 | Dungeons | Reusable puzzle parts (both games) | Switch, doors, cracked wall, spikes, darts, platforms, teleports… | 2 | *pending* |
| RT-DGN-05 | Dungeons | Doors seal until the room is clear (TMC `fightManager`) | `FightRoom` script | 2 | *pending* |
| RT-ENM-01 | Enemies | 6-slot handler table per enemy (TMC) | `EnemyBase` with tick, hit, knockback, death, stun and tool-grab hooks | 1R/2 | *pending* |
| RT-ENM-02 | Enemies | Home-box leash + same-layer targeting (TMC) | `home_rect` + `target_in_reach()` | 1R/2 | *pending* |
| RT-ENM-03 | Enemies | Variant tables per type (TMC) | `EnemyData.tres` per variant | 2 | *pending* |
| RT-ENM-04 | Enemies | Always stop, face Neo and wind up before attacking (TMC) | ≥ 0.35 s readable tell rule | 2 | *pending* |
| RT-ENM-05 | Enemies | Sight radius, "!" alert, food lures, stealth perks (Moonstone) | Light stealth? | 3 | *pending* |
| RT-TOOL-01 | Tools | Every item has a combat, puzzle and traversal use (TMC) | Audit all 10 weapons and tools | 2 | *pending* |
| RT-TOOL-02 | Tools | Tools strip enemy defences (TMC Gust Jar vs Peahat) | One counter-enemy per tool | 2–3 | **Decided 2026-12-09 (roster level):** every tool has 2–3 counter-enemies in [`enemy_roster.md`](enemy_roster.md); not built yet |
| RT-TOOL-03 | Tools | Movement penalty while using a tool (TMC) | 70 / 60 / 40 % speeds | 2 | *pending* |
| RT-TOOL-04 | Tools | Radial Quick Wheel (Moonstone) | Hold for the wheel, tap to cycle | 3 | *pending* |
| RT-TOOL-05 | Tools | Tween-driven throws such as the boomerang (Moonstone) | Curves for the boomerang, ember cores and hookshot | 3 | *pending* |
| RT-SYS-01 | Systems | Loot as `[chance %, min, max]` (Moonstone) | Same format in `drop_tables.json` | 2 | *pending* |
| RT-SYS-02 | Systems | Single strings table (Moonstone) | `data/strings.json` for UI text | 2 | *pending* |
| RT-SYS-03 | Systems | Companion hint zones (TMC `ezloHintManager`) | `HintZone` → Ari lines | 2 | *pending* |
| RT-SYS-04 | Systems | Layered paper-doll + recolour keys (Moonstone) | Crownhaven crowd NPCs | 3 | *pending* |

### C. Questions to settle with the user first
Ledge-drop style · shield-walk speed · pits and drop-down floors · dungeon camera (snap or scroll) · dungeon size budget · Ari perks versus the no-charms guardrail · procedural side caves · order-adaptive difficulty · light stealth · Quick Wheel · wind scope · player-made shortcuts · paper-doll crowd NPCs. The full wording is in section 8 of the reference file.
