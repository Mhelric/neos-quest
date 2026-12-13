# Gemini Prompts: Enemy Character Sheets

> These prompts make the character sheets for the 20 enemies in [`enemy_roster.md`](enemy_roster.md). Every sheet follows the approved Peapod sheet, `art_raw/sources/peapod_charsheet.jpg`:
>
> | Part | Content |
> |---|---|
> | Title | Name at the top left |
> | Top row | FRONT, BACK and SIDE views |
> | Bottom row | ATTACK and DEATH poses |
> | Background | Plain white, bold cartoon style |
>
> Once the user approves a sheet, it becomes the design source for that enemy's 16 px sprite.

## Progress (updated 2026-12-11)

| # | Enemy | Sheet | Variants |
|---|---|---|---|
| 1 | Peapod | ✅ | not needed |
| 2 | Snagtooth Lancer | ✅ | ✅ |
| 3 | Mallow | ✅ | ✅ |
| 4 | Nightflit | ✅ | ✅ |
| 5 | Rootgnasher | ✅ | ✅ |
| 6 | Clinkerback | ✅ | ⬜ |
| 7 | Scorchtoad | ⬜ | ⬜ |
| 8 | Brimstone Gullet | ⬜ | ⬜ |
| 9 | Bilge-Bomber | ⬜ | ⬜ |
| 10 | Fumefin | ⬜ | ⬜ |
| 11 | Ripplejaw | ⬜ | ⬜ |
| 12 | Dustfang | ⬜ | ⬜ |
| 13 | Squallshrike | ⬜ | ⬜ |
| 14 | Glare-Idol | ⬜ | ⬜ |
| 15 | Umbraling | ⬜ | ⬜ |
| 16 | Gearwarden | ⬜ | ⬜ |
| 17 | Oathguard | ⬜ | ⬜ |
| 18 | Aegis Glutton | ⬜ | none |
| 19 | Gloamclutch | ⬜ | none |
| 20a | Goblin Cutpurse | ⬜ | none |
| 20b | Forest Bandit | ⬜ | none |
| 20c | Hobgoblin Raider | ⬜ | none |
| 20d | Dark Elf Rogue Ninja | ⬜ | none |

**Done:** 6 of 23 sheets and 4 of 16 variant sheets.

---

## How to use them (Gemini Nano Banana 3)

1. Open a **new chat for each enemy**, so designs don't bleed into each other.
2. **Attach `art_raw/sources/peapod_charsheet.jpg`**. It sets the style and layout only. Attach nothing from other games.
3. Paste the enemy's **Sheet** prompt.
4. When the sheet is right, send its **Variants** prompt in the same chat.
5. Save the results as `art_raw/sources/<file>_charsheet.jpg` and `art_raw/sources/<file>_variants.jpg`.

**Fix-up lines** (send in the same chat):
- Copied the Peapod: *"Keep only the drawing style and layout of the reference. The creature must look nothing like the Peapod."*
- Too busy: *"Simpler and chunkier: bigger shapes, fewer small details. Keep everything else the same."*
- Views don't match: *"Keep the same design, colours and proportions in all five drawings."*
- Death pose unclear: *"Make the death pose read instantly: collapsed, X eyes, faded colours, a small puff of dust or smoke."*
- Looks like another game's monster: *"Make it more original: change the silhouette and remove anything that looks like a creature from another game."*

---

## 1. Peapod ✅

The sheet is `art_raw/sources/peapod_charsheet.jpg` (FRONT, BACK, SIDE, ATTACK, DEATH).

---

## 2. Snagtooth Lancer ✅

Save as `snagtooth_lancer_charsheet.jpg` and `snagtooth_lancer_variants.jpg`

**Sheet** ✅

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "SNAGTOOTH LANCER" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A scrappy, wiry goblin spear-runner. Olive-green skin, long droopy pointed ears, a big underbite with one crooked snaggletooth, beady yellow eyes, red war-paint stripes across the cheeks. Patched rust-brown leather vest, a headband of twigs and bone beads, bare knobbly feet. Carries a crooked wooden spear tipped with a flint shard and tied feathers. **ATTACK:** charging to the right with the spear lowered, body leaning far forward, a dust trail kicked up behind its feet. **DEATH:** flat on its back with spinning stars and X eyes, the spear snapped in two beside it, a small puff of smoke rising."*

