extends Screen
## Opening comic. The pages are the children of Pages, in order.

var _page := 0
var _busy := false

func _on_open() -> void:
	_page = 0
	_busy = false
	_show_page()
	Sfx.play("page")
	Sfx.play("alert")

func _show_page() -> void:
	for i in $Pages.get_child_count():
		$Pages.get_child(i).visible = i == _page
	$Pages.modulate = Color.BLACK
	create_tween().tween_property($Pages, "modulate", Color.WHITE, 0.6)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_next()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_accept"):
		_next()

func _next() -> void:
	if _busy:
		return
	_busy = true
	var t = create_tween()
	t.tween_property($Pages, "modulate", Color.BLACK, 0.6)
	await t.finished
	_busy = false
	_page += 1
	if _page >= $Pages.get_child_count():
		main.go_to("Title")
		Sfx.play("intro")
	else:
		Sfx.play("page")
		Sfx.play("alert")
		_show_page()
