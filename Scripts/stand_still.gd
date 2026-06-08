extends PlayerState


# Called when the node enters the scene tree for the first time.
func enter(_previous_state_path: String, _data := {}) -> void:
	player.velocity.x = 0
	
	
func physics_update(delta: float) -> void:
	player.velocity.y = player.gravity *delta
	if player.is_on_floor():
		player.current_state = "idle"
	else:
		player.current_state = "falling"
	player.animation_handler()
	if player.force_stand_still == false:
		finished.emit(FALLING)
