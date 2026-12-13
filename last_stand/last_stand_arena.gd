extends DefendArena
## Last Stand: you can't move, so shoot enemies before they reach you.

func _ready() -> void:
	super()
	# This mode has no pineapples to protect, so remove the ones from Defend.
	for p in get_tree().get_nodes_in_group("pineapple_spots"):
		p.remove_from_group("guarded")
		p.queue_free()


## No stars: you can't move, so you couldn't pick them up.
func _on_star_timer_timeout() -> void:
	pass