**Variants** ✅

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "SNAGTOOTH LANCER VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Snagtooth Clubber** (Region 2): bulkier and ash-smudged, holding a spiked wooden club instead of a spear. **Snagtooth Torchbearer** (night): holding a burning torch on a pole, warm orange light on its face."*

---

## 3. Mallow ✅

Save as `mallow_charsheet.jpg` and `mallow_variants.jpg`

**Sheet** ✅

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "MALLOW" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Keep it tiny and simple: a round, chunky silhouette with few details, because the final sprite is only 16×16 pixels. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A small round jelly drop with a soft gummy shine. Mossy green with darker moss specks, a tiny two-leaf sprout on top, two dot eyes and a wobbly smile. **ATTACK:** stretched tall in mid-leap toward the right, angry eyes, with motion lines below it. **DEATH:** splattered into a flat green puddle with X eyes, its leaf sprout lying on top and two tiny droplets flying off."*

**Variants** ✅

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "MALLOW VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: four elemental Mallows after the base Mossmallow: **Embermallow** (orange with a cracked dark crust and a flickering flame tuft); **Tidemallow** (see-through blue with a bubble inside and a droplet tuft); **Stormmallow** (yellow with violet sparks and a zig-zag spark tuft); **Duskmallow** (deep purple with semi-transparent edges and a starry glow inside)."*

---

## 4. Nightflit ✅

Save as `nightflit_charsheet.jpg` and `nightflit_variants.jpg`

**Sheet** ✅

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "NIGHTFLIT" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Keep it tiny and simple: a round, chunky silhouette with few details, because the final sprite is only 16×16 pixels. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A small, round, fuzzy flyer: a plum-and-grey fluffball body, two big leathery wings with scalloped edges, oversized pointed ears, two tiny fangs and big glowing amber eyes. It must clearly be a bat-like beast, not a moth or a fairy. Show it hovering with its wings spread in the FRONT, BACK and SIDE views. **ATTACK:** swooping down to the right with its wings swept back and its fangs bared. **DEATH:** spiralling down with its wings folded, X eyes and a few loose fur tufts floating away."*

**Variants** ✅

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "NIGHTFLIT VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Cinderflit** (Region 2): charcoal fur with glowing ember-orange wing tips. **Gloomflit** (night): deep indigo with faintly glowing blue wing veins."*

---

## 5. Rootgnasher ✅

Save as `rootgnasher_charsheet.jpg` and `rootgnasher_variants.jpg`

**Sheet** ✅

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "ROOTGNASHER" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A stubby burrowing beast made of bark and roots: a low, rounded body like a mole crossed with an armadillo, a ridge of thorns along its back, big flat digging claws, small squinting green eyes, and a wide mouth full of wooden peg teeth. Brown bark plates with mossy green patches. **ATTACK:** bursting up out of the soil with its jaws wide open and claws raised, dirt chunks flying around it. **DEATH:** keeled over on its side, half sunk into loose soil, its bark cracked, roots and thorns gone limp and wilted, X eyes."*

**Variants** ✅

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "ROOTGNASHER VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Ashgnasher** (Region 2): ash-grey bark with smouldering orange cracks, puffs of ash around its claws."*

---

## 6. Clinkerback

Save as `clinkerback_charsheet.jpg` and `clinkerback_variants.jpg`

**Sheet** ✅

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "CLINKERBACK" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A chunky beetle whose domed shell is made of dark volcanic slag plates with glowing orange seams between them. Short stubby legs, a small blunt horn and tiny stubborn eyes. **ATTACK:** curled up into a tight shell ball, rolling fast to the right with sparks and motion lines. **DEATH:** flipped on its back with its legs in the air, the shell cracked open, the orange glow faded to dull grey, a curl of smoke."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "CLINKERBACK VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Obsidian Clinkerback**: glossy black shell with a purple sheen. **Coralback** (Region 3): pink-and-white coral shell with barnacles and seaweed."*

---

## 7. Scorchtoad

