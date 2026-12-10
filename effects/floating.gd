extends Node2D
## Drifts and fades away, then disappears.

@export var steps := 21
@export var drift := Vector2(0, -1)
@export var fade := true
var _left := 0

func _ready() -> void:
	_left = steps

func _physics_process(_delta: float) -> void:
	_left -= 1
	position += drift
	if fade:
		modulate.a = float(_left) / steps
	if _left <= 0:
		queue_free()
