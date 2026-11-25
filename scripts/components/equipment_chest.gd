class_name EquipmentChest
extends StaticBody2D
## Arthur's Dawn-Star chest. Press `interact` next to it: it opens once,
## grants the listed equipment and remembers that via a GameState flag.

signal opened

const PROPS: Texture2D = preload("res://assets/tilesets/arthurs_interior_props.png")
const PROMPTS: Texture2D = preload("res://assets/ui/hud_prompt_icons_16x16.png")
const CLOSED_RECT: Rect2 = Rect2(250, 40, 48, 56)
const OPEN_RECT: Rect2 = Rect2(302, 40, 48, 56)

@export var flag: StringName = &"arthurs_house_chest_opened"
@export var grants_sword: bool = true
@export var grants_shield: bool = true
## Icons that pop out of the chest when it opens.
@export var reward_icons: Array[Texture2D] = []

var is_open: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var prompt: Sprite2D = $Prompt
@onready var interact_area: Area2D = $InteractArea


func _ready() -> void:
	var prompt_tex := AtlasTexture.new()
	prompt_tex.atlas = PROMPTS
	prompt_tex.region = Rect2(0, 0, 16, 16)  # [E] key
	prompt.texture = prompt_tex
	prompt.visible = false
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)
	_set_open(GameState.has_flag(flag))
	HitSurface.make(self, Rect2(-20, -36, 40, 34), &"wood", sprite)


func interact(_player: Node) -> void:
	if is_open:
		return
	_set_open(true)
	prompt.visible = false
	GameState.set_flag(flag)
	if grants_sword:
		GameState.has_sword = true
	if grants_shield:
		GameState.has_shield = true
	_pop_rewards()
	opened.emit()


func _set_open(value: bool) -> void:
	is_open = value
	var tex := AtlasTexture.new()
	tex.atlas = PROPS
	tex.region = OPEN_RECT if value else CLOSED_RECT
	sprite.texture = tex


func _pop_rewards() -> void:
	var count: int = reward_icons.size()
	for i: int in count:
		var icon := Sprite2D.new()
		icon.texture = reward_icons[i]
		icon.z_index = 20
		icon.position = Vector2((i - (count - 1) / 2.0) * 22.0, -40.0)
		icon.modulate.a = 0.0
		add_child(icon)
		var tween: Tween = icon.create_tween()
		tween.tween_property(icon, "modulate:a", 1.0, 0.15)
		tween.parallel().tween_property(icon, "position:y", -64.0, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_interval(0.9)
		tween.tween_property(icon, "modulate:a", 0.0, 0.3)
		tween.tween_callback(icon.queue_free)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player") and not is_open:
		prompt.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		prompt.visible = false
