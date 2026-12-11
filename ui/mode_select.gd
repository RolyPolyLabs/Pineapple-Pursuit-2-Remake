extends Screen
## Pick a game mode. Each child of Modes is one card.

@export var spacing := 160.0
@onready var modes: Node2D = $Modes
var _index := 0
var _scroll := 0.0

func _unhandled_input(event: InputEvent) -> void:
	super(event)
	if not visible:
		return
	if event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		_choose(_index - 1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		_choose(_index + 1)

func _choose(i: int) -> void:
	i = clampi(i, 0, modes.get_child_count() - 1)
	if i != _index:
		_index = i
		Sfx.play("tick")

func _physics_process(_delta: float) -> void:
	_scroll += (_index - _scroll) * 0.4
	for i in modes.get_child_count():
		
		var card: Node2D = modes.get_child(i)
		card.position.x = (i - _scroll) * spacing
		var chosen = i == _index
		var size = 1.0 if chosen else 0.7
		card.scale = card.scale.lerp(Vector2.ONE * size, 0.3)
		card.modulate = Color.WHITE if chosen else Color(0.45, 0.45, 0.45)
		card.z_index = 1 if chosen else 0
func _on_play_pressed() -> void:
	Game.defend_mode = modes.get_child(_index).name == "Defend"
	main.go_to("HeroSelect")


func _on_back_pressed() -> void:
	main.go_to("Title")
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for i in modes.get_child_count():
			var picture: Sprite2D = modes.get_child(i).get_node("Sprite2D")
			if picture.get_rect().has_point(picture.to_local(get_global_mouse_position())):
				_choose(i)
				return
