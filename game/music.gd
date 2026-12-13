extends Node
## Background music. Slows down, speeds up and fades with what's happening.

@onready var menu: AudioStreamPlayer = $Menu
@onready var battle: AudioStreamPlayer = $Battle
@onready var intro: AudioStreamPlayer = $Intro

var _pitch := 0.0
var _screen := ""

func set_screen(screen: String) -> void:
	_screen = screen
	var want = menu
	if screen == "Intro":
		want = intro
	elif screen in ["Title", "Unlocks", "Playing", "GameOver"]:
		want = battle
	for p: AudioStreamPlayer in [menu, battle, intro]:
		if p != want:
			p.stop()
	if not want.playing:
		want.play()

func _physics_process(_delta: float) -> void:
	var volume = 25.0
	var target = 2.0
	match _screen:
		"Story":
			_pitch = -150.0
			target = -150.0
		"StageMap":
			volume = 5.0
		"LoopWin":
			volume = 5.0
			target = 25.0
		"GameOver":
			volume = 10.0
			_pitch = -79.0
			target = -79.0
		"Playing":
			if is_instance_valid(Game.arena):
				var lost = 1.0 - float(Game.hp) / Game.max_hp
				target = 2.0 + lost * 12.0
				volume += lost * 6.0
				if Game.arena.state == Arena.State.CLEARED:
					volume = 3.0
					target = -20.0
				elif Game.arena.player.has_powerup(&"invincible"):
					target = 35.0
		"Paused":
			volume = 10.0
			target = -50.0
	_pitch += (target - _pitch) * 0.1
	for p: AudioStreamPlayer in [menu, battle]:
		p.volume_db = linear_to_db(volume / 100.0)
		p.pitch_scale = pow(2.0, _pitch / 120.0)
