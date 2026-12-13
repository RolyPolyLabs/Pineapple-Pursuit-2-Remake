class_name WeaponData
extends Resource
## A gun.

## Drawn pointing right.
@export var texture: Texture2D
@export var seconds_between_shots := 0.8
## Degrees for each bullet in a shot. 0 is straight ahead, 180 is behind.
@export var bullet_angles: Array[float] = [0.0]
## Random wobble, in degrees.
@export var wobble := 10.0
## How hard shooting pushes the hero back.
@export var kickback := 16.0
## How far the gun picture slides back on each shot, in pixels.
@export var gun_slide := 24.0
## Moves the gun picture forward (positive) or back (negative), in pixels.
@export var hold_forward := 0.0
## How far its bullets fly, in pixels.
@export var bullet_range := 120.0
