extends Screen
## Splash screens before the story: Chaotic logo, then Fatismo, then "Presents:".

## Where the logo stops, how big it is there, and how tilted.
@export var logo_end_position := Vector2(240, 150)
@export var logo_end_scale := 0.6
@export var logo_tilt := -10.0
## How blocky the transition gets, and how long each half takes.
@export var max_pixel_size := 48.0
@export var pixel_time := 0.4

var _step := 0
var _busy := false

@onready var logo: Sprite2D = $Logo
@onready var fatismo: TextureRect = $Fatismo
@onready var presents: TextureRect = $Presents
@onready var pixel_material: ShaderMaterial = $Pixelate.material


func _on_open() -> void:
	_step = 0
	fatismo.modulate.a = 0
	presents.modulate.a = 0
	logo.modulate.a = 0
	_play_logo()


func _play_logo() -> void:
	_busy = true
	var end_scale = Vector2.ONE * logo_end_scale

	# 1. The Chaotic screen unpixelates in.
	await _pixelate(max_pixel_size, 1.0)
	await get_tree().create_timer(0.6).timeout

	# 2. Slam in: huge and see-through to normal, super fast.
	logo.position = logo_end_position
	logo.rotation_degrees = logo_tilt
	logo.scale = end_scale * 3.0
	logo.modulate.a = 0.4
	Sfx.play("chaotic")
	var t = create_tween().set_parallel()
	t.tween_property(logo, "scale", end_scale, 0.12)
	t.tween_property(logo, "modulate:a", 1.0, 0.12)
	await t.finished

	# 3. Hold, very slowly drifting closer.
	t = create_tween()
	t.tween_property(logo, "scale", end_scale * 1.04, 2.0)
	await t.finished

	# 4. Glitch: jerk sideways a few times, then settle.
	for i in 5:
		logo.position = logo_end_position + Vector2(randf_range(-14, 14), randf_range(-2, 2))
		await get_tree().create_timer(0.04).timeout
	logo.position = logo_end_position

	# 5. Stop here and wait for a click.
	_busy = false


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		_next()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_next()


func _next() -> void:
	if _busy:
		return
	_step += 1
	match _step:
		1:
			Sfx.play("fatismo")
			_transition_to(fatismo)
		2:
			_transition_to(presents)
		3:
			_busy = true
			await _pixelate(1.0, max_pixel_size)
			main.go_to("Story")


## Pixelate out, swap the picture, unpixelate back in.
func _transition_to(thing: CanvasItem) -> void:
	_busy = true
	await _pixelate(1.0, max_pixel_size)
	thing.modulate.a = 1.0
	await _pixelate(max_pixel_size, 1.0)
	_busy = false


## Smoothly changes the block size from one value to another.
func _pixelate(from: float, to: float) -> void:
	var t = create_tween()
	t.tween_method(_set_pixel_size, from, to, pixel_time)
	await t.finished


func _set_pixel_size(size: float) -> void:
	pixel_material.set_shader_parameter("pixel_size", floorf(size))
