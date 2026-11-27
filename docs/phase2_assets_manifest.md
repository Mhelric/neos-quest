# Phase 2 Assets Manifest

> [!NOTE]
> **Legacy 64 px demo.** These sheets (such as Ari's 48×48 Whisp pack) were made for the 64 px game and will be redrawn small in the 16 px reboot (`docs/reboot_plan.md`). Keep their designs, moods and names. Their sizes no longer apply.

Exact paths, grid layouts, frame counts, and recommended FPS for Phase 2 production assets currently in the repository.

> **Shared Directional Convention (All 3-Row Character, Companion & Enemy Sheets):**
> - **Row 0:** Facing **Down**
> - **Row 1:** Facing **Up**
> - **Row 2:** Facing **Right** *(mirror horizontally with `flip_h = true` for **Left**)*

---

## 1. Ari — Whisp Form (Companion & Whisp Puzzle Mode)

- **Animation Config JSON:** `data/ari_whisp_animations.json` (directly compatible with `SpriteSheetLoader.build_directional()`)
- **Cell Size:** `48 × 48` (Ari hovers centered around `(24, 24)` with `>= 3px` clear margins on all sides for wingbeats, comet trails, and lantern aura bursts; binary alpha, locked ~24-color pearlescent starlight-aqua & dawn-gold palette)
- **Visual Scale:** ~`28–32px` wingspan × `~33px` tall (head+torso `~20px` + curled golden wisp tail `~12px`), sized to hover cleanly over Neo's shoulder and squeeze through narrow dungeon grates.

| File | Sheet Size | Grid (`Cols × Rows`) | Cell Size | Recommended FPS | Loop | Notes |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| `assets/sprites/characters/ari_whisp_idle_48x48.png` | `288 × 144` | `6 × 3` | `48 × 48` | `8` | `true` | Gentle sine hover bob, 4-wing iridescent flutter, tail swish, cute eye blink on Col 4, drifting gold motes |
| `assets/sprites/characters/ari_whisp_fly_48x48.png` | `288 × 144` | `6 × 3` | `48 × 48` | `12` | `true` | Brisk companion-follow flight with fast wingbeat & trailing aqua/gold dust motes |
| `assets/sprites/characters/ari_whisp_dash_48x48.png` | `192 × 144` | `4 × 3` | `48 × 48` | `14` | `true` | Whisp Mode grate-squeeze comet zip: tucked wings, focused golden eyes, swirling aqua-gold comet ribbon |
| `assets/sprites/characters/ari_whisp_glow_48x48.png` | `288 × 144` | `6 × 3` | `48 × 48` | `10` | `false` | Lantern pulse / switch trigger: radiant eyes, gold-boosted wings, expanding dawn-gold aura ring & sparkles |
| `assets/sprites/characters/ari_whisp_scold_48x48.png` | `192 × 144` | `4 × 3` | `48 × 48` | `8` | `true` | Signature tsundere scolding glare, bright blush, ruffled jittering wings & anime anger-spark pop |
