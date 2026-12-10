extends Bullet
## Saw blade that circles the hero.

var _angle := randf() * TAU

func _ready() -> void:
	Sfx.play("saw")
	Fx.puff(position)
	area_entered.connect(_on_area_entered)

func _physics_process(_delta: float) -> void:
	_angle += deg_to_rad(5)
	rotation_degrees += 25.0
	var target = Game.arena.player.position + Vector2.from_angle(_angle) * 80.0
	var before = position
	position += (target - position) * 0.4
	_travelled += before.distance_to(position)
	if _travelled > reach:
		Fx.puff(position)
		queue_free()
