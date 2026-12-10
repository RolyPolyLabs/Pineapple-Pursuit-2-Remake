extends Arena
@export_group("Waves")
## 1.2 means 20% faster than in the normal game.
@export var speed_boost := 1.2
@export var enemies_from_both_sides := true
@export var first_wave_size := 4
## Extra enemies each wave.
@export var extra_per_wave := 2
@export var seconds_between_enemies := 1.0
@export var seconds_between_waves := 3.0

var wave := 0
## Enemies still to come this wave.
var to_send := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	stage.enemy_speed *= speed_boost
	if enemies_from_both_sides:
		stage.enemies_only_from_right = false
func _on_pineapple_timer_timeout() -> void:
	pass
func _start_wave() -> void:
	wave += 1
	to_send = first_wave_size + (wave - 1) * extra_per_wave
	print("Wave ", wave, ": ", to_send, " enemies")

func _on_enemy_timer_timeout() -> void:
	var count = get_tree().get_node_count_in_group("enemies")
	if not is_playing():
		enemy_timer.start(0.5)
		return
	if to_send > 0:
		_send_enemy()
		enemy_timer.start(seconds_between_enemies)
	elif count == 0:
		_start_wave()
		enemy_timer.start(seconds_between_waves)
	else:
		enemy_timer.start(0.5)

func _send_enemy() -> void:
	var choice: EnemySpawn = stage.enemies.pick_random()
	var enemy: Enemy = choice.enemy.instantiate()
	enemy.position = enemy.start_position()
	entities.add_child(enemy)
	to_send -= 1