Save as `scorchtoad_charsheet.jpg` and `scorchtoad_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "SCORCHTOAD" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Keep it tiny and simple: a round, chunky silhouette with few details, because the final sprite is only 16×16 pixels. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A small round toad with warty red-orange skin like cooling lava crust, a glowing yellow belly, puffy cheeks and heavy-lidded eyes. **ATTACK:** landing a belly-flop after a big hop, with a ring of ember splashes bursting out around it. **DEATH:** flattened like a pancake, its glow gone to dark grey crust, X eyes, a thin curl of smoke rising."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "SCORCHTOAD VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Rimetoad** (Region 3 caves): icy blue-white skin, frosty breath, and frost crystals instead of embers."*

---

## 8. Brimstone Gullet

Save as `brimstone_gullet_charsheet.jpg` and `brimstone_gullet_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "BRIMSTONE GULLET" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A creature that lives inside a rocky volcanic vent and never leaves it: a big jaw crusted with basalt rock, stubby basalt teeth, a molten glow deep in its throat, and one small eye on a short stalk. Draw it sitting in its round vent of cracked rock in all views. With its jaw closed, it looks like a harmless rocky mound. **ATTACK:** jaw thrown wide open, breathing a cone of fire to the right. **DEATH:** jaw hanging slack, its rock crust cracked and crumbling, the inner glow gone out, smoke drifting up, the eye stalk drooping with an X eye."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "BRIMSTONE GULLET VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Tar Gullet** (Castle sewers): black dripping tar instead of lava, set in an old brick drain."*

---

## 9. Bilge-Bomber

Save as `bilge_bomber_charsheet.jpg` and `bilge_bomber_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "BILGE-BOMBER" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A stocky, pot-bellied hobgoblin dock worker, bigger and heavier than a goblin: blue-grey skin, small tusks, a knotted bandana, a torn striped shirt and rolled-up trousers. A canvas satchel full of round clay bombs with rope fuses hangs at its side, and a smouldering match-cord is tucked behind one ear. **ATTACK:** throwing a lit bomb overhand toward the right, grinning, the fuse sparking. **DEATH:** sooty-faced and flat on its back with X eyes, its satchel empty, a fizzled bomb fuse smoking beside it."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "BILGE-BOMBER VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Gulch-Bomber** (Region 4 canyon road): dusty canyon clothes, a red bandana over its face and a sun-faded satchel."*

---

## 10. Fumefin

Save as `fumefin_charsheet.jpg` and `fumefin_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "FUMEFIN" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Keep it tiny and simple: a round, chunky silhouette with few details, because the final sprite is only 16×16 pixels. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A small round puffer fish that floats in shallow water: turquoise with yellow spots, tiny fins and a pouty mouth. Draw it floating with a thin waterline ripple around it. **ATTACK:** puffed into a spiky balloon with angry eyes, blasting a sickly green gas cloud out of its mouth. **DEATH:** deflated flat like a popped balloon and floating belly-up, with X eyes and a last wisp of green gas."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "FUMEFIN VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Bog Fumefin** (Region 1 bog, night): murky olive-brown with faintly glowing green spots."*

---

## 11. Ripplejaw

Save as `ripplejaw_charsheet.jpg` and `ripplejaw_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "RIPPLEJAW" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** An ambush water predator, part fish and part reptile: a long flat head with a huge underbite of needle teeth, sea-green scales, a frilled fin crest along its head and back, and yellow slit eyes. Draw it rising from the water up to its chest, with ripple rings around it. **ATTACK:** lunging out of the water to the right with its jaws wide open, a big splash behind it. **DEATH:** floating belly-up with X eyes, its fin crest limp, small ripples around it."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "RIPPLEJAW VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Moat Ripplejaw** (Castle moat): darker and mossier, with old scars and algae on its scales."*

---

## 12. Dustfang

Save as `dustfang_charsheet.jpg` and `dustfang_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "DUSTFANG" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A lean wild canyon wolf: sandy-red fur with darker stripes along its back, a wiry mane, one notched ear and glowing amber eyes. It must look like a wild animal, not a warrior or a member of a tribe. **ATTACK:** leaping forward to the right in a straight-line charge, claws out and jaws open, a dust trail behind it. **DEATH:** collapsed on its side with its tongue out and X eyes, a small cloud of dust settling."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "DUSTFANG VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Moonfang** (night): silver-blue fur with pale glowing markings, its head raised as if howling."*

