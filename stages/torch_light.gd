extends Sprite2D
## Darkness with a light around the hero.

func _physics_process(_delta: float) -> void:
	global_position = Game.arena.player.global_position
