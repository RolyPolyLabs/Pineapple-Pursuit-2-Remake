extends Enemy
## Keeps its distance and spits bullets.

@export var keep_away := 120.0
@export var bullet: PackedScene
## Average steps between shots.
@export var shot_wait := 90
var _charge := 0

func _think() -> void:
	super()
	if to_player().length() < keep_away:
		walk(-heading, 1.05)
	if _charge == 0:
		if randi_range(1, shot_wait) == 1:
			Fx.warning(position)
			_charge = 1
		return
	_charge += 1
	if _charge > 19:
		_charge = 0
		var aim = (to_player() + Game.arena.player.run * Vector2(4, 1)).normalized()
		shoot(bullet, position, aim)
		velocity -= aim * 12.0
