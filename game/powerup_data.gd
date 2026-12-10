class_name PowerupData
extends Resource
## Something a star can give you.

## Effects the game knows: score_bonus, magnet, invincible, saw_blade.
## A power-up that only changes the weapon can use any id.
@export var id := &""
@export var icon: Texture2D
## Pop-up text picture.
@export var banner: Texture2D
@export var seconds := 10.0
## Optional gun to hold while it lasts.
@export var weapon: WeaponData
