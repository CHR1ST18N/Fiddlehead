extends PlayerState

@onready var jump_sound_level_1 = $"../../jumping"
var jump_time: float = 0.0
var mini_jump: float = 0.0
var last_state: State= null

#Sets the right animation and gives the player a jump velocity only on 
#entering this state
func enter(_previous_state_path: String, _data := {}) -> void:
	last_state = get_previous_state()
	jump_time = 0.0
	jump_sound_level_1.pitch_scale = randf_range(0.90, 1.1)
	jump_sound_level_1.play()
	player.velocity.y = player.jump_speed
	if player.growth_state > 0:
		player.current_state = "jumpingup"
		player.animation_handler()
		await player.animations.animation_finished
		player.current_state = "falling"
		player.animation_handler()



#Makes the player be able to move whilst jumping as well as turning the 
#hitbox and sprite.
func physics_update(delta: float) -> void:
	if player.force_growing == true:
		finished.emit(GROWING)
	if player.force_stand_still == true:
		finished.emit(STANDING)
	if Input.is_action_pressed("jump"):
		jump_time += delta
		if jump_time < player.max_jump_time:
			player.velocity.y += player.jump_hold_force *0.7* delta
		elif jump_time > player.max_jump_time:
			finished.emit(FALLING) 

	if Input.is_action_just_released("jump"):
		finished.emit(FALLING)
	var input_direction_x := Input.get_axis("move_left","move_right")
	if input_direction_x > 0:
		player.last_direction = 1
	elif input_direction_x < 0:
		player.last_direction = -1
	player.velocity.x = player.speed * input_direction_x

	if input_direction_x < 0:
		player.animations.flip_h = true
	if input_direction_x > 0:
		player.animations.flip_h = false
	player.move_and_slide()
	
			
	#Sets which states the player can enter from this state.
	if player.velocity.y >= 0:
		player.velocity.y += player.gravity * delta
		finished.emit(FALLING)
	elif player.is_climbing == true and jump_time > 0.2:
		finished.emit(CLIMBING)
	elif player.can_grapple == true and Input.is_action_just_pressed("grapple") and player.growth_state > 1:
		finished.emit(GRAPPLING)
	elif player.can_swing == true and Input.is_action_just_pressed("grapple") and player.growth_state > 1:
		finished.emit(SWINGING)
	elif Input.is_action_just_pressed("propellor") and player.can_propellor == true and !last_state.name == "Propelloring" and player.growth_state > 2:
		finished.emit(PROPELLORING)
	elif player.is_bouncing == true:
		finished.emit(BOUNCING)
