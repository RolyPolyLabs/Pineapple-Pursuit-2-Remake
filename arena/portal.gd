extends Node2D
## The exit. Stand in it until the countdown ends.

signal entered

## In steps (30 = 1 second).
@export var hold_steps := 120
@export var pull_distance := 60.0
var _left := 0
var _inside := false
var _speed := 0.0
var _size := 0.1

func _ready() -> void:
	_left = hold_steps
	Sfx.play("portal_open")
	var player = Game.arena.player
	if player.position.length() < 40:
		player.knock = player.position

func _physics_process(_delta: float) -> void:
	var player = Game.arena.player
	_speed += (1.0 + absf(cos(Time.get_ticks_msec() / 570.0)) * 0.04 - _size) * 0.3
	_size += _speed
	_speed *= 0.9
	scale = Vector2.ONE * _size
	$Hole.rotation_degrees += 3.0
	$Swirl.rotation_degrees += 15.0
	var inside = position.distance_to(player.position) < pull_distance
	if inside != _inside:
		_inside = inside
		_size += 0.15
		if inside:
			$Wind.play()
		else:
			$Wind.stop()
	if not inside:
		_left = hold_steps
		player.portal_spin = 0.0
		return
	_left -= 1
	var progress = 1.0 - float(_left) / hold_steps
	$Wind.pitch_scale = 0.6 + progress * 1.2
	player.knock += (position - player.position) * 0.02
	player.portal_spin = progress
	Game.shake += progress * 0.6
	if _left <= 0:
		set_physics_process(false)
		entered.emit()
