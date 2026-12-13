class_name DefendArena
extends Arena
## Defend the Pineapples: survive waves of enemies that go for your pineapples.

@export_group("Waves")
## Wave 1 uses the first, wave 2 the second, and so on.
## After the list runs out, the last one repeats.
@export var waves: Array[WaveData] = []
## Only used if Waves is empty.
@export var first_wave_size := 4
## Extra enemies each wave. Also used once the Waves list runs out.
@export var extra_per_wave := 2
@export var seconds_between_enemies := 0.5
@export var seconds_between_waves := 3.0

@export_group("Enemies")
## 1.2 means 20% faster than in the normal game.
@export var speed_boost := 1.2
@export var enemies_from_both_sides := true
## Each new wave multiplies enemy speed by this. 1.05 means 5% faster.
@export var speed_up_per_wave := 1.05
## Enemies never go faster than this. 2.0 means double normal speed.
@export var max_speed := 2.0

@export_group("Stars")
## A star appears about 1 in this many checks. There's a check every 3.3 seconds.
@export var star_chance := 5
## Off: no pineapples to protect, so only losing all your hearts ends the game.
@export var lose_without_pineapples := true
var wave := 0
## Enemies still to come this wave, in order.
var queue: Array[PackedScene] = []


func _ready() -> void:
	super()
	stage.enemy_speed *= speed_boost
	if enemies_from_both_sides:
		stage.enemies_only_from_right = false


func _physics_process(delta: float) -> void:
	super(delta)
	if lose_without_pineapples and is_playing() and get_tree().get_node_count_in_group("guarded") == 0:
		lose()

# --- Waves ---------------------------------------------------------------------

func _start_wave() -> void:
	wave += 1
	var best = Game.best_waves.get(Game.mode, 0)
	Game.best_waves[Game.mode] = maxi(best, wave)
	if wave > 1:
		stage.enemy_speed = minf(stage.enemy_speed * speed_up_per_wave, max_speed)
	queue.clear()
	if waves.is_empty():
		for i in first_wave_size + (wave - 1) * extra_per_wave:
			queue.append(stage.enemies.pick_random().enemy)
	else:
		var data = _wave_data()
		for g in data.groups:
			for i in g.count:
				queue.append(g.enemy)
		for i in maxi(0, wave - waves.size()) * extra_per_wave:
			queue.append(data.groups.pick_random().enemy)
	queue.shuffle()
	_show_wave_label()


func _wave_data() -> WaveData:
	return waves[mini(wave, waves.size()) - 1]


func _show_wave_label() -> void:
	var label = $CanvasLayer/WaveLabel
	label.text = "wave %d" % wave
	var fade = create_tween()
	fade.tween_property(label, "modulate:a", 1.0, 0.5)
	fade.tween_interval(1.5)
	fade.tween_property(label, "modulate:a", 0.0, 0.5)


func _send_enemy() -> Enemy:
	var enemy: Enemy = queue.pop_back().instantiate()
	enemy.position = enemy.start_position()
	entities.add_child(enemy)
	return enemy


# --- Timers (these replace the normal arena's versions) ------------------------

func _on_enemy_timer_timeout() -> void:
	if not is_playing():
		enemy_timer.start(0.5)
		return
	var count = get_tree().get_node_count_in_group("enemies")
	if not queue.is_empty():
		_send_enemy()
		enemy_timer.start(seconds_between_enemies)
	elif count == 0:
		_start_wave()
		enemy_timer.start(seconds_between_waves)
	else:
		enemy_timer.start(0.5)


func _on_pineapple_timer_timeout() -> void:
	pass


func _on_star_timer_timeout() -> void:
	if not is_playing() or steps < 300:
		return
	if get_tree().get_node_count_in_group("stars") == 0:
		if randi_range(1, 2 if Game.hp == 1 else star_chance) == 1:
			_spawn_pickup(star_scene)