---

## 13. Squallshrike

Save as `squallshrike_charsheet.jpg` and `squallshrike_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "SQUALLSHRIKE" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A wild storm raptor bird: slate-grey feathers, white wing tips streaked like lightning, a sharp hooked beak, a crest of three swept-back feathers, and crackles of static around its wings. It must be a wild bird, not a bird-person. Show it hovering with its wings spread in the FRONT, BACK and SIDE views. **ATTACK:** diving steeply to the right with its talons thrust forward and static sparks trailing. **DEATH:** crashed on the ground with its wings spread out at odd angles, X eyes, loose feathers drifting down."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "SQUALLSHRIKE VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Ashshrike** (Region 2 updrafts): soot-black feathers with ember-orange wing tips."*

---

## 14. Glare-Idol

Save as `glare_idol_charsheet.jpg` and `glare_idol_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "GLARE-IDOL" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A stationary carved stone totem, about the height of a child: one large crystal eye in its centre, a stern carved brow above it, stubby carved arms, moss and cracks in the stone. It has no legs and stands on a square stone base. The eye glows red when it spots someone. **ATTACK:** firing a glowing red bolt from its eye toward the right, the stone brow furrowed. **DEATH:** split down the middle with chunks of stone falling away, the crystal eye cracked and dark."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "GLARE-IDOL VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Brass Glare-Idol** (Region 5): a brass-and-blue-crystal mechanical version with gears and rivets."*

---

## 15. Umbraling

Save as `umbraling_charsheet.jpg` and `umbraling_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "UMBRALING" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A shadow creature made of living smoke: deep violet-black with a ragged, wispy outline, two glowing white crescent eyes, and long thin arms ending in claws. It floats just above the ground. It must not look like a glowing fairy or a ghost under a sheet. **ATTACK:** lunging forward to the right with a long claw swipe, eyes narrowed to slits. **DEATH:** caught in a beam of sunlight from above and dissolving upward into wisps of smoke, its crescent eyes fading."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "UMBRALING VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Eclipse Umbraling** (Castle): a thin golden-violet eclipse ring floats behind its head."*

---

## 16. Gearwarden

Save as `gearwarden_charsheet.jpg` and `gearwarden_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "GEARWARDEN" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** An ancient guardian construct of golden brass and starlight crystal that has gone rogue: a squat barrel body on two short legs, a dome head with a single glowing visor slit, a glowing blue crystal core in its chest, and vents on its back. Elegant temple craftsmanship, now cracked and corrupted. **ATTACK:** sweeping a bright blue beam from its visor to the right, legs braced. **DEATH:** slumped forward on its knees, the chest core cracked and dark, steam hissing from its vents, a few loose bolts on the ground."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "GEARWARDEN VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Gilded Gearwarden** (Castle elite): polished gold plating with violet eclipse cracks running through it."*

---

## 17. Oathguard

Save as `oathguard_charsheet.jpg` and `oathguard_variants.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "OATHGUARD" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A corrupted royal knight: an empty suit of armour moved by dark magic. Faded royal-blue and tarnished silver plate armour, a cracked helmet with violet light glowing inside the visor, a tattered tabard with a sunrise-prism crest scratched through, a large kite shield and a longsword. **ATTACK:** a big overhead sword swing, clearly wound up, shield held at its side. **DEATH:** the armour falling apart into a heap, the helmet rolling away, a wisp of violet light escaping upward."*

**Variants**

> *"Now make a variant sheet in exactly the same style as the sheet you just made: the same creature in FRONT view only, the base version first and then each variant, side by side at the same scale, each labelled below in bold black capitals, on a plain white background, with the title "OATHGUARD VARIANTS" at the top left in the same dark-green serif font. Keep the body shape identical; change only colours, materials and small details. Variants: **Oathguard Sergeant**: taller, darker armour and a ragged violet plume on the helmet."*

---

## 18. Aegis Glutton

Save as `aegis_glutton_charsheet.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "AEGIS GLUTTON" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A greedy Eclipse creature shaped like a bulging coin purse made of shadow-flesh: a hunched, sack-like dark-purple body, drawstring-like lips that open into a huge mouth, tiny gleaming eyes on top, and stubby feet. **ATTACK:** lunging forward to the right with its mouth gaping wide open, ready to swallow. **DEATH:** deflated like an empty sack with X eyes, coughing up a round shield, which clatters out of its mouth."*

