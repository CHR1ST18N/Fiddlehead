extends PlayerState
@onready var climbingsound: AudioStreamPlayer = $"../../climbing"



func enter(_previous_state_path: String, _data := {}) -> void:
	if player.climbing_backwards == true:
		player.z_index = 1
	else:
		player.z_index = -1
	if player.growth_state > 0:
		if player.climbing_upwards == true:
			player.current_state = "climbingupwards"
			player.animations.rotation_degrees = 20*-player.last_direction
		elif player.climbing_sideways == true:
			player.current_state = "climbingsideways"
		elif player.climbing_backwards == true:
			player.current_state = "climbingbackwards"
		player.animation_handler()
		player.velocity.y = 0.0


#checks if the player is climbing and sets the up and down direction.
#Also allows the player to walk away or jump from the wall to unbind 
#from the wall.

func physics_update(_delta: float) -> void:
	if player.is_climbing == true:
		var direction_y = Input.get_axis("move_up","move_down")
		if player.reached_climbing_low:
			if direction_y < 0:
				player.velocity.y = direction_y * player.climbing_speed
		elif player.reached_climbing_top:
			if direction_y > 0:
				player.velocity.y = direction_y * player.climbing_speed
		else:
			player.velocity.y = direction_y * player.climbing_speed

		var direction_x = Input.get_axis("move_left","move_right")
		if direction_x > 0:
			player.last_direction = 1
		elif direction_x < 0:
			player.last_direction = -1
		player.velocity.x = direction_x * player.speed

		player.move_and_slide()

		if !climbingsound.is_playing():
			climbingsound.play()

		if Input.is_action_just_pressed("jump"):
			player.velocity.y = 0
			player.animations.rotation_degrees = 0
			player.z_index = 1
			finished.emit(JUMPING)
		
	elif player.is_climbing == false:
		climbingsound.stop()
		player.animations.rotation_degrees = 0
		player.z_index = 1
		finished.emit(FALLING)
		
		
