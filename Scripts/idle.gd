extends PlayerState
var animation_done = false
var cutscene_time = 100
var cutscene_duration = 1
var bounce_count = 2
var start_pos: Vector2
var x_offset = 0
var y_offset = 0
var looked_up = false
var looked_down = false
var last_state = null
@onready var landing_sounds : Array[AudioStream] = []

@onready var current_landing_sound : AudioStreamPlayer = $"../../landing"
#Sets the right animations and puts the player to a stop.
func enter(_previous_state_path: String, _data := {}) -> void:
	if player.growth_state > 0:
		player.current_state = "idle"
		player.animation_handler()
	landing_sounds = [
		preload("res://Music/PlayerSounds/land/player_land_gravel.wav"),
		preload("res://Music/PlayerSounds/land/player_land_stone_final.wav")
		]
	last_state = get_previous_state()
	if player.scene_number == 0 and animation_done == false:
		if last_state != null and last_state.name == "Falling" and animation_done == false:
			start_pos = player.position
			cutscene_time = 0
		
	if last_state != null and last_state.name == "Falling" and player.fall_height > 100:
		if player.scene_number == 1 or player.scene_number == 3 or player.scene_number == 4:
			current_landing_sound.stream = landing_sounds[1]
		else:
			current_landing_sound.stream = landing_sounds[0]
		current_landing_sound.volume_db = remap(float(player.fall_height), 100, 900.0, -10, 5.0)
		current_landing_sound.play()

	player.velocity.x = 0.0

	



func physics_update(delta: float) -> void:

	if player.force_growing == true:
		finished.emit(GROWING)
	if player.is_emerging == true:
		finished.emit(EMERGING)
	if player.force_stand_still == true:
		finished.emit(STANDING)
		
	if last_state != null and last_state.name == "Falling" and player.scene_number == 0 and not animation_done:
		cutscene_time += delta
		
		if not animation_done and cutscene_time <= cutscene_duration+delta:
			player.growth_state = 1
			player.current_state = "idle"
			player.animation_handler()
			x_offset = 400.0/cutscene_duration*cutscene_time
			var progress = cutscene_time/cutscene_duration
			var amplitude = lerp(250, 25, progress)
			var frequency = bounce_count  * PI / cutscene_duration
			y_offset = -abs(amplitude * sin(cutscene_time * frequency))
			player.position = start_pos - Vector2(x_offset,-y_offset)
			player.rotation_degrees = -progress * bounce_count * 360
		elif animation_done == false and cutscene_time > cutscene_duration:
			
			animation_done = true
			player.position = start_pos - Vector2(x_offset,0)
			
			


	else:
		if Input.is_action_pressed("look_down") and looked_down == false:
			player.current_state = "lookingdown"
			player.animation_handler()
			looked_down = true

		elif Input.is_action_pressed("look_up") and looked_up == false:
			player.current_state = "lookingup"
			player.animation_handler()
			looked_up = true
		#
		elif Input.is_action_just_released("look_up"):
			looked_up = false
#
		elif Input.is_action_just_released("look_down"):
			looked_down = false

		elif not Input.is_action_pressed("look_down") and not Input.is_action_pressed("look_up"):
			if player.growth_state > 0:
				player.current_state = "idle"
				player.animation_handler()

		player.velocity.y += player.gravity * delta
		player.move_and_slide()
			#Sets the states the player can switch too from this state
		if not player.is_on_floor():
			finished.emit(FALLING)
		if Input.is_action_just_pressed("jump") and player.is_on_floor() and player.scene_number >0:
			finished.emit(JUMPING)
		elif Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"):
			finished.emit(RUNNING)
		elif player.can_grapple == true and Input.is_action_just_pressed("grapple") and player.growth_state > 1:
			finished.emit(GRAPPLING)
		elif player.is_climbing == true:
			finished.emit(CLIMBING)
