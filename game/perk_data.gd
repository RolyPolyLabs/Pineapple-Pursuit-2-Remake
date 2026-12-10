class_name PerkData
extends Resource
## A perk from the Choose Perks screen. The game checks perks by id.

@export var id := &""
@export var icon: Texture2D
@export var description := ""
## Total pineapples needed to unlock it.
@export var pineapples_needed := 150
