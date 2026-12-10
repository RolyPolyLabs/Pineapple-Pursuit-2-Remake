extends TextureButton

@export var locked: Texture2D
var perk: PerkData
var _offset := randf() * 10.0

func _ready() -> void:
	mouse_entered.connect(Sfx.play.bind("squish_1"))

func _process(_delta: float) -> void:
	var known = Game.is_perk_unlocked(perk)
	var chosen = perk in Game.active_perks
	texture_normal = perk.icon if known else locked
	pivot_offset = size / 2.0
	var target = 1.3 if chosen else (1.1 if is_hovered() else 1.0)
	scale = scale.lerp(Vector2.ONE * target, 0.2)
	var t = Time.get_ticks_msec() / 200.0 + _offset
	rotation = cos(t) * 0.05
	modulate.a = 1.0 if chosen else 0.6
	material.set_shader_parameter("grey", 0.0 if chosen else 1.0)
	material.set_shader_parameter("brightness", absf(sin(t * 0.7)) * 0.35 if chosen else 0.3)

func _pressed() -> void:
	release_focus()
	if not Game.is_perk_unlocked(perk):
		return
	if perk in Game.active_perks:
		Game.active_perks.erase(perk)
		Sfx.play("perk_off")
	elif Game.active_perks.size() < Game.max_perks:
		Game.active_perks.append(perk)
		Sfx.play("perk_on")
	else:
		Sfx.play("perk_off")
