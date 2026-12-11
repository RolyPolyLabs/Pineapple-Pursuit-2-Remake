extends CanvasLayer
## Everything drawn over the game: hearts, score, power-ups.

@export var heart_full: Texture2D
@export var heart_empty: Texture2D
@export var banner_scene: PackedScene
@export var difficulty_pictures: Array[Texture2D] = []
@onready var hearts: HBoxContainer = $Hearts
@onready var powerups: HBoxContainer = $Powerups
@onready var score: Label = $Score
@onready var stage_title: TextureRect = $StageTitle
@onready var hurt: TextureRect = $Hurt
var _pulse := 0.0
var _last_hp := 0
var _steps := 0

func _ready() -> void:
	Game.banner_requested.connect(_on_banner)
	Game.score_changed.connect(func() -> void: _pulse = 0.3)

## Called when a stage begins.
func start() -> void:
	_steps = 0
	_last_hp = Game.hp
	hurt.modulate.a = 0.0
	stage_title.texture = Game.arena.stage.title
	stage_title.modulate.a = 1.0
	stage_title.position.y = -30.0
	$Difficulty.texture = difficulty_pictures[Game.difficulty]

func _physics_process(_delta: float) -> void:
	if not visible or not is_instance_valid(Game.arena):
		return
	_steps += 1
	var player = Game.arena.player
	_draw_hearts()
	score.visible = _steps > 60 and Game.arena.show_score
	score.text = "%d/%d$" % [Game.score, Game.goal]
	_pulse *= 0.7
	score.scale = Vector2.ONE * (1.0 + _pulse)
	if _steps < 90:
		stage_title.position.y += (30.0 - stage_title.position.y) * 0.4
	else:
		stage_title.modulate.a = maxf(0.0, stage_title.modulate.a - 0.03)
	_draw_powerups(player)
	hurt.modulate.a = maxf(0.0, hurt.modulate.a - 0.027)
	if Game.hp < _last_hp:
		hurt.modulate.a = 1.0
	elif Game.hp < 2:
		hurt.modulate.a = maxf(hurt.modulate.a, 0.8 + fmod(_steps * 0.027, 0.2))
	_last_hp = Game.hp
	_draw_aim(player)

func _draw_hearts() -> void:
	hearts.visible = _steps > 60
	while hearts.get_child_count() < Game.max_hp:
		hearts.add_child(hearts.get_child(0).duplicate())
	for i in hearts.get_child_count():
		hearts.get_child(i).visible = i < Game.max_hp
		hearts.get_child(i).texture = heart_full if i < Game.hp else heart_empty
	hearts.position = Vector2(16, 12)
	if Game.hp < 2:
		hearts.position += Vector2(randf_range(-1, 1), randf_range(-1, 1))

func _draw_powerups(player: Player) -> void:
	var list: Array = player.powerups.keys()
	while powerups.get_child_count() < list.size():
		powerups.add_child(powerups.get_child(0).duplicate())
	for i in powerups.get_child_count():
		var icon: TextureRect = powerups.get_child(i)
		icon.visible = i < list.size()
		if icon.visible:
			icon.texture = list[i].icon
			var left: int = player.powerups[list[i]]
			icon.modulate.a = 1.0 if left > 60 or left % 12 < 6 else 0.0
			if left < 60 and left % 12 == 1:
				Sfx.play("ticking")

func _draw_aim(player: Player) -> void:
	var cleared = Game.arena.state == Arena.State.CLEARED
	$Arrow.visible = cleared and player.portal_spin == 0
	$Arrow.position = Vector2(240, 148 - absf(sin(_steps * 0.12)) * 6.0) - Game.arena.camera.position
	var cross: Sprite2D = $Crosshair
	cross.visible = Game.arena.is_playing() and _steps > 60 and not Game.keyboard_aim
	if player.full_mouse_aim:
		cross.position = get_viewport().get_mouse_position()
	else:
		cross.position = Vector2(get_viewport().get_mouse_position().x, 180 + player.position.y - Game.arena.camera.position.y)
	cross.modulate.a = 0.45 if player.is_reloading() else 1.0
	cross.rotation_degrees = cross.rotation_degrees + 32.0 if player.is_reloading() else 0.0

func _on_banner(texture: Texture2D, at: Vector2) -> void:
	var b: Node2D = banner_scene.instantiate()
	b.get_node("Picture").texture = texture
	var half = texture.get_size() / 2.0
	b.position = (Vector2(240, 180) + at).clamp(half, Vector2(480, 360) - half)
	get_parent().get_node("Banners").add_child(b)
