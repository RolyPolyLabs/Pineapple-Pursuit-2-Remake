extends Node2D
## A ball you can kick.

var speed := Vector2.ZERO
var height := 0.0
var lift := 0.0

func _physics_process(_delta: float) -> void:
	var player = Game.arena.player
	lift -= 1.0
	height += lift
	if height < 16 and position.distance_to(player.position) < 32:
		speed = player.run / 1.2
		Sfx.play("ball")
		height = 16.0
		lift = 12.0
	if height < 0:
		speed *= 0.6
		lift = -lift / 2.0
		if absf(lift) > 1:
			Sfx.play("ball")
		height = 0.0
	position += speed
	if absf(position.x) > 210:
		position.x = signf(position.x) * 210
		speed.x *= -1
	if absf(position.y) > 140:
		position.y = signf(position.y) * 140
		speed.y *= -1
	$Ball.position.y = -height
