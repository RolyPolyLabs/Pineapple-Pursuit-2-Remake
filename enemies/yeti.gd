extends Enemy
## Slides around in bursts and bounces off the walls.

func _ready() -> void:
	super()
	heading = to_player().normalized()

func _think() -> void:
	if age % 90 >= 20:
		walk(heading)
	if age > 60 or is_inside():
		var next = position + velocity
		if absf(next.x) > 220 and signf(heading.x) == signf(next.x):
			heading.x *= -1
		if absf(next.y) > 120 and signf(heading.y) == signf(next.y):
			heading.y *= -1
	heading = heading.rotated(deg_to_rad(sin(age * 0.12) * 2.0))
