extends PlayerState
@export var particle_path: NodePath
@onready var walking_sounds : AudioStreamPlayer = $"../../walking"
var walking_sounds_level : Array[AudioStream] = []
var can_play_run_sound:= true
var index:= 0
var input_direction_x = 0
var sound_level_lowering = false
var idle_animation_start_timer = 0
#sets the right animation
func enter(_previous_state_path: String, _data :={}) -> void:
	player.current_state = "running"
	player.animation_handler()
	if player.scene_number == 1 or player.scene_number == 0 or player.scene_number == 3:
		walking_sounds_level = [
		preload("res://Music/PlayerSounds/walk/player_walk_stone1.wav"),
		preload("res://Music/PlayerSounds/walk/player_walk_stone2.wav"),
		preload("res://Music/PlayerSounds/walk/player_walk_stone3.wav"),
		preload("res://Music/PlayerSounds/walk/player_walk_stone4.wav")
		]
	if player.scene_number == 2 or player.scene_number == 4:
		walking_sounds_level = [
		preload("res://Music/PlayerSounds/walk/player_walk_graveldirt1.wav"),
		preload("res://Music/PlayerSounds/walk/player_walk_graveldirt2.wav"),
		preload("res://Music/PlayerSounds/walk/player_walk_graveldirt3.wav")
		]




#Makes the player run by getting the direction of the player through inputs.
#Also flips the player sprite and hitbox.
func physics_update(delta: float) -> void:
	if player.force_growing == true:
		player.animations.speed_scale = 1
		finished.emit(GROWING)
	if player.force_stand_still == true:
		player.animations.speed_scale = 1
		finished.emit(STANDING)
	if Input.is_action_pressed("move_left") and !Input.is_action_pressed("move_right"):
		idle_animation_start_timer = 0
		sound_level_lowering = false
		player.current_state = "running"
		player.animation_handler()
		input_direction_x = Input.get_axis("move_left","move_right")
	elif Input.is_action_pressed("move_right") and !Input.is_action_pressed("move_left"): 
		idle_animation_start_timer = 0
		sound_level_lowering = false
		player.current_state = "running"
		player.animation_handler()
		input_direction_x = Input.get_axis("move_left","move_right")
	else:
		idle_animation_start_timer += delta
		if idle_animation_start_timer > 0.1:
			sound_level_lowering = true
		player.current_state = "idle"
		player.animation_handler()
		input_direction_x = 0
	if input_direction_x > 0:
		player.last_direction = 1
	elif input_direction_x < 0:
		player.last_direction = -1
	player.velocity.x = player.speed * input_direction_x
	player.animations.speed_scale = lerp(0.5, 1.0, abs(input_direction_x))
	player.velocity.y = player.gravity * delta
	
	if input_direction_x < 0:
		player.animations.flip_h = true
		player.grapplehitbox.position.x = -600

	if input_direction_x > 0:
		player.animations.flip_h = false
		player.grapplehitbox.position.x = 0
		
	player.move_and_slide()
	if can_play_run_sound:
		if sound_level_lowering == false:
			walking_sounds.stream = walking_sounds_level[index]
			if player.scene_number == 2 or player.scene_number == 4:
				walking_sounds.volume_db = -12
			elif player.scene_number == 1:
				walking_sounds.volume_db = -2
			else:
				walking_sounds.volume_db = 0
			walking_sounds.play()
			index += 1
			if index == walking_sounds_level.size():
				index = 0
		can_play_run_sound = false
		start_run_sound_cooldown()

	#Sets which state the player can enter from the running state.
	if not player.is_on_floor():
		player.animations.speed_scale = 1
		finished.emit(FALLING)
	elif Input.is_action_just_pressed("jump") and player.scene_number >0:
		player.animations.speed_scale = 1
		finished.emit(JUMPING)
	elif !Input.is_action_pressed("move_left") and !Input.is_action_pressed("move_right"):
		player.animations.speed_scale = 1
		finished.emit(IDLE)
	elif player.can_grapple == true and Input.is_action_just_pressed("grapple") and player.scene_number > 1:
		player.animations.speed_scale = 1
		finished.emit(GRAPPLING)
	elif player.is_climbing == true:
		player.animations.speed_scale = 1
		finished.emit(CLIMBING)
		


func start_run_sound_cooldown() -> void:
	var second_timer = 0.26
	input_direction_x = Input.get_axis("move_left","move_right")
	var scaled_timer = second_timer / lerp(0.5, 1.0, abs(input_direction_x))
	await get_tree().create_timer(scaled_timer).timeout
	can_play_run_sound = true
	
