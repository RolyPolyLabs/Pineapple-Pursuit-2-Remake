extends AnimatedSprite2D
## Plays its animation once, then disappears.

func _ready() -> void:
	rotation_degrees = 90 * randi_range(0, 3)
	animation_finished.connect(queue_free)
	play()
