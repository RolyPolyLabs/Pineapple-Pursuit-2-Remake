extends Screen

var _shown := 0.0
var _last := 0

func _on_open() -> void:
	_shown = 0.0
	_last = 0
	$Best.text = "best:%d" % Game.best_score

func _physics_process(_delta: float) -> void:
	_shown += (1.0 - _shown) * 0.1
	var n = roundi(Game.run_score * _shown)
	if n != _last:
		_last = n
		Sfx.play("squish_1")
	$Score.text = "%d$" % n
	$Heading.rotation = sin(Time.get_ticks_msec() / 400.0) * 0.02

func _gui_input(event: InputEvent) -> void:
	# Let clicks through to the fallen hero.
	if event is InputEventMouseButton and event.pressed and is_instance_valid(Game.arena):
		var p = Game.arena.player
		if p.get_global_mouse_position().distance_to(p.global_position) < 32:
			p.kick_fallen()

func _on_replay_pressed() -> void:
	main.get_node("Screens/PerkSelect").back_to = "GameOver"
	main.go_to("PerkSelect")

func _on_menu_pressed() -> void:
	main.close_arena()
	main.go_to("Title")
