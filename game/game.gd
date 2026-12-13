extends Node
## Game data that lasts between stages. Open game.tscn and look at the Inspector
## to change the lists of stages, heroes, perks and power-ups.

signal banner_requested(texture: Texture2D, at: Vector2)
signal score_changed

enum Difficulty { CHILL, NORMAL, HARD }

@export_group("Content")
## Played in this order, then repeated in endless mode.
@export var stages: Array[PackedScene] = []
@export var heroes: Array[HeroData] = []
@export var perks: Array[PerkData] = []
## Every power-up a star can give.
@export var star_powerups: Array[PowerupData] = []
## One is picked at random on stages that have spikes.
@export var spike_layouts: Array[PackedScene] = []
@export var starting_weapon: WeaponData

@export_group("Rules")
@export var hearts := 3
@export var chill_extra_hearts := 2
@export var max_perks := 3
## Pineapples needed on the very first stage.
@export var first_goal := 20
@export var highest_goal := 120

@export_group("Pictures")
@export var new_unlock_banner: Texture2D
@export var stage_clear_banner: Texture2D

# Progress
var difficulty := Difficulty.NORMAL
var hero: HeroData
var unlocked: Array[HeroData] = []
var ready_to_unlock: Array[HeroData] = []
var active_perks: Array[PerkData] = []
var total_pineapples := 0
var total_enemies := 0
var total_stars := 0
var total_stages := 0
var cleared_without_damage := false
var found_secret := false
var best_score := 0
## Best wave reached in each mode, by mode name.
var best_waves := {}
## "Classic", "Defend" or "LastStand": the name of the chosen carousel card.
var mode := "Classic"
# Current run
var stage_number := 1
var score := 0
var goal := 20
var run_score := 0
var hp := 3
var max_hp := 3
var damage_taken := 0
var shake := 0.0
## True while aiming with the arrow keys, false while aiming with the mouse.
var keyboard_aim := false
var arena: Arena


func _ready() -> void:
	for h in heroes:
		if h.unlock == HeroData.Unlock.FREE:
			unlocked.append(h)
	hero = unlocked[0]
	load_game()

func start_run() -> void:
	stage_number = 1
	score = 0
	run_score = 0
	damage_taken = 0
	goal = first_goal

func next_stage() -> void:
	if is_last_stage() and damage_taken == 0:
		cleared_without_damage = true
	total_stages += 1
	stage_number += 1
	score = 0
	goal = _goal_for_stage()
	check_unlocks()

## 0 for the first stage in the list.
func stage_index() -> int:
	return (stage_number - 1) % stages.size()

func is_last_stage() -> bool:
	return stage_index() == stages.size() - 1

func _goal_for_stage() -> int:
	var base = 25.0 if difficulty == Difficulty.CHILL else 40.0
	var loops = (stage_number - 1) / stages.size()
	var g = base + float(stage_index() + 1) / stages.size() * 60.0 + 3.0 * loops
	return mini(roundi(g), highest_goal)

func add_score(amount: int) -> void:
	score += amount
	run_score += amount
	total_pineapples += amount
	best_score = maxi(best_score, run_score)
	score_changed.emit()
	check_unlocks()

func has_perk(id: StringName) -> bool:
	return active_perks.any(func(p: PerkData) -> bool: return p.id == id)

func is_perk_unlocked(p: PerkData) -> bool:
	return total_pineapples >= p.pineapples_needed

func check_unlocks() -> void:
	for h in heroes:
		if h in unlocked or h in ready_to_unlock or not h.is_earned():
			continue
		if h.unlocks_by_itself:
			unlocked.append(h)
		else:
			ready_to_unlock.append(h)
		show_banner(new_unlock_banner, Vector2(0, -120))

func unlock_hero(h: HeroData) -> void:
	ready_to_unlock.erase(h)
	if not h in unlocked:
		unlocked.append(h)
	save_game()

## Pop-up text. (0, 0) is the middle of the screen.
func show_banner(texture: Texture2D, at := Vector2.ZERO) -> void:
	banner_requested.emit(texture, at)
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		save_game()

# --- Saving ------------------------------------------------------------------

const SAVE_PATH = "user://save.cfg"

func save_game() -> void:
	var f = ConfigFile.new()
	f.set_value("progress", "total_pineapples", total_pineapples)
	f.set_value("progress", "total_enemies", total_enemies)
	f.set_value("progress", "total_stars", total_stars)
	f.set_value("progress", "total_stages", total_stages)
	f.set_value("progress", "cleared_without_damage", cleared_without_damage)
	f.set_value("progress", "found_secret", found_secret)
	f.set_value("progress", "unlocked", _paths(unlocked))
	f.set_value("progress", "ready_to_unlock", _paths(ready_to_unlock))
	f.set_value("records", "best_score", best_score)
	f.set_value("records", "best_waves", best_waves)
	f.set_value("choices", "hero", hero.resource_path)
	f.set_value("choices", "difficulty", difficulty)
	f.save(SAVE_PATH)

func load_game() -> void:
	var f = ConfigFile.new()
	if f.load(SAVE_PATH) != OK:
		return  # Nothing saved yet: first time playing.
	total_pineapples = f.get_value("progress", "total_pineapples", 0)
	total_enemies = f.get_value("progress", "total_enemies", 0)
	total_stars = f.get_value("progress", "total_stars", 0)
	total_stages = f.get_value("progress", "total_stages", 0)
	cleared_without_damage = f.get_value("progress", "cleared_without_damage", false)
	found_secret = f.get_value("progress", "found_secret", false)
	for path in f.get_value("progress", "unlocked", []):
		var h = _hero_from_path(path)
		if h and not h in unlocked:
			unlocked.append(h)
	for path in f.get_value("progress", "ready_to_unlock", []):
		var h = _hero_from_path(path)
		if h and not h in unlocked and not h in ready_to_unlock:
			ready_to_unlock.append(h)
	best_score = f.get_value("records", "best_score", 0)
	best_waves = f.get_value("records", "best_waves", {})
	var chosen = _hero_from_path(f.get_value("choices", "hero", ""))
	if chosen in unlocked:
		hero = chosen
	difficulty = f.get_value("choices", "difficulty", difficulty)

## Heroes are saved as their file paths, like "res://heroes/piney.tres".
func _paths(list: Array[HeroData]) -> Array:
	return list.map(func(h): return h.resource_path)

func _hero_from_path(path: String) -> HeroData:
	for h in heroes:
		if h.resource_path == path:
			return h
	return null
