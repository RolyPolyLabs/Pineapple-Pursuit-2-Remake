class_name WaveData
extends Resource
## One wave in Defend mode.

## Enemies are picked at random from this list.
## Add one more than once to make it more common.
@export var groups: Array[WaveEnemy] = []
