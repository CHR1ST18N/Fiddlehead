extends PlayerState
#certain variables needed for the propellor ability
var propellor_time: float = 0
var player_position_x_start: float
var phase: String
var dash_sounds = []
@onready var sound_playing : AudioStreamPlayer = $"../../dashing"
var can_play_dash_sound = true
var can_play_woosh_sound = true
#Resets the propellor time from last propellor, sets the velocity of the 
#player to 0 to make them hover in the air. Plays the right animation.
#Remembers the players start position to make sure the player doesn't 
#fly to far. Sets the phase back to windup from last propellor.
#Checks the direction the player wants to propellor in.
func enter(_previous_state_path: String, _data := {}) -> void:
	player.current_state = "dash"
	player.animation_handler()
	player.propellor_count = 1
	dash_sounds = [preload("res://Music/PlayerSounds/abilities/dash/player_dash_charge.wav"),
	preload("res://Music/PlayerSounds/abilities/dash/player_dash_launch.wav")]
	player.can_propellor = true
	propellor_time = 0
	player.velocity = Vector2.ZERO
	
	player_position_x_start = player.position.x
	phase = "windup"
	can_play_dash_sound = true
	can_play_woosh_sound = true

#If the player forgot to put in a direction the state is switched to the 
#falling state.
func physics_update(delta: float) -> void:
	#Makes a timer for the propellor duration.
	propellor_time += delta
	
	#Holds the player in the air for the windup
	if phase == "windup":
		if player.last_direction <0:
			player.velocity.x = 0
		elif player.last_direction >0:
			player.velocity.x = 0
		player.velocity.y = 0
		player.move_and_slide()
		if can_play_dash_sound == true:
			sound_playing.stream = dash_sounds[0]
			sound_playing.volume_db= -1
			sound_playing.play()
			can_play_dash_sound = false
			await sound_playing.finished
		if propellor_time >= player.propellor_windup:
			phase = "dash"


	elif phase == "dash":
		if can_play_woosh_sound == true:
			sound_playing.stream = dash_sounds[1]
			sound_playing.volume_db= -6
			sound_playing.play()
			can_play_woosh_sound = false
		if player.can_propellor == true:
			if player.last_direction > 0:
				player.velocity.x = player.propellor_speed
			elif player.last_direction < 0:
				player.velocity.x = -player.propellor_speed
			player.velocity.y = 0
			player.move_and_slide()
			
			if propellor_time >= player.propellor_duration or abs(player_position_x_start - player.global_position.x) > 380:
				player.velocity.x = 0
				finished.emit(FALLING)
				
		#If the player hits something the can_proppelor gets set to false
		#and the player switches to the falling state.
		else:
			player.velocity.x = 0
			finished.emit(FALLING)
