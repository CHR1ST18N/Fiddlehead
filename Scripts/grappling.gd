extends PlayerState
#sets a variable to know the x coordinate difference between the player
#and the grapplepoint to make sure the player doesn't get stuck under the 
#block
var first_time = true
var x_diff
var angle=0
var HEAD_OFFSET := Vector2(-15, -70)
var collided = false
@onready var line:= $Line2D
@onready var grapple_sound := $"../../vine_grap"
#sets the x_diff variable on entering and play the right animation
func enter(_previous_state_path: String, _data := {}) -> void:
	first_time = true
	collided = false
	player.current_state = "grapple"
	player.animation_handler()
	player.ray.enabled = true
	player.ray.force_raycast_update()
	angle = atan2(player.position.x-player.grapple_target.x, player.position.y-player.grapple_target.y)
	if player.growth_state == 2:
		if player.last_direction > 0:
			HEAD_OFFSET = Vector2(0, 0)
		elif player.last_direction < 0:
			HEAD_OFFSET = Vector2(-15, 0)
	elif player.growth_state == 3:
		if player.last_direction > 0:
			HEAD_OFFSET = Vector2(0, -25)
		elif player.last_direction < 0:
			HEAD_OFFSET = Vector2(-15, -25)
	x_diff = abs(player.grapple_target.x - player.global_position.x)
	grapple_sound.play()
	
	
	
func physics_update(_delta: float) -> void:
	#if the player cannot grapple they can switch to these states.
	if not player.can_grapple or player.is_respawning:
		if not player.is_on_floor():
			finished.emit(FALLING)
		elif Input.is_action_just_pressed("jump") and player.is_on_floor():
			finished.emit(JUMPING)
		elif Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"):
			finished.emit(RUNNING)
		elif player.is_climbing == true:
			finished.emit(CLIMBING)

	
	#chooses the grapple target and checks if they can actually grapple there
	#or if there is geometry in the way so they can't grapple.
	player.ray.position = Vector2.ZERO
	player.ray.target_position = (player.grapple_target - player.global_position)
	#if there is no collision and the player can grapple these commands make 
	#the player grapple. It also checks if the player is far enough away in
	#the x direction and if the player is far away enough from the grapple
	#point in general.
	if first_time == true:
		player.ray.position = Vector2.ZERO
		player.ray.target_position = (player.grapple_target - player.global_position)
		first_time = false
		return
	if player.ray.is_colliding():
		collided = true

	
	if collided == false:
		var direction = player.grapple_target - player.global_position
		if direction.length() > 20:
			player.playerhitbox.scale = Vector2(0.1,0.1)
			var head_pos = player.global_position + HEAD_OFFSET
			if sqrt((head_pos.x-player.grapple_target.x)**2+(head_pos.y-player.grapple_target.y)**2) < 2000:
				line.points = [head_pos, player.grapple_target]
				player.velocity = direction.normalized() * player.grapple_speed
			if player.velocity.x < 0:
				player.animations.flip_h = true
				player.playerhitbox.position.x =0
			if player.velocity.x > 0:
				player.animations.flip_h = false
			player.move_and_slide()
		
		#These are the states the player can switch to after grappling
		else:
			player.playerhitbox.scale = Vector2(1,1)
			line.points = [Vector2(0,0), Vector2(0,0)]
			if not player.is_on_floor():
				finished.emit(FALLING)
			elif Input.is_action_just_pressed("jump") and player.is_on_floor():
				finished.emit(JUMPING)
			elif Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"):
				finished.emit(RUNNING)
			elif player.is_climbing == true:
				finished.emit(CLIMBING)
	
	#If the ray collides these commands are called and the player returns to 
	#the idle state.
	else:
		player.playerhitbox.scale = Vector2(1,1)
		finished.emit(IDLE)
