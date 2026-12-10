extends Enemy
## Wobbles towards the hero and teleports.

@export var teleport_wait := 60

func _think() -> void:
	heading = to_player().normalized()
	if age < 15:
		return
	walk(heading.rotated(deg_to_rad(sin(deg_to_rad(age * 3)) * 34)))
	var distance = to_player().length()
	if not is_inside() or distance < 55 or distance > 160 or randi_range(1, teleport_wait) != 1:
		return
	var dir = heading.rotated(deg_to_rad(randf_range(-90, 90)))
	var target = Game.arena.player.position + dir * (distance + 25.0)
	if absf(target.x) < 210 and absf(target.y) < 110:
		Fx.puff(position)
		position = target
		reset_physics_interpolation()
		age = 0
		Sfx.play("teleport")
		for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			Fx.puff(position + d * 16.0)
