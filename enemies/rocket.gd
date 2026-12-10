extends Enemy
## Falls from the sky onto a target.

@export var fall_from := 400.0
@export var fall_steps := 30

func start_position() -> Vector2:
	return Vector2(randf_range(-200, 200), randf_range(-120, 120))

func _ready() -> void:
	super()
	height = fall_from
	body.position.y = -height
	Fx.warning(position)

func _think() -> void:
	height -= fall_from / fall_steps
	if height < 1:
		explode()
