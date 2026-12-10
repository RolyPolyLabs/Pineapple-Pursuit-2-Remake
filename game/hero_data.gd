class_name HeroData
extends Resource
## A playable hero. To add one: duplicate a .tres file in heroes/, change it,
## then add it to the Heroes list in game/game.tscn.

enum Unlock {
	FREE,            ## Available from the start.
	REACH_STAGE,     ## Reach this stage number.
	PINEAPPLES,      ## Collect this many pineapples in total.
	ENEMIES,         ## Defeat this many enemies in total.
	STARS,           ## Collect this many stars in total.
	CLEAR_STAGES,    ## Clear this many stages in total.
	NO_DAMAGE,       ## Clear every stage without getting hurt.
	SECRET,          ## Click your hero after a game over.
}

@export var display_name := ""
## Animations: "idle" and "run".
@export var frames: SpriteFrames
@export var unlock := Unlock.FREE
@export var unlock_amount := 0
## Shown on the hero screen. {n} becomes your progress. @ draws a pineapple, * a star.
@export var hint := ""
## If off, the player has to hold the UNLOCK button.
@export var unlocks_by_itself := false


func progress() -> int:
	match unlock:
		Unlock.REACH_STAGE: return Game.stage_number
		Unlock.PINEAPPLES: return Game.total_pineapples
		Unlock.ENEMIES: return Game.total_enemies
		Unlock.STARS: return Game.total_stars
		Unlock.CLEAR_STAGES: return Game.total_stages
	return 0

func is_earned() -> bool:
	match unlock:
		Unlock.FREE: return true
		Unlock.NO_DAMAGE: return Game.cleared_without_damage
		Unlock.SECRET: return Game.found_secret
	return progress() >= unlock_amount
