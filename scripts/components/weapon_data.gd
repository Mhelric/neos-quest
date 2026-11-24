class_name WeaponData
extends Resource
## One weapon at one forge tier. Swapping a weapon or upgrading its tier only
## swaps this resource: the body sheets never change.

@export var id: StringName = &""
@export var display_name: String = ""
@export_range(1, 3) var tier: int = 1

@export_group("Art")
## Drawn in `HandSocket/WeaponSprite`, blade pointing up at rotation 0.
@export var hand_texture: Texture2D
## Drawn in `BackSocket/SheathedSprite` while the weapon is stowed.
@export var sheathed_texture: Texture2D
## Pixel inside `hand_texture` that sits in Neo's hand (rotation pivot).
@export var hilt_pivot: Vector2 = Vector2(16, 25)
## Tint applied to the slash-arc VFX (lets tiers glow differently).
@export var vfx_tint: Color = Color.WHITE

@export_group("Combat")
@export var damage: int = 1
## Extra damage on the last hit of the combo.
@export var final_combo_bonus: int = 1
@export var knockback: float = 160.0
