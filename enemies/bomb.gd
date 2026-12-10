extends Enemy
## Runs at the hero, then blows up.

@export var trigger_distance := 80.0
@export var fuse_steps := 20
var _fuse := 0

func _think() -> void:
	if _fuse > 0:
		_fuse -= 1
		if _fuse % 6 == 0:
			Sfx.play("warn")
		body.material.set_shader_parameter("brightness", float((_fuse / 3) % 2))
		if _fuse == 0:
			explode()
		return
	super()
	if to_player().length() < trigger_distance:
		_fuse = fuse_steps
