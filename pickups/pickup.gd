class_name Pickup
extends Node2D
## Falls in, bobs up and down, and is picked up by touch.

@export var touch_distance := 26.0
@onready var body: Node2D = $Body
var height := 400.0
var _age := 0
var _offset := randf() * 10.0

func _physics_process(_delta: float) -> void:
	_age += 1
	var bob = absf(sin(Time.get_ticks_msec() / 225.0 + _offset)) * 8.0
	height += (bob - height) * 0.3
	body.position.y = -height
	$Shadow.modulate.a = clampf(0.4 - height / 100.0, 0.0, 0.4)
	if _age < 15 or not Game.arena.is_playing():
		return
	var player = Game.arena.player
	if player.has_powerup(&"magnet"):
		position = position.move_toward(player.position, 4.0)
	if player.height < 5 and position.distance_to(player.position) < touch_distance:
		set_physics_process(false)
		_collect(player)
		queue_free()

func _collect(_player: Player) -> void:
	pass
