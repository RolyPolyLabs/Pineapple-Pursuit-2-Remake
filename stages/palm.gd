extends Sprite2D
## Gentle sway.
@export var degrees := 1.0
var _start := randf() * 10.0

func _physics_process(_delta: float) -> void:
	rotation_degrees = sin(Time.get_ticks_msec() / 400.0 + _start) * degrees
