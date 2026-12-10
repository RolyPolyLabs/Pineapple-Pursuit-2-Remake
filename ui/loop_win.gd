extends Screen

func _on_open() -> void:
	$Score.text = "%d$" % Game.run_score
	Sfx.play("win")
	$Hero.sprite_frames = Game.hero.frames
	$Hero.play("idle")

func _process(delta: float) -> void:
	$Hero.rotation += delta * 3.5
	$Banner.rotation = sin(Time.get_ticks_msec() / 570.0) * 0.02

func _on_endless_pressed() -> void:
	main.go_to("StageMap")

func _on_menu_pressed() -> void:
	main.go_to("Title")
