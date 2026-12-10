extends Node2D
## Pop-up text that rises, blinks and disappears.

@export var steps := 54
var _age := 0

func _physics_process(_delta: float) -> void:
	_age += 1
	position.y = maxf(position.y - 1.0, 12.0)
	if _age > steps - 15:
		modulate.a = float((_age / 3) % 2)
	if _age > steps:
		queue_free()
