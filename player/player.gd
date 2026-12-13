class_name Player
extends CharacterBody2D
## The hero. Speeds are in pixels per step; there are 30 steps a second.

@export_group("Running")
@export var run_power := 2.2
## With the "move faster" perk.
@export var fast_run_power := 2.7
## Closer to 1 is more slippery.
@export_range(0, 1) var grip := 0.6
@export_range(0, 1) var ice_grip := 0.95
@export_group("Dashing")
@export_group("Aiming")

## On: shoot toward the mouse. Off: only left and right, like the original.
@export var full_mouse_aim := true
@export var dash_power := 32.0
@export var dash_wait := 30
@export_group("Moving")
## Off: the hero can't run or dash, and can't be pushed around.
@export var can_move := true
## Leave empty to use the normal starting gun from game.tscn.
@export var starting_weapon: WeaponData

## With the "faster dash" perk.
@export var fast_dash_wait := 20
@export_group("Getting hurt")
@export var safe_steps := 60
@export_group("Scenes")
@export var bullet_scene: PackedScene
@export var enemy_bullet_scene: PackedScene
@export var saw_scene: PackedScene

@onready var body: AnimatedSprite2D = $Body
@onready var shadow: Sprite2D = $Shadow
@onready var gun: Sprite2D = $Gun
@onready var magnet: Sprite2D = $Magnet

var run := Vector2.ZERO
var knock := Vector2.ZERO
var height := 400.0
var lift := -2.0
var since_dash := 99
var safe := 0
var weapon: WeaponData
## PowerupData -> steps left
var powerups := {}
var facing := 1.0
var aim := Vector2.RIGHT
var portal_spin := 0.0
var pineapples_held := 0
var kills := 0
var fallen := false
var _steps := 0
var _shoot_wait := 0.0
var _gun_kick := 0.0
var _body_size := 1.0

func _default_weapon() -> WeaponData:
	return starting_weapon if starting_weapon else Game.starting_weapon
func _ready() -> void:
	weapon = _default_weapon()
	body.sprite_frames = Game.hero.frames
	body.play("idle")
	gun.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		Game.keyboard_aim = false
	if event.is_action_pressed("shoot_left"):
		Game.keyboard_aim = true
		facing = -1.0
	elif event.is_action_pressed("shoot_right"):
		Game.keyboard_aim = true
		facing = 1.0
	elif event.is_action_pressed("shoot_up") or event.is_action_pressed("shoot_down"):
		Game.keyboard_aim = true
	if fallen and event is InputEventMouseButton and event.pressed \
			and get_global_mouse_position().distance_to(position) < 32:
		kick_fallen()

func _physics_process(_delta: float) -> void:
	_steps += 1
	var alive = Game.arena.state in [Arena.State.PLAYING, Arena.State.CLEARED]
	if alive:
		_control()
	if alive or fallen:
		_move()
	if alive:
		_count_down_powerups()
		_shoot()
		_check_hurt()
	_draw_hero(alive)


# --- Moving ------------------------------------------------------------------

func _control() -> void:
	if not can_move:
		return
	if _steps <= 35:
		return
	if since_dash > (fast_dash_wait if Game.has_perk(&"faster_dash") else dash_wait) \
			and Input.is_action_pressed("dash"):
		Sfx.play("dash")
		Fx.puff(position)
		run = (run.normalized() if run.length() > 0.01 else Vector2.RIGHT) * dash_power
		height += 20.0
		since_dash = 0
	if since_dash > 5 and height < 5:
		var power = fast_run_power if Game.has_perk(&"move_faster") else run_power
		var keys = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
		run += keys.sign() * power
	since_dash += 1

func _move() -> void:
	if not can_move:
		run = Vector2.ZERO
		knock = Vector2.ZERO
	lift -= 2.0
	height += lift
	if height < 0:
		if absf(lift) > 5:
			Sfx.play("land")
			Game.shake += 2.0
			Fx.puff(position)
		height -= lift
		lift = -lift / 4.0
		if height < 1:
			height = 0.0
	velocity = (run + knock) * 30.0
	move_and_slide()
	if fallen and get_slide_collision_count() > 0:
		knock = knock.bounce(get_slide_collision(0).get_normal())
	var keys = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	run *= ice_grip if Game.arena.stage.slippery and since_dash > 7 and keys == Vector2.ZERO else grip
	knock *= 0.7


# --- Shooting ----------------------------------------------------------------

func _shoot() -> void:
	var keys = Input.get_vector("shoot_left", "shoot_right", "shoot_up", "shoot_down")
	if full_mouse_aim and not Game.keyboard_aim:
		aim = (get_global_mouse_position() - position).normalized()
	elif full_mouse_aim and keys != Vector2.ZERO:
		aim = keys.normalized()
	elif not full_mouse_aim:
		aim = Vector2(facing, 0)
	if not Game.keyboard_aim:
		facing = 1.0 if get_global_mouse_position().x >= position.x else -1.0
	_gun_kick *= 0.8
	_shoot_wait -= 1.0 / 30.0
	if _shoot_wait > 0 or _steps < 20:
		return
	if not (Input.is_action_pressed("shoot") or Input.is_action_pressed("shoot_left") or Input.is_action_pressed("shoot_right") or Input.is_action_pressed("shoot_up") or Input.is_action_pressed("shoot_down")):
		return
	for angle in weapon.bullet_angles:
		var dir = aim.rotated(deg_to_rad(angle))
		var b = add_bullet(bullet_scene, position + run + dir * 24.0, dir.rotated(deg_to_rad(randf_range(-weapon.wobble, weapon.wobble))))
		b.reach = weapon.bullet_range
		b.scale = scale
	knock -= aim * weapon.kickback
	_gun_kick += weapon.gun_slide
	_gun_kick = minf(_gun_kick + weapon.gun_slide, 24.0)
	_shoot_wait = weapon.seconds_between_shots * (0.7 if Game.has_perk(&"shoot_faster") else 1.0)

