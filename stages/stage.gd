class_name Stage
extends Node2D
## A stage. Put scenery in as child nodes; Floor is the background picture.

## Picture shown when the stage begins.
@export var title: Texture2D
@export var enemies: Array[EnemySpawn] = []
@export var enemy_speed := 1.0
## Enemies normally come from both sides.
@export var enemies_only_from_right := false
@export var slippery := false
@export_group("Spikes")
@export var has_spikes := false
## 0 stone, 1 ice, 2 lava.
@export_range(0, 2) var spike_style := 0
