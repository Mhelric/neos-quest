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

@export_group("Art")
## Optional opening strip (frame 0 closed ... last frame open), e.g. the 16 px
## assets/tilesets/overworld_16px/anim_chest_open_4f.png. Empty = the 64 px
## closed/open rects in arthurs_interior_props.png.
@export var open_sheet: Texture2D
@export var open_frames: int = 4
@export var open_fps: float = 8.0
## Sword hit box (local, foot at the origin).
@export var hit_rect: Rect2 = Rect2(-20, -36, 40, 34)
## How high the reward icons rise and how far apart they sit.
@export var reward_rise: float = 64.0
@export var reward_spacing: float = 22.0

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
	HitSurface.make(self, hit_rect, &"wood", sprite)


func interact(_player: Node) -> void:
	if is_open:
		return
	_set_open(true, true)
	prompt.visible = false
	GameState.set_flag(flag)
	if grants_sword:
		GameState.has_sword = true
	if grants_shield:
		GameState.has_shield = true
	_pop_rewards()
	opened.emit()


func _set_open(value: bool, animate: bool = false) -> void:
	is_open = value
	if open_sheet == null:
		var tex := AtlasTexture.new()
		tex.atlas = PROPS
		tex.region = OPEN_RECT if value else CLOSED_RECT
		sprite.texture = tex
		return
	var last: int = maxi(open_frames - 1, 0)
	if not value or not animate:
		_show_sheet_frame(last if value else 0)
		return
	var tween: Tween = create_tween()
	for f: int in range(1, open_frames):
		tween.tween_callback(_show_sheet_frame.bind(f)).set_delay(1.0 / open_fps)


func _show_sheet_frame(index: int) -> void:
	var w: float = open_sheet.get_width() / float(maxi(open_frames, 1))
	var tex := AtlasTexture.new()
	tex.atlas = open_sheet
	tex.region = Rect2(w * index, 0, w, open_sheet.get_height())
	sprite.texture = tex


func _pop_rewards() -> void:
	var count: int = reward_icons.size()
	for i: int in count:
		var icon := Sprite2D.new()
		icon.texture = reward_icons[i]
		icon.z_index = 20
		icon.position = Vector2((i - (count - 1) / 2.0) * reward_spacing, -reward_rise * 0.625)
		icon.modulate.a = 0.0
		add_child(icon)
		var tween: Tween = icon.create_tween()
		tween.tween_property(icon, "modulate:a", 1.0, 0.15)
		tween.parallel().tween_property(icon, "position:y", -reward_rise, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_interval(0.9)
		tween.tween_property(icon, "modulate:a", 0.0, 0.3)
		tween.tween_callback(icon.queue_free)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(&"player") and not is_open:
		prompt.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		prompt.visible = false
