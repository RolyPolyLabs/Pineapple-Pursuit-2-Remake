class_name MenuButtonFx
extends TextureButton
## A picture button that bounces and changes colour when you point at it.
## Change the picture with Textures > Normal in the Inspector.

@export var normal_size := 1.0
@export var hover_size := 1.1
## Off: grey until you point at it.
@export var rainbow := true
@export var click_sound := "click"
var _speed := 0.0
var _hue := 0.0
var _size := 1.0
var _time := randf() * 10.0

func _ready() -> void:
	pivot_offset = size / 2.0
	focus_mode = Control.FOCUS_ALL
	mouse_entered.connect(Sfx.play.bind("squish_1"))
	focus_entered.connect(Sfx.play.bind("squish_1"))
	pressed.connect(_on_pressed)

func _physics_process(delta: float) -> void:
	_time += delta
	pivot_offset = size / 2.0
	var hot = (is_hovered() or has_focus()) and not disabled
	var wobble = absf(sin(_time * 7.0)) * 0.02
	var target = (hover_size if hot else normal_size) + wobble
	_speed += (target - _size) * 0.2
	_size += _speed
	rotation = _speed * 2.0
	_speed *= 0.6
	scale = Vector2.ONE * _size
	_hue = fposmod(_hue + 0.05, 1.0) if hot and rainbow else 0.0
	if material:
		material.set_shader_parameter("hue", _hue)
		var plain = not rainbow and not hot
		material.set_shader_parameter("grey", 1.0 if plain else 0.0)
		material.set_shader_parameter("brightness", 0.5 if plain else (0.25 if hot else 0.0))

func _on_pressed() -> void:
	Sfx.play("chaotic")
	Sfx.play(click_sound)
	_size -= 0.15
	release_focus()
