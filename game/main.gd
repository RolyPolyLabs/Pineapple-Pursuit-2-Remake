extends Node
## Shows one screen at a time, starts stages, and connects the online leaderboard.

const SECRETS_PATH := "res://secrets.cfg"

@export var arena_scene: PackedScene
@export var defend_arena_scene: PackedScene
@export var last_stand_arena_scene: PackedScene
@export var chaos_arena_scene: PackedScene

@onready var screens: CanvasLayer = $Screens
@onready var hud: CanvasLayer = $HUD

var screen := ""
## True once the leaderboard is connected.
var online := false


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	for s: Screen in screens.get_children():
		s.main = self
	hud.hide()
	go_to("Story")
	_connect_leaderboard()


func go_to(screen_name: String) -> void:
	screen = screen_name
	for s: Screen in screens.get_children():
		s.set_open(s.name == screen_name)
	$MenuBackground.visible = not is_instance_valid(Game.arena)
	$MenuCrosshair.visible = screen_name != ""
	$Music.set_screen(screen_name if screen_name else "Playing")


# --- Stages ------------------------------------------------------------------

func start_run() -> void:
	Game.start_run()
	start_stage()


func start_stage() -> void:
	close_arena()
	var scene = arena_scene
	match str(Game.mode):
		"Defend":
			scene = defend_arena_scene
		"Last Stand":
			scene = last_stand_arena_scene
		"Chaos":
			scene = chaos_arena_scene
	var a: Arena = scene.instantiate()
	a.finished.connect(_on_stage_finished, CONNECT_DEFERRED)
	a.player_died.connect(_on_player_died)
	$World.add_child(a)
	hud.show()
	hud.start()
	go_to("")


func close_arena() -> void:
	hud.hide()
	if is_instance_valid(Game.arena):
		$World.remove_child(Game.arena)
		Game.arena.queue_free()
	Game.arena = null


func _on_stage_finished() -> void:
	var looped = Game.is_last_stage()
	Sfx.stop_all()
	Sfx.play("stage_end")
	Game.next_stage()
	close_arena()
	go_to("LoopWin" if looped else "StageMap")
	Game.save_game()


func _on_player_died() -> void:
	hud.hide()
	go_to("GameOver")
	Game.save_game()


# --- Online leaderboard ------------------------------------------------------

func _connect_leaderboard() -> void:
	var secrets := ConfigFile.new()
	if secrets.load(SECRETS_PATH) != OK:
		print("No secrets.cfg - online leaderboards are off")
		return
	var key: String = secrets.get_value("cheddaboards", "api_key", "")
	if key.is_empty():
		print("secrets.cfg has no api_key")
		return
	CheddaBoards.set_api_key(key)
	CheddaBoards.score_submitted_to_board.connect(_on_score_sent)
	CheddaBoards.score_error.connect(func(reason): print("Score failed: ", reason))
	await CheddaBoards.wait_until_ready()
	CheddaBoards.login_anonymous()
	# Loads your name, and tells the plugin you already exist on the server.
	CheddaBoards.get_player_profile()
	online = true
	print("Leaderboard connected")


func _on_score_sent(board_id, score, _streak) -> void:
	print("Score sent to ", board_id, ": ", score)
	# A brand-new player's name (set before their first score) finishes syncing here.
	CheddaBoards.get_player_profile()
