extends TextureButton
## Small stars that open up when you point at them. Click to change.

@export var small: Array[Texture2D] = []
@export var big: Array[Texture2D] = []
var _open := false

func is_open() -> bool:
	return _open and visible

func close() -> void:
	_open = false

func _process(_delta: float) -> void:
	var was = _open
	# The open picture is bigger than the area that keeps it open, so the mouse can reach Play.
	var zone = Rect2(189, 221, 102, 62) if _open else get_global_rect()
	_open = visible and zone.has_point(get_global_mouse_position())
	if _open and not was:
		Sfx.play("squish_1")
	texture_normal = (big if _open else small)[Game.difficulty]
	var room = Vector2(124, 104) if _open else Vector2(48, 14)
	stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	var middle = Vector2(240, 260)
	size = room
	position = middle - room / 2.0

func _pressed() -> void:
	Game.difficulty = (Game.difficulty + 1) % 3 as Game.Difficulty
	Sfx.play("difficulty")
	release_focus()
