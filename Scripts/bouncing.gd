extends PlayerState

@export var particle_path: NodePath
@onready var bounce_sound = $"../../bouncing"

func enter(_previous_state_path: String, _data := {}) -> void:
	player.gravity = 1000
	player.velocity.y = -0.999*player.max_player_y_velocity
	bounce_sound.volume_db = 3.4
	bounce_sound.play()
	if player.growth_state == 1:
		player.animations.play("jumpingup1")
	elif player.growth_state == 2:
		player.animations.play("jumpingup2")
	elif player.growth_state == 3:
		player.animations.play("jumpingup3")
	await player.animations.animation_finished
	
func physics_update(_delta: float) -> void:
	if player.growth_state == 1:
		player.animations.play("falling1")
	elif player.growth_state == 2:
		player.animations.play("falling2")
	elif player.growth_state == 3:
		player.animations.play("falling3")
	player.is_bouncing = false
	player.move_and_slide()
	#Sets the states the player can switch too from this state
	if not player.is_on_floor():
		player.gravity = 3500
		finished.emit(FALLING)
	#elif Input.is_action_just_pressed("jump") and player.is_on_floor():
		#player.gravity = 3500
		#finished.emit(JUMPING)
	elif Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"):
		player.gravity = 3500
		finished.emit(RUNNING)
	elif player.can_grapple == true and Input.is_action_just_pressed("grapple") and player.growth_state > 1:
		player.gravity = 3500
		finished.emit(GRAPPLING)
	elif player.can_propellor == true and Input.is_action_just_pressed("propellor") and player.growth_state > 2:
		player.gravity = 3500
		finished.emit(PROPELLORING)
		
