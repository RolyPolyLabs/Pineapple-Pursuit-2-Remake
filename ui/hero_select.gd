extends Screen
## Hero carousel. The heroes come from the Heroes list in game/game.tscn.

@export var spacing := 80.0
@export var hold_seconds := 1.0
@onready var row: Node2D = $Heroes
@onready var name_label: Label = $NameLabel
@onready var hint_label: Label = $HintLabel
@onready var unlock_bar: ProgressBar = $UnlockBar
var _scroll := 0.0
var _index := 0
var _dragging := false
var _held := 0.0

func _ready() -> void:
	for h in Game.heroes:
		var s = AnimatedSprite2D.new()
		s.sprite_frames = h.frames
		s.frame_progress = randf()
		s.play("idle")
		row.add_child(s)

func _on_open() -> void:
	_index = Game.heroes.find(Game.hero)
	_scroll = _index
	_held = 0.0
	$Difficulty.close()

func _hero() -> HeroData:
	return Game.heroes[_index]

func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if not visible:
		return
	if event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		_choose(_index - 1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_choose(_index + 1)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		_scroll = clampf(_scroll - event.relative.x / spacing, 0, Game.heroes.size() - 1)
		_choose(roundi(_scroll))

func _choose(i: int) -> void:
	i = clampi(i, 0, Game.heroes.size() - 1)
	if i != _index:
		_index = i
		Sfx.play("tick")

func _physics_process(delta: float) -> void:
	if not _dragging:
		_scroll += (_index - _scroll) * 0.4
	var t = Time.get_ticks_msec() / 1000.0
	for i in row.get_child_count():
		var s: AnimatedSprite2D = row.get_child(i)
		s.position = Vector2((i - _scroll) * spacing, cos(t * 5.0 + i) * 1.5)
		s.rotation = sin(t * 5.0 + i) * 0.07
		s.scale = s.scale.lerp(Vector2.ONE * (2.0 if i == _index else 1.5), 0.5)
		var glow = 0.0 if Game.heroes[i] in Game.unlocked else 0.0 + (_held / hold_seconds if i == _index else 0.0)
		s.modulate = Color.WHITE if Game.heroes[i] in Game.unlocked else Color(glow, glow, glow)
	var h = _hero()
	var owned = h in Game.unlocked
	var can_unlock = h in Game.ready_to_unlock
	name_label.visible = owned
	name_label.text = h.display_name
	hint_label.visible = not owned
	hint_label.text = h.hint.replace("{n}", str(h.progress())) + (" &" if can_unlock else "")
	$Locked.visible = not owned and not can_unlock
	$Unlock.visible = can_unlock
	$Play.visible = owned and not $Difficulty.is_open()
	$Back.visible = not $Difficulty.is_open()
	$Difficulty.visible = owned
	_hold_to_unlock(delta, can_unlock, h)

func _hold_to_unlock(delta: float, can_unlock: bool, h: HeroData) -> void:
	if can_unlock and $Unlock.button_pressed:
		_held += delta
	else:
		_held = 0.0
	unlock_bar.visible = _held > 0
	unlock_bar.value = _held / hold_seconds
	if _held >= hold_seconds:
		_held = 0.0
		Game.unlock_hero(h)
		for s: String in ["unlock_1", "unlock_2", "unlock_3", "ka_ching"]:
			Sfx.play(s)
		$Flash.modulate.a = 1.0
		create_tween().tween_property($Flash, "modulate:a", 0.0, 0.4)

func _on_play_pressed() -> void:
	Game.hero = _hero()
	main.get_node("Screens/PerkSelect").back_to = "HeroSelect"
	main.go_to("PerkSelect")

func _on_back_pressed() -> void:
	main.go_to("Title")
