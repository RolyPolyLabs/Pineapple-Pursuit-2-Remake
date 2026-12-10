class_name Screen
extends Control
## Base for every menu screen. Open the .tscn files to move things around.

var main: Node

func set_open(open: bool) -> void:
	visible = open
	process_mode = PROCESS_MODE_INHERIT if open else PROCESS_MODE_DISABLED
	if open:
		_on_open()

## Override: runs each time the screen appears.
func _on_open() -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	# First arrow key press picks a button, so menus work without a mouse.
	if not visible or get_viewport().gui_get_focus_owner():
		return
	if event.is_action_pressed("ui_down") or event.is_action_pressed("ui_up"):
		for b in find_children("*", "BaseButton", true, false):
			if b.is_visible_in_tree() and not b.disabled:
				b.grab_focus()
				return
