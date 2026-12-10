class_name Fx
## Shortcuts for making effects, for example Fx.puff(position).
## Each effect is its own scene in this folder.

const PUFF := preload("res://effects/puff.tscn")
const EXPLOSION := preload("res://effects/explosion.tscn")
const PLUS_ONE := preload("res://effects/plus_one.tscn")
const PLUS_HP := preload("res://effects/plus_hp.tscn")
const JUICE := preload("res://effects/juice.tscn")
const WARNING := preload("res://effects/warning.tscn")

static func puff(at: Vector2) -> void: _add(PUFF, at)
static func explosion(at: Vector2) -> void: _add(EXPLOSION, at)
static func plus_one(at: Vector2) -> void: _add(PLUS_ONE, at)
static func plus_hp(at: Vector2) -> void: _add(PLUS_HP, at)
static func juice(at: Vector2) -> void: _add(JUICE, at, randf_range(0.5, 1.5), -5)
static func warning(at: Vector2) -> void:
	Sfx.play("warn")
	_add(WARNING, at)

static func _add(scene: PackedScene, at: Vector2, size := 1.0, layer := 0) -> void:
	if not is_instance_valid(Game.arena):
		return
	var n: Node2D = scene.instantiate()
	n.position = at
	n.scale *= size
	if layer:
		n.z_index = layer
	Game.arena.effects.add_child.call_deferred(n)
