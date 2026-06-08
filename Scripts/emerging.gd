extends PlayerState
var start_pos : Vector2

var timer = 0
# Called when the node enters the scene tree for the first time.
func enter(_previous_state_path: String, _data := {}) -> void:
	var last_state = get_previous_state()
	if last_state.name == "Falling":
		player.global_position.y += 0
	else:
		player.global_position.y += 75
	start_pos = player.global_position
	player.z_index = -1
	player.collision_layer = 0
	player.collision_mask = 0
	timer = 0
	if player.growth_state > 0:
		player.current_state = "climbingbackwards"
		player.animation_handler()
		
func physics_update(delta: float) -> void:
	timer += delta
	var delay = 1.0
	var rise_duration = 0.1
	var motion_duration = 0.85
	var amplitude = 250
	if timer > delay and timer <= delay + rise_duration:
		var progress = (timer-delay)/rise_duration
		if progress>=50:
			player.animations.material.set_shader_parameter("use_cut", true)
			player.animations.material.set_shader_parameter("cut_level", 0.562)
		var y_offset = lerp(0.0,150.0,progress)
		player.position = start_pos - Vector2(0,y_offset)
	elif timer > delay + rise_duration and timer <= delay + rise_duration + motion_duration and player.growth_state > 0:
		player.current_state = "falling"
		player.animation_handler()
		player.collision_layer = 1
		player.collision_mask = 2
		#if player.position.y - (start_pos.y -250) <= 10:
			#player.z_index = -1
		var progress = (timer - delay - rise_duration) / motion_duration
		var y_offset = amplitude * sin(progress * PI)
		var baseline = start_pos - Vector2(0, 150)
		player.position = baseline - Vector2(0, y_offset)
	elif timer > delay + motion_duration:
		player.position = start_pos - Vector2(0, 150)
		player.collision_layer = 1
		player.collision_mask = 2
		player.is_emerging = false
		player.animations.material.set_shader_parameter("use_cut", false)
		player.animations.material.set_shader_parameter("cut_level", 0)
		player.z_index = 1
		player.is_respawning = false
		finished.emit(FALLING)
	else:
		player.position = start_pos


		
	
	
