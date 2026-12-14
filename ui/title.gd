extends Screen

func _process(_delta: float) -> void:
	var t = Time.get_ticks_msec() / 1000.0
	$Logo.position.y = 75.0 + sin(t * 3.0) * 4.0
	$Logo.rotation = sin(t * 2.0) * 0.01

func _on_play_pressed() -> void:
	main.go_to("ModeSelect")

func _on_unlocks_pressed() -> void:
	main.go_to("Unlocks")


func _on_scores_pressed() -> void:
	main.go_to("Leaderboard")
