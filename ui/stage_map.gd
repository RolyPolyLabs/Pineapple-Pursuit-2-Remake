extends Screen
## Shown between stages.

@export var dot_done: Texture2D
@export var dot_next: Texture2D
@export var dot_final: Texture2D
@export var dot_spacing := 38.0
@onready var dots: Node2D = $Dots
@onready var hero: AnimatedSprite2D = $Hero
var _at := 0.0
var _steps := 0
var _leaving := 0

func _ready() -> void:
	for i in Game.stages.size():
		dots.add_child(Sprite2D.new())

func _on_open() -> void:
	_steps = 0
	_leaving = 0
	if Game.stage_index() == 0:
		_at = 0.0
	hero.sprite_frames = Game.hero.frames
	hero.play("idle")
	$Continue.hide()

func _physics_process(_delta: float) -> void:
	_steps += 1
	var t = Time.get_ticks_msec() / 1000.0
	var target = float(Game.stage_index())
	if _steps == 30:
		Sfx.play("lock_in")
	if _steps > 30 and not $Continue.visible and _leaving == 0:
		_at = lerpf(_at, target, 0.1)
		if absf(_at - target) < 0.02:
			_at = target
			Sfx.play("lock_in")
			$Continue.show()
	if _leaving > 0:
		_leaving += 1
		if _leaving > 70:
			main.start_stage()
			return
	for i in dots.get_child_count():
		var d: Sprite2D = dots.get_child(i)
		d.texture = dot_final if i == dots.get_child_count() - 1 else (dot_done if i < Game.stage_index() else dot_next)
		d.position = Vector2((i - _at) * dot_spacing, _leaving * 2.0)
		if i == Game.stage_index():
			d.position.y -= absf(sin(t * 7.0)) * 3.0
			d.scale = d.scale.lerp(Vector2.ONE * (1.6 if $Continue.visible else 1.0), 0.2)
		else:
			d.scale = Vector2.ONE
	dots.modulate.a = clampf(1.0 - _leaving / 50.0, 0.0, 1.0)
	hero.rotation = t * 3.5
	hero.position = Vector2(240 + cos(t * 1.75) * 30.0, 116 + sin(t * 3.5) * 5.0)
	hero.scale = Vector2.ONE * maxf(0.1, 1.5 + sin(t * 8.7) * 0.12 - _leaving * 0.02)

func _on_continue_pressed() -> void:
	_leaving = 1
	$Continue.hide()
	Sfx.stop_all()
	Sfx.play("portal_travel")
