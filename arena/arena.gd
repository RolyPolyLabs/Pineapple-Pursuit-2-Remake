class_name Arena
extends Node2D
## One stage being played. The three Timer nodes control how often things appear.

signal finished
signal player_died

enum State { PLAYING, CLEARED, DYING, OVER }

@export_group("Scenes")
@export var pineapple_scene: PackedScene
@export var star_scene: PackedScene
@export var portal_scene: PackedScene
@export_group("Limits")
@export_group("Enemies")
## On: enemies ignore the hero and only go for guarded pineapples.
@export var enemies_ignore_hero := false
@export var show_score := false
@export var max_enemies := 15
@export var max_pineapples := 3
@export_group("Seconds between enemies (shortest, longest)")
@export var chill_wait := Vector2(2.0, 4.0)
@export var normal_wait := Vector2(1.0, 2.7)
@export var hard_wait := Vector2(0.03, 2.0)

@onready var player: Player = $Entities/Player
@onready var entities: Node2D = $Entities
@onready var effects: Node2D = $Effects
@onready var camera: Camera2D = $Camera
@onready var enemy_timer: Timer = $EnemyTimer
## If not empty, stars here give these instead of the list in game.tscn.
@export var star_powerups: Array[PowerupData] = []


var state := State.PLAYING
var stage: Stage
var spikes: TileMapLayer
var steps := 0


func _ready() -> void:
	Game.arena = self
	Game.max_hp = Game.hearts
	if Game.has_perk(&"extra_heart"):
		Game.max_hp += 1
	if Game.difficulty == Game.Difficulty.CHILL:
		Game.max_hp += Game.chill_extra_hearts
	Game.hp = Game.max_hp
	Game.shake = 0.0
	stage = Game.stages[Game.stage_index()].instantiate()
	entities.add_child(stage)
	_add_spikes()
	if Game.has_perk(&"powerup_start"):
		get_tree().create_timer(1.0).timeout.connect(_give_start_powerup)

func is_playing() -> bool:
	return state == State.PLAYING

## Runs 30 times a second.
func _physics_process(_delta: float) -> void:
	steps += 1
	var angle = randf() * TAU
	var view = Vector2.from_angle(angle) * Game.shake
	Game.shake *= 0.7
	if Game.hp < 2 and state != State.OVER:
		Game.shake = maxf(Game.shake, 0.5)
	camera.position = player.position * 0.05 - view * 0.95


# --- Things that appear ------------------------------------------------------

func _add_spikes() -> void:
	if not stage.has_spikes or Game.difficulty == Game.Difficulty.CHILL:
		return
	spikes = Game.spike_layouts.pick_random().instantiate()
	for cell in spikes.get_used_cells():
		spikes.set_cell(cell, 0, Vector2i(stage.spike_style, 0))
	stage.add_child(spikes)

func _on_enemy_timer_timeout() -> void:
	var wait: Vector2 = [chill_wait, normal_wait, hard_wait][Game.difficulty]
	enemy_timer.start(0.1)
	if not is_playing() or Game.score == 0 or steps < 90:
		return
	var count = get_tree().get_node_count_in_group("enemies")
	if count >= max_enemies:
		return
	_spawn_enemy()
	if count == 0 and randf() < 0.25:
		_spawn_enemy()
	var longest = maxf(wait.x, wait.y - Game.stage_number * 0.07)
	enemy_timer.start(maxf(0.05, randf_range(wait.x, longest)))

func _spawn_enemy() -> void:
	var total = 0.0
	var choices: Array[EnemySpawn] = []
	for s in stage.enemies:
		if float(Game.score) / Game.goal >= s.after_progress:
			choices.append(s)
			total += s.weight
	var roll = randf() * total
	for s in choices:
		roll -= s.weight
		if roll <= 0:
			var same = 0
			for e in get_tree().get_nodes_in_group("enemies"):
				if e.scene_file_path == s.enemy.resource_path:
					same += 1
			if same < s.limit:
				var enemy: Enemy = s.enemy.instantiate()
				enemy.position = enemy.start_position()
				entities.add_child(enemy)
			return

func _on_pineapple_timer_timeout() -> void:
	if is_playing() and Game.score < Game.goal \
			and get_tree().get_node_count_in_group("pineapples") < max_pineapples:
		_spawn_pickup(pineapple_scene)

func _on_star_timer_timeout() -> void:
	if not is_playing() or Game.stage_number < 2 or steps < 300:
		return
	if get_tree().get_node_count_in_group("stars") == 0:
		if randi_range(1, 2 if Game.hp == 1 else 5) == 1:
			_spawn_pickup(star_scene)

func _spawn_pickup(scene: PackedScene) -> void:
	var cell = Vector2i(randi_range(1, 10), randi_range(1, 5))
	while spikes and spikes.get_cell_source_id(cell) != -1:
		cell = Vector2i(randi_range(1, 10), randi_range(1, 5))
	var p: Node2D = scene.instantiate()
	p.position = Vector2(-220, -120) + Vector2(cell) * 40.0 + Vector2(randf_range(-4, 4), randf_range(-4, 4))
	entities.add_child(p)

func _give_start_powerup() -> void:
	if is_playing():
		player.give_powerup(Game.arena.powerup_choices().pick_random())
		Sfx.play("star")


# --- Winning and losing ------------------------------------------------------

func check_goal() -> void:
	if is_playing() and Game.score >= Game.goal:
		state = State.CLEARED
		Game.show_banner(Game.stage_clear_banner)
		Sfx.play("stage_clear")
		Game.shake += 10.0
		clear_everything()
		var portal = portal_scene.instantiate()
		portal.entered.connect(func() -> void: finished.emit())
		entities.add_child.call_deferred(portal)

func clear_everything() -> void:
	for group: String in ["enemies", "pineapples", "stars", "bullets"]:
		for n in get_tree().get_nodes_in_group(group):
			Fx.puff(n.global_position)
			n.queue_free()

func lose() -> void:
	if state == State.DYING or state == State.OVER:
		return
	state = State.DYING
	Sfx.play("hurt")
	for i in 30:
		Game.shake = maxf(Game.shake, 1.0)
		await get_tree().physics_frame
	Sfx.play("explode")
	clear_everything()
	player.fall_over()
	await get_tree().create_timer(1.0).timeout
	state = State.OVER
	player_died.emit()
func powerup_choices() -> Array[PowerupData]:
	return star_powerups if not star_powerups.is_empty() else Game.star_powerups
