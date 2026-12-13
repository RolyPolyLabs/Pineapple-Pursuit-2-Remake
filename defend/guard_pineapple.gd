
extends Node2D
## A pineapple the hero has to protect.

@export var max_health := 10
var health := 0
var dead := false

func _ready() -> void:
	health = max_health
	add_to_group("guarded")
	add_to_group("pineapple_spots")

## Enemies call this when they bite.
func bite(amount := 1) -> void:  # CHANGED
	if dead:
		return
	health -= amount  # CHANGED
	$Health.value = 100.0 * health / max_health
	Fx.puff(position)
	Sfx.play("squish_1")
	if health <= 0:
		for i in 3:
			Fx.juice(position + Vector2(randf_range(-16, 16), randf_range(-16, 16)))
		Sfx.play("squish_2")
		Game.shake += 8.0
		dead = true
		remove_from_group("guarded")
		modulate.a = 0.3
		$Health.hide()
## Stars call this to restore health.
func heal(amount: int) -> void:
	if dead:
		dead = false
		health = 0
		add_to_group("guarded")
		modulate.a = 1.0
		$Health.show()
	health = mini(health + amount, max_health)
	$Health.value = 100.0 * health / max_health
	Fx.plus_hp(position)
	Sfx.play("heal")
