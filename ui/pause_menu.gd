extends CanvasLayer
## Press Esc while playing to pause.

@onready var main = get_parent()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if visible:
		resume()
	elif main.screen == "" and is_instance_valid(Game.arena) and Game.arena.is_playing():
		open()

func open() -> void:
	show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	main.get_node("Music").set_screen("Paused")

func resume() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	main.get_node("Music").set_screen("Playing")

func _on_resume_pressed() -> void:
	resume()

func _on_menu_pressed() -> void:
	resume()
	main.close_arena()
	main.go_to("Title")
