extends Node
## Every sound effect is a child node of sfx.tscn. To change a sound, open that
## scene, click the node and swap its Stream or Volume.

func play(sound: String) -> void:
	var player: AudioStreamPlayer = get_node_or_null(sound)
	if player:
		player.play()
	else:
		push_warning("No sound called '%s' in sfx.tscn" % sound)

func stop_all() -> void:
	for p: AudioStreamPlayer in get_children():
		p.stop()
