extends Pickup
## Worth one point.

const COLOUR_SHADER = preload("res://shaders/colour.gdshader")

## How fast the rainbow cycles while the 2x power-up is on. 0 turns it off.
@export var rainbow_speed := 0.045
var _hue := 0.0

func _ready() -> void:
	add_to_group("pineapples")
	body.material = ShaderMaterial.new()
	body.material.shader = COLOUR_SHADER

func _physics_process(delta: float) -> void:
	if Game.arena.player.has_powerup(&"score_bonus"):
		_hue = fposmod(_hue + rainbow_speed, 1.0)
	else:
		_hue = 0.0
	body.material.set_shader_parameter("hue", _hue)
	super(delta)

func _collect(player: Player) -> void:
	var bonus = player.has_powerup(&"score_bonus")
	Sfx.play(["squish_1", "squish_2"].pick_random())
	Sfx.play("collect")
	Fx.puff(position)
	Fx.plus_one(position)
	if bonus:
		Sfx.play("collect_bonus")
		Fx.plus_one(position + Vector2(randf_range(-25, 25), 5))
	for i in 3:
		Fx.juice(position + Vector2(randf_range(-16, 16), randf_range(-16, 16)))
	Game.shake += 3.0
	player.pineapples_held += 1
	if Game.has_perk(&"lucky_heart") and player.pineapples_held % 12 == 0:
		player.heal()
	Game.add_score(2 if bonus else 1)
	Game.arena.check_goal()
