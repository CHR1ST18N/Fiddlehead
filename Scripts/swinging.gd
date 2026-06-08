extends PlayerState
@onready var line: Line2D = $Line2D 
@onready var grapple_sound := $"../../vine_grap"
@onready var swing_forward := $"../../swing_forward"
@onready var swing_backward := $"../../swing_backward"
var anchor
var angular_velocity = 0
var angle = 0.5
var radius = 0 
var swinging = false
var max_angular_velocity = 1.5
var HEAD_OFFSET := Vector2(-2, -44) # tweak this


# Called when the node enters the scene tree for the first time.
func enter(_previous_state_path: String, _data := {}) -> void:
	line.points = [Vector2(0,0),Vector2(0,0)]
	player.current_state = "swing"
	player.animation_handler()
	anchor = player.swing_target
	radius = (anchor - player.position).length()
	angle = atan2(player.position.x-anchor.x, player.position.y-anchor.y)
	angular_velocity = 1.5
	grapple_sound.play()
	
	
func _process(_delta):
	if !swinging:
		line.visible = false

	else:
		line.visible = true
		if player.last_direction > 0:
			if player.growth_state == 2:
				HEAD_OFFSET = Vector2(-5, -32)
			else:
				HEAD_OFFSET = Vector2(-3,-44)
		elif player.last_direction <0: 
			if player.growth_state == 2:
				HEAD_OFFSET = Vector2(-15, -32)
			else:
				HEAD_OFFSET = Vector2(-13,-44)
		var head_pos = player.global_position + HEAD_OFFSET.rotated(player.rotation)
		line.points = [head_pos, anchor]
func physics_update(delta: float) -> void:
	if player.is_respawning:
		swinging = false
		angular_velocity = 0
		angle = 0
		line.points = [Vector2.ZERO, Vector2.ZERO]
		player.rotation = 0
		finished.emit(FALLING)
		return
	if Input.is_action_pressed("grapple"):
		swinging = true
		player.rotation = -angle
		if Input.is_action_just_pressed("jump"):
			line.points = [Vector2(0,0),Vector2(0,0)]
			player.rotation = 0
			swinging = false
			finished.emit(JUMPING)
			return
			

	else:
		line.points=[Vector2(0,0),Vector2(0,0)]
		swinging = false
	if swinging == true and player.is_respawning == false:

		var angular_accel = -(player.gravity / radius) * sin(angle)
		angular_velocity += angular_accel *delta
		angle += angular_velocity *delta
		
		var offset = Vector2(
			radius * sin(angle),
			radius * cos(angle)
		)
		player.position = anchor + offset
		if abs(angular_velocity) < max_angular_velocity and player.position.y > anchor.y:
			if Input.is_action_just_pressed("move_right"):
				angular_velocity += 0.5
			if Input.is_action_just_pressed("move_left"):
				angular_velocity -= 0.5
		if player.position.y < anchor.y+10 and angular_accel >0:
			angular_accel -= -10
		if player.velocity.x < 0.05 and player.velocity.x > 0:
			swing_forward.play()
		elif player.velocity.x > -0.05 and player.velocity.x < 0:
			swing_backward.play()
			

	if not swinging:
		player.rotation = 0
		player.playerhitbox.scale= Vector2(1.0,1.0)
		if not player.is_on_floor():
			finished.emit(FALLING)
		elif Input.is_action_just_pressed("jump"):
			finished.emit(JUMPING)
		elif Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"):
			finished.emit(RUNNING)
		elif player.is_climbing == true:
			finished.emit(CLIMBING)