func add_bullet(scene: PackedScene, at: Vector2, dir: Vector2) -> Bullet:
	var b: Bullet = scene.instantiate()
	b.position = at
	b.direction = dir
	Game.arena.entities.add_child(b)
	return b

## Is the gun still reloading?
func is_reloading() -> bool:
	return _shoot_wait > 0


# --- Power-ups ---------------------------------------------------------------

func give_powerup(p: PowerupData) -> void:
	if p.id == &"heal_pineapples":
		for pine in get_tree().get_nodes_in_group("pineapple_spots"):
			pine.heal(2)
		Game.show_banner(p.banner, position + Vector2(0, -12))
		return
	if p.weapon:
		for other: PowerupData in powerups.keys():
			if other.weapon:
				powerups.erase(other)
		weapon = p.weapon
	powerups[p] = int(p.seconds * 30.0 * (1.3 if Game.has_perk(&"longer_powerups") else 1.0))
	Game.show_banner(p.banner, position + Vector2(0, -12))


func has_powerup(id: StringName) -> bool:
	for p: PowerupData in powerups:
		if p.id == id:
			return true
	return false

func _count_down_powerups() -> void:
	for p: PowerupData in powerups.keys():
		powerups[p] -= 1
		if powerups[p] <= 0:
			powerups.erase(p)
			Sfx.play("expire")
			if p.weapon:
				weapon = _default_weapon()
	if has_powerup(&"saw_blade") and _steps % 35 == 0:
		add_bullet(saw_scene, position, Vector2.UP)


# --- Getting hurt ------------------------------------------------------------

func _check_hurt() -> void:
	safe = maxi(0, safe - 1)
	if Game.arena.state != Arena.State.PLAYING:
		return
	for area in $Hurtbox.get_overlapping_areas():
		if area is Enemy and area.touch_hurts and area.height < 4:
			hurt(safe_steps)
	if height < 4:
		for thing in $Hurtbox.get_overlapping_bodies():
			if thing is TileMapLayer:
				hurt(safe_steps)

func hurt(safe_for: int) -> void:
	if safe > 0 or since_dash <= 12 or has_powerup(&"invincible") or not Game.arena.is_playing():
		return
	safe = safe_for
	Game.hp -= 1
	Game.damage_taken += 1
	Game.shake += 15.0
	Sfx.play("explode")
	Sfx.play("hurt")
	if Game.has_perk(&"explode_when_hurt"):
		for i in 8:
			add_bullet.call_deferred(bullet_scene, position, Vector2.UP.rotated(i * TAU / 8))
	if Game.hp < 1:
		Game.arena.lose()

func heal() -> void:
	if Game.hp < Game.max_hp:
		Game.hp += 1
		Fx.plus_hp(position)
		Sfx.play("heal")

func count_kill() -> void:
	kills += 1
	Game.total_enemies += 1
	Game.check_unlocks()
	if Game.has_perk(&"vampire") and kills % 15 == 0:
		heal()

func fall_over() -> void:
	fallen = true
	Fx.puff(position)
	knock += Vector2.from_angle(randf() * TAU) * 56.0

func kick_fallen() -> void:
	Game.shake += 2.0
	Fx.puff(position)
	knock += Vector2.from_angle(randf() * TAU) * 56.0
	Game.found_secret = true
	Game.check_unlocks()


# --- Looks -------------------------------------------------------------------

func _draw_hero(alive: bool) -> void:
	gun.offset = Vector2(weapon.hold_forward, 0)
	var shielded = has_powerup(&"invincible")
	body.position.y = -height
	body.flip_h = facing < 0
	var running = absf(run.x) + absf(run.y) > 2
	body.play("run" if running and alive else "idle")
	if running and alive and _steps % 6 == 0:
		Sfx.play(["step_1", "step_2"].pick_random())
	_body_size += ((1.25 if shielded else 1.0) - _body_size) * 0.6
	body.scale = Vector2.ONE * _body_size
	var bright = 0.0
	if Game.arena.state == Arena.State.DYING and not fallen:
		bright = (_steps / 4) % 2
	elif alive and (shielded or since_dash < 11):
		bright = ((_steps / 3) % 2) * 0.4
	if portal_spin > 0:
		bright = portal_spin
		body.rotation_degrees += portal_spin * 60.0
	elif not fallen:
		body.rotation = 0.0
	else:
		body.rotation_degrees = 90.0
	body.material.set_shader_parameter("brightness", bright)
	body.material.set_shader_parameter("grey", 1.0 if fallen else 0.0)
	shadow.modulate.a = clampf(0.4 - height / 500.0, 0.0, 0.4)
	gun.visible = alive
	gun.texture = weapon.texture
	gun.rotation = aim.angle()
	gun.flip_v = facing < 0
	gun.position = Vector2(-facing * _gun_kick, -height - absf(sin(_steps * 0.12) * 2.0))
	magnet.visible = alive and has_powerup(&"magnet")
	magnet.rotation = randf() * TAU
