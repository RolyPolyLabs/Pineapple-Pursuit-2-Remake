class_name Bullet
extends Area2D
## A bullet. Speed and reach are in pixels.

@export var speed := 10.0
## Used by the hero's bullets with the "laser bullet" perk.
@export var fast_speed := 15.0
@export var reach := 120.0
@export var from_enemy := false
var direction := Vector2.RIGHT
var _travelled := 0.0

func _ready() -> void:
	Game.shake += 2.0
	Fx.puff(position)
	Sfx.play("shot")
	rotation = direction.angle()
	if not from_enemy and Game.has_perk(&"laser_bullet"):
		speed = fast_speed
	area_entered.connect(_on_area_entered)

func _physics_process(_delta: float) -> void:
	position += direction * speed
	_travelled += speed
	if from_enemy:
		for p in get_tree().get_nodes_in_group("guarded"):
			if position.distance_to(p.position) < 16:
				p.bite()
				Fx.puff(position)
				queue_free()
				return
	if _travelled > reach or absf(position.x) > 240 or absf(position.y) > 180:
		Fx.puff(position)
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if from_enemy:
		if area.owner is Player:
			area.owner.hurt(20)
	elif area is Enemy:
		area.die()
