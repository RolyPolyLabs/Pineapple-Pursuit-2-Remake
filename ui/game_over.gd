extends Screen
## Shows the final score (or wave) and sends it to the online leaderboard.

## Which online board each mode sends to.
const BOARDS := {
	"Classic": "classic",
	"Defend": "defend",
	"Last Stand": "last-stand",
	"Chaos": "chaos",
}

var _shown := 0.0
var _last := 0
var _total := 0
var _end := "$"
## The arena whose score was already sent, so going back doesn't send it twice.
var _sent_for: Node = null


func _on_open() -> void:
	_shown = 0.0
	_last = 0
	if Game.arena is DefendArena:
		_total = Game.arena.wave
		_end = ""
		$Best.text = "best wave:%d" % Game.best_waves.get(Game.mode, 0)
	else:
		_total = Game.run_score
		_end = "$"
		$Best.text = "best:%d" % Game.best_score
	if Game.arena != _sent_for:
		_sent_for = Game.arena
		_submit_online(_total)


func _physics_process(_delta: float) -> void:
	_shown += (1.0 - _shown) * 0.1
	var n = roundi(_total * _shown)
	if n != _last:
		_last = n
		Sfx.play("squish_1")
	$Score.text = "%d%s" % [n, _end]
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


# --- Online leaderboard -------------------------------------------------------

func _submit_online(value: int) -> void:
	print("submit check: online=", main.online, " value=", value, " mode=", Game.mode)
	if not main.online or value <= 0:
		return
	var board: String = BOARDS.get(str(Game.mode), "")
	if board.is_empty():
		print("No online board for mode: ", Game.mode)
		return
	CheddaBoards.submit_score_to_board(board, value, 0)
