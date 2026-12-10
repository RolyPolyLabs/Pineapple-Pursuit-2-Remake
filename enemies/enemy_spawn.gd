class_name EnemySpawn
extends Resource
## One line in a stage's list of enemies.

@export var enemy: PackedScene
## How often it is picked compared with the others.
@export var weight := 1.0
## Most of this enemy on screen at once.
@export var limit := 3
## Only appears after this much of the goal is collected (0 to 1).
@export_range(0, 1, 0.05) var after_progress := 0.0
