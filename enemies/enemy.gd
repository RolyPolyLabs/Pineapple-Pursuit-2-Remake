class_name Enemy
extends Area2D
## Base for every enemy: walks at the hero and bites. Other enemies extend this
## script and replace _think().

## Pixels per step (30 steps a second).
@export var speed := 1.3
@export var touch_hurts := true
## Stops walking when this close to its target.
@export var stop_distance := 20.0
@export var blast_radius := 60.0
@export var blast_damage := 3
@onready var body: AnimatedSprite2D = $Body
var velocity := Vector2.ZERO
var heading := Vector2.ZERO
var height := 0.0
var age := 0
var health := 1

## Where a new one appears.
func start_position() -> Vector2:
	var side = 1.0 if Game.arena.stage.enemies_only_from_right else [-1.0, 1.0].pick_random() as float
	return Vector2(240.0 * side, randf_range(-160, 160))

func _ready() -> void:
	add_to_group("enemies")
	body.play()

func _physics_process(_delta: float) -> void:
	if Game.arena.state != Arena.State.PLAYING:
		body.pause()
		return
	age += 1
	_think()
	_bite_pineapples()
	position += velocity
	velocity *= 0.4
	for other: Enemy in get_tree().get_nodes_in_group("enemies"):
		var gap = position.distance_to(other.position)
		if other != self and gap > 1 and gap < 32:
			velocity += (position - other.position) * 0.1
	if absf(heading.x) > 0.05:
		body.flip_h = heading.x < 0
	body.position.y = -height

## Decide what to do this step.
func _think() -> void:
	var gap = to_target()
	heading = gap.normalized()
	if gap.length() > stop_distance:
		walk(heading)

func walk(direction: Vector2, power := 1.0) -> void:
	velocity += direction * my_speed() * power

func my_speed() -> float:
	var s = speed * Game.arena.stage.enemy_speed
	return s / 1.7 if Game.difficulty == Game.Difficulty.CHILL else s

func to_player() -> Vector2:
	return Game.arena.player.position - position
## The way to the nearest target: the hero or a guarded pineapple.
func to_target() -> Vector2:
	var best = Vector2.INF
	if not Game.arena.enemies_ignore_hero:
		best = to_player()
	for p in get_tree().get_nodes_in_group("guarded"):
		var gap = p.position - position
		if gap.length() < best.length():
			best = gap
	if best == Vector2.INF:
		return Vector2.ZERO
	return best
func is_inside() -> bool:
	return absf(position.x) < 220 and absf(position.y) < 120

## Called when a bullet hits.
func die() -> void:
	if is_queued_for_deletion() or height >= 4 or not Game.arena.is_playing():
		return
	health -= 1
	if health > 0:
		modulate = Color(3, 3, 3)
		create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)
		return
	Game.arena.player.count_kill()
	Sfx.play("enemy_die")
	Game.shake += 2.0
	Fx.puff(position)
	queue_free()

func shoot(scene: PackedScene, at: Vector2, direction: Vector2) -> void:
	_shoot.call_deferred(scene, at, direction)


func _shoot(scene: PackedScene, at: Vector2, direction: Vector2) -> void:
	var b = Game.arena.player.add_bullet(scene, at, direction)
	if b:
		b.scale = scale

## Boom: pushes the hero away and throws out four bullets.
func explode() -> void:
	Sfx.play("explode")
	Fx.explosion(position)
	var away = to_player()
	if away.length() < 80 and away.length() > 0.1:
		Game.arena.player.knock += away.normalized() * minf(25.0, 20.0 * (80.0 / away.length() - 1.0))
	for i in 4:
		var dir = Vector2.UP.rotated(deg_to_rad(45 + i * 90))
		shoot(Game.arena.player.enemy_bullet_scene, position + dir * 24.0, dir)
	for p in get_tree().get_nodes_in_group("guarded"):
		if position.distance_to(p.position) < blast_radius:
			p.bite(blast_damage)
	queue_free()
var _bite_wait := 0

func _bite_pineapples() -> void:
	_bite_wait -= 1
	if _bite_wait > 0 or not touch_hurts:
		return
	for p in get_tree().get_nodes_in_group("guarded"):
		if position.distance_to(p.position) < 24:
			p.bite()
			_bite_wait = 30
			return