**Variants:** none.

---

## 19. Gloamclutch

Save as `gloamclutch_charsheet.jpg`

**Sheet**

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the creature you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "GLOAMCLUTCH" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Creature:** A huge hand made of shadow: long bony fingers, violet-black skin with faintly glowing veins, a single eye in the centre of its palm, and a wrist that dissolves into ragged smoke. In the FRONT view the palm and eye face the viewer; in the BACK view show the back of the hand; in the SIDE view the fingers are curled forward. **ATTACK:** dropping down from above with its fingers spread wide, a dark shadow circle on the ground below it. **DEATH:** fingers curling up and dissolving into smoke, the palm eye squeezed shut."*

**Variants:** none.

---

## 20. Glintgrabber (the death thief, 4 regional looks)

Each regional thief is its own character, so each gets its own sheet. They all carry Neo's lost Sols: glowing crystal-gold coins.

### 20a. Goblin Cutpurse

Save as `glintgrabber_goblin_cutpurse_charsheet.jpg`

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the character you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "GOBLIN CUTPURSE" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Character:** A tiny, quick goblin pickpocket: olive-green skin, huge ears, a dark hooded cloak far too big for it and a cheeky grin. It hugs a bulging pouch of glowing crystal-gold coins. **ATTACK:** a quick stab with a small knife to the right, the coin pouch tucked under its other arm. **DEATH:** knocked out with X eyes and spinning stars, the pouch spilling glowing gold coins across the ground."*

### 20b. Forest Bandit

Save as `glintgrabber_forest_bandit_charsheet.jpg`

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the character you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "FOREST BANDIT" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Character:** A human outlaw of the roads: a green hood, a scarf mask over the lower face, a patched leather jerkin and boots, and a short curved knife. A bulging pouch of glowing crystal-gold coins hangs from the belt. **ATTACK:** a lunging knife slash to the right. **DEATH:** knocked flat with spinning stars, the hood fallen back, the pouch spilling glowing gold coins."*

### 20c. Hobgoblin Raider

Save as `glintgrabber_hobgoblin_raider_charsheet.jpg`

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the character you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "HOBGOBLIN RAIDER" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Character:** A sneaky hobgoblin dock-thief, also called a Shadow Thief: blue-grey skin, small tusks, a dark wrap over its head, soft-soled boots and a short hooked blade. It carries a bulging sack of glowing crystal-gold coins over its shoulder. **ATTACK:** a wide hooked-blade slash to the right, the coin sack swinging behind it. **DEATH:** sprawled face-down with X eyes, the sack burst open and gold coins scattered around it."*

### 20d. Dark Elf Rogue Ninja

Save as `glintgrabber_dark_elf_rogue_charsheet.jpg`

> *"Use the attached PEAPOD character sheet as the reference for drawing style and layout only; the character you draw is completely different. Make a character reference sheet for an original top-down action-adventure game, in exactly the same style: bright, polished cartoon game art, clean bold dark outlines, cel shading with 2–3 tones per colour, saturated colours, glossy soft highlights, lit from the top-left, on a plain white background. Title "DARK ELF ROGUE NINJA" at the top left in a bold dark-green serif font. Layout, all at the same scale and each labelled below in bold black capitals: top row FRONT (facing the viewer), BACK (facing away) and SIDE (facing right), standing idle on one shared ground line; bottom row, centred, ATTACK and DEATH. Keep its shapes and colours identical in all five drawings. Give it a simple, bold silhouette that still reads when shrunk to a 32×32 pixel sprite. No scenery, ground shadows or extra text. Original design: don't make it resemble any creature from an existing game. **Character:** A Dark Elf outlaw ninja: grey-violet skin, long pointed ears, white hair tied back, dark moon-silk wrappings, a mask over the lower face and twin short blades. A pouch of glowing crystal-gold coins hangs at the hip. **ATTACK:** a crossing twin-blade slash to the right in a low stance. **DEATH:** kneeling and fading into a puff of violet smoke, the coin pouch dropping to the ground."*
