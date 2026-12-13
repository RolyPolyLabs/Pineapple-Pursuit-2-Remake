extends Node
## Shows one screen at a time and starts stages.

@export var arena_scene: PackedScene
@export var defend_arena_scene: PackedScene
@export var last_stand_arena_scene: PackedScene
@export var chaos_arena_scene: PackedScene
@onready var screens: CanvasLayer = $Screens
@onready var hud: CanvasLayer = $HUD
var screen := ""

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	for s: Screen in screens.get_children():
		s.main = self
	hud.hide()
	go_to("Story")

func go_to(screen_name: String) -> void:
	screen = screen_name
	for s: Screen in screens.get_children():
		s.set_open(s.name == screen_name)
	$MenuBackground.visible = not is_instance_valid(Game.arena)
	$MenuCrosshair.visible = screen_name != ""
	$Music.set_screen(screen_name if screen_name else "Playing")

func start_run() -> void:
	Game.start_run()
	start_stage()

func start_stage() -> void:
	print("Mode: '", Game.mode, "'")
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
