extends Screen
## The perks come from the Perks list in game/game.tscn.

@export var perk_button: PackedScene
var back_to := "HeroSelect"
var _hint := ""

func _ready() -> void:
	for p in Game.perks:
		var b: TextureButton = perk_button.instantiate()
		b.perk = p
		$Grid.add_child(b)

func _process(_delta: float) -> void:
	_hint = ""
	for b in $Grid.get_children():
		if b.is_hovered() or b.has_focus():
			_hint = b.perk.description if Game.is_perk_unlocked(b.perk) \
				else "%d/%d@" % [Game.total_pineapples, b.perk.pineapples_needed]
	$Hint.text = _hint if _hint else "%d/%d" % [Game.active_perks.size(), Game.max_perks]
	$Heading.position.y = 46.0 + sin(Time.get_ticks_msec() / 350.0) * 3.0

func _on_play_pressed() -> void:
	Game.save_game()
	main.start_run()

func _on_back_pressed() -> void:
	main.go_to(back_to)
