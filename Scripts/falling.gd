extends PlayerState

@onready var cry1: CPUParticles2D = $"../../CPUParticles2D"
@onready var cry2: CPUParticles2D = $"../../CPUParticles2D2"
@export var particle_path: NodePath
var coyote_jump_time = 0.1
var coyote_jump_timer = 10
var last_time_since_grapple = 0
var falling_done = 0
var last_state = null
var start_height = 0
var stop_height = 0 

#Sets the right animation to play 
func enter(_previous_state_path: String, _data := {}) -> void:
	start_height = player.global_position.y
	if player.scene_number == 0 and falling_done == 0:
		cry1.emitting = true
		cry2.emitting = true
		player.current_state = "falling_scene"
		player.growth_state = 0
		player.animation_handler()
		player.velocity.y = 2000
		player.gravity = 0

	else:

		last_state = get_previous_state()
		if last_state.name == "Climbing":
			coyote_jump_time = 0.3
			coyote_jump_timer = 0
		elif last_state.name != "Jumping" and last_state.name != "Falling": 
			coyote_jump_time = 0.1
			coyote_jump_timer = 0
		if last_state.name == "Swinging" and player.is_respawning == false:
			player.velocity.y = -600
		player.max_player_y_velocity = 0
		player.current_state = "falling"
		player.animation_handler()


func physics_update(delta: float) -> void:
	if player.is_respawning == true:
		finished.emit(FALLING)
	stop_height = player.global_position.y
	if player.force_growing == true:
		player.propellor_count = 0
		finished.emit(GROWING)
	if player.is_emerging == true:
		finished.emit(EMERGING)
	if player.force_stand_still == true:
		player.propellor_count = 0
		finished.emit(STANDING)
	if player.scene_number == 0:
		if player.gravity < 100000:
			player.gravity = player.gravity+10
			player.velocity.y += player.gravity/100.0
		
		
		var input_direction_x := Input.get_axis("move_left", "move_right")
		player.move_and_slide()
		if player.is_on_floor():
			if is_equal_approx(input_direction_x, 0.0):
				player.max_player_y_velocity = 1000
				player.gravity = 3500
				
				falling_done = 1
				cry1.emitting =false
				cry2.emitting = false
				finished.emit(IDLE)
			else:
				player.gravity = 3500
				player.max_player_y_velocity = 1000
				finished.emit(RUNNING)
	else:
		#Gets the direction input and moves the player, also applies gravity.
		last_time_since_grapple += delta
		coyote_jump_timer += delta
		var input_direction_x := Input.get_axis("move_left", "move_right")
		if input_direction_x > 0:
			player.last_direction = 1
		elif input_direction_x < 0:
			player.last_direction = -1
		if last_state.name == "Swinging":
			if player.last_direction > 0:
				player.velocity.x = 400
			if player.last_direction < 0:
				player.velocity.x = -400
			
		else:
			player.velocity.x = player.speed * input_direction_x
		player.velocity.y += player.gravity * delta
		if player.velocity.y > player.max_player_y_velocity:
			player.max_player_y_velocity = player.velocity.y

		if input_direction_x < 0:
			player.animations.flip_h = true
			player.grapplehitbox.position.x = -600
		if input_direction_x > 0:
			player.animations.flip_h = false
			player.grapplehitbox.position.x = 0
			
		player.move_and_slide()

		if player.is_on_floor():
			player.propellor_count = 0
			player.max_player_y_velocity = 1000
			player.fall_height = abs(start_height-stop_height)
			finished.emit(IDLE)

		elif player.is_climbing == true:
			player.propellor_count = 0
			finished.emit(CLIMBING)
		elif player.can_grapple == true and Input.is_action_just_pressed("grapple") and player.growth_state > 1:
			player.propellor_count = 0
			finished.emit(GRAPPLING)
		elif player.can_swing == true and Input.is_action_just_pressed("grapple") and last_time_since_grapple > 0.2 and player.growth_state > 1:
			player.propellor_count = 0
			finished.emit(SWINGING)
		elif player.can_propellor == true and Input.is_action_just_pressed("propellor") and player.propellor_count == 0 and player.growth_state > 2:
			finished.emit(PROPELLORING)
		elif player.is_bouncing == true:
			player.propellor_count = 0
			finished.emit(BOUNCING)
		elif Input.is_action_just_pressed("jump") and coyote_jump_timer < coyote_jump_time and last_state.name != "Bouncing":
			player.propellor_count = 0
			coyote_jump_timer = 10
			finished.emit(JUMPING)
		elif Input.is_action_just_pressed("jump") and player.infinite_jump == true:
			finished.emit(JUMPING)
			
		
