extends Arena
## Chaos: classic mode, but a random rule takes over every few seconds.

@export_group("Chaos")
## Add or remove rules here. New rules also need code in _start_rule / _end_rule
## (on/off rules) or _physics_process (rules that keep doing something).
@export var rules: Array[String] = ["double speed", "giant enemies", "tiny hero", "ice floor", "slow motion", "rapid fire", "earthquake", "star shower", "swarm", "mirror world", "nuke rain"]
## Given by the "rapid fire" rule.
@export var rapid_fire_powerup: PowerupData
## Dropped by the "nuke rain" rule.
@export var nuke_scene: PackedScene

## The rule running now ("" means none).
var rule := ""
## The rule the countdown is counting toward.
var next_rule := ""
var count := 0
var _label_tween: Tween
## Was this stage already icy before the "ice floor" rule?
var _was_slippery := false

@onready var countdown_timer: Timer = $CountdownTimer
@onready var rule_label: Label = $CanvasLayer/RuleLabel
@onready var mirror: CanvasLayer = $Mirror
## Steps between nukes (30 steps = 1 second).
@export var nuke_every := 30


func _ready() -> void:
	super()
	entities.child_entered_tree.connect(_on_entity_added)
	_begin_countdown()


func _exit_tree() -> void:
	# Leaving the stage (cleared, died or quit) must undo the rule.
	_end_rule()


func _physics_process(delta: float) -> void:
	super(delta)
	if not is_playing():
		return
	# Rules that keep doing something while they're on.
	match rule:
		"earthquake":
			Game.shake = maxf(Game.shake, 5.0)
		"star shower":
			if steps % 30 == 0 and get_tree().get_node_count_in_group("stars") < 4:
				_spawn_pickup(star_scene)
		"swarm":
			if steps % 10 == 0 and get_tree().get_node_count_in_group("enemies") < max_enemies * 2:
				_spawn_enemy()
		"nuke rain":
			if steps % nuke_every == 0:
				_drop_nuke()


# --- Countdown ---------------------------------------------------------------

func _on_chaos_timer_timeout() -> void:
	_begin_countdown()


func _begin_countdown() -> void:
	var choices := rules.filter(func(r): return r != rule)
	if choices.is_empty():
		choices = rules
	next_rule = choices.pick_random()
	count = 3
	_show_count()
	countdown_timer.start()


func _on_countdown_timer_timeout() -> void:
	count -= 1
	if count > 0:
		_show_count()
		return
	countdown_timer.stop()
	_end_rule()
	rule = next_rule
	_start_rule()
	_show_rule()


# --- Turning rules on and off -------------------------------------------------

func _start_rule() -> void:
	match rule:
		"double speed":
			Engine.time_scale = 2.0
			AudioServer.playback_speed_scale = 2.0
		"tiny hero":
			player.scale = Vector2(0.6, 0.6)
		"ice floor":
			_was_slippery = stage.slippery
			stage.slippery = true
		"slow motion":
			Engine.time_scale = 0.6
			AudioServer.playback_speed_scale = 0.6
		"rapid fire":
			if rapid_fire_powerup:
				player.give_powerup(rapid_fire_powerup)
		"mirror world":
			mirror.show()


func _end_rule() -> void:
	match rule:
		"double speed", "slow motion":
			Engine.time_scale = 1.0
			AudioServer.playback_speed_scale = 1.0
		"tiny hero":
			player.scale = Vector2.ONE
		"ice floor":
			stage.slippery = _was_slippery
		"mirror world":
			mirror.hide()
	rule = ""


# --- Helpers -----------------------------------------------------------------

func _on_entity_added(node: Node) -> void:
	if not node is Enemy:
		return
	match rule:
		"giant enemies":
			node.scale = Vector2(2, 2)
			node.health = 2
		"swarm":
			node.scale = Vector2(0.6, 0.6)


func _drop_nuke() -> void:
	if not nuke_scene:
		return
	print("dropping nuke, scene = ", nuke_scene)
	var nuke = nuke_scene.instantiate()
	nuke.position = player.position + Vector2(randf_range(-60, 60), randf_range(-40, 40))
	entities.add_child(nuke)


func _show_count() -> void:
	if _label_tween:
		_label_tween.kill()
	rule_label.text = "%s in %d" % [next_rule, count]
	rule_label.modulate.a = 1.0


func _show_rule() -> void:
	if _label_tween:
		_label_tween.kill()
	rule_label.text = rule
	rule_label.modulate.a = 0
	_label_tween = create_tween()
	_label_tween.tween_property(rule_label, "modulate:a", 1.0, 0.3)
	_label_tween.tween_interval(1.5)
	_label_tween.tween_property(rule_label, "modulate:a", 0.0, 0.5)
