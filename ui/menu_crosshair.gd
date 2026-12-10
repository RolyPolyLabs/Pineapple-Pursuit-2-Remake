extends CanvasLayer

func _process(_delta: float) -> void:
	$Crosshair.position = get_viewport().get_mouse_position()
