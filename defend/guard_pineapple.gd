extends Node2D
## A pineapple the hero has to protect.

@export var max_health := 10
var health := 0

func _ready() -> void:
	health = max_health
	add_to_group("guarded")

## Enemies call this when they bite.
func bite() -> void:
	health -= 1
	$Health.value = 100.0 * health / max_health
	Fx.puff(position)
	Sfx.play("squish_1")
	if health <= 0:
		for i in 3:
			Fx.juice(position + Vector2(randf_range(-16, 16), randf_range(-16, 16)))
			Sfx.play("squish_2")
			Game.shake += 8.0
		queue_free()
