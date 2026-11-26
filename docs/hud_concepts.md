# HUD concepts

> [!NOTE]
> **Legacy 64 px demo (1920×1080 HUD).** In the 16 px reboot, the HUD is redrawn as pixel UI inside the 320×180 view with a pixel font, in the quiet Moonshire style (small badges at the screen edge). See reboot step R2 in `docs/reboot_plan.md`. The behaviour below (hearts, energy, Sols, item charms, the two HUD styles) carries over; the layout and art sizes don't.

Neo's Quest has two HUD styles. The player switches between them in the pause menu (Esc / Start → *HUD style*). The choice is saved in `user://settings.cfg` (`Settings.hud_style`). Both are drawn by `scripts/ui/hud.gd` from the same pieces:

- Hearts (`hud_hearts_16x16.png`).
- The energy bar (`hud_energy_bar.png`). It shows `GameState.energy`; the Low-Energy row is used when it drops below 25 %.
- The Sol counter (the spinning `hud_sol_coin_16x16.png` coin, which counts up and down smoothly).
- Two item charms: the sword on J / X and the shield on K / RB (`hud_item_slot_32x32.png`).

Each style only changes the layout and the decoration drawn around these pieces (`HudDecor._draw`).

The goal was a HUD with its own personality, not a copy of Zelda's hearts row or Hollow Knight's mask cluster.

## 1. Dawn Horizon (default)

The game is about a dawn coming back to a sleeping world, so Neo's life is a sunrise.

- **Bottom-left:** the hearts rise in an arc over a dusky half-disc (the sun coming up), with thin gold rays from the sun's centre to each heart.
- **Arc size:** up to 6 hearts sit on the inner arc. Extra heart containers go on an outer ring, so a full-health late game looks like a bigger sunrise.
- **Horizon line:** the energy bar sits on it, with the Sol counter at its end.
- **Bottom-right:** the item charms hang from a gold ribbon pegged at both ends, like charms on a necklace. They sway a little when Neo moves.
- **Why it works:** the bottom of the screen stays clear above the horizon line. The corners frame the play area without boxing it in.

## 2. Ari's Lantern

Ari is the light Neo follows, so the HUD is a lantern she keeps lit for him.

- **Top-right:** an iron lantern frame hangs from a hook. Inside it are the hearts, the energy bar and the Sols.
- **Item charms:** they hang below the lantern.
- **Mini Ari:** a small Ari perches next to the lantern and plays her `glow` animation whenever a value changes (taking damage, gaining Sols, getting a new item).
- **Why it works:** the bottom of the screen is left completely clear for the world. It also ties the HUD to the story's companion.

## Shared behaviour (both styles)

- **Calm fade:** after 4 s of calm, the HUD fades to 40 % (*HUD fades when calm*, on by default).
  - It wakes right away when a value changes, when an enemy is within 240 px, when Neo is at 1 heart or less, or while Neo is invulnerable.
- **Low health:** the last filled heart beats like a heart.
- **Damage:** hearts flash and the HUD shakes slightly.
- **Visibility:** the HUD only shows while a level has a player in it.

## Ideas parked for later

- A day/night tint on Dawn Horizon's sun that matches the area's time of day.
- Ari's Lantern dimming when Ari is away (story beats where she leaves Neo).

## Removed: Forge Anvil

The user tried it and didn't like it, so it was cut. The idea is kept here only for reference:

Neo is a blacksmith's son, so the HUD is the anvil he grew up next to.

- **Bottom-centre:** an iron anvil silhouette. The hearts sit on the face on the left, and the energy bar on the right like a cooling blade.
- **Item charms:** they rest on the horn of the anvil, with their key hints stamped into the iron.
- **Sol counter:** it sits in the anvil's waist.
- **Sparks:** when the HUD wakes up from its faded state, a burst of forge sparks flies off the anvil.
- **Why it works:** it's heavy, warm and grounded, and fits fights in tight rooms.
