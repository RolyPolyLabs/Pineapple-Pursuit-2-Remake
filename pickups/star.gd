extends Pickup
## Heals and gives a random power-up. Watches the hero.

@export var look_ahead: Texture2D
@export var look_left: Texture2D
@export var look_right: Texture2D
@export var happy: Texture2D

func _ready() -> void:
	add_to_group("stars")

func _physics_process(delta: float) -> void:
	var gap = Game.arena.player.position - position
	if gap.length() < 80:
		body.texture = happy
	elif absf(gap.x) < 40:
		body.texture = look_ahead
	else:
		body.texture = look_right if gap.x > 0 else look_left
	super(delta)

func _collect(player: Player) -> void:
	Sfx.play("star")
	Fx.puff(position)
	Game.shake += 1.0
	Game.total_stars += 1
	Game.check_unlocks()
	player.heal()
	player.give_powerup(Game.arena.powerup_choices().pick_random())
