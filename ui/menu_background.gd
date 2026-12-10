extends CanvasLayer

func _process(delta: float) -> void:
	$Spiral.rotation += delta * 0.52
