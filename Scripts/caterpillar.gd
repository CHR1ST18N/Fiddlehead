extends CharacterBody2D

@export var work_area_path: NodePath

@onready var pivot: Node2D = $Pivot
@onready var attack_timer: Timer = $AttackTimer
@onready var ray: RayCast2D = $RayCast2D
@onready var col_top: CollisionShape2D = $Pivot/ColTop
@onready var col_top_kill: CollisionShape2D = $Pivot/Area2D/CollisionShape2D2
@onready var anim: AnimatedSprite2D = $Pivot/AnimatedSprite2D
@onready var move_sound: AudioStreamPlayer2D = $move
@onready var pound_sound: AudioStreamPlayer2D = $pound
@onready var attack_trigger: Area2D = $Pivot/AttackArea

@export var patrol_speed: float = 100.0
@export var chase_speed: float = 140.0
@export var gravity: float = 1400.0

@export var prepare_time: float = 0.9
@export var lie_time: float = 3.0
@export var ray_move: float = 124.0

@export var stand_position: Vector2 = Vector2(100, -86)
@export var stand_rotation_deg: float = 0.0
@export var slam_position: Vector2 = Vector2(186, 0)
@export var slam_rotation_deg: float = 90.0

const STATE_PATROL := 0
const STATE_CHASE := 1
const STATE_PREPARE := 2
const STATE_LIE := 3

var state := STATE_PATROL
var dir := -1

var work_area: AttackArea_caterpillar = null
var area_rect: Rect2

var player: CharacterBody2D = null
var player_in_zone := false
var player_in_attack := false

func _ready() -> void:
	attack_timer.timeout.connect(_on_attack_timer_timeout)

	attack_trigger.body_entered.connect(_on_attack_trigger_body_entered)

	player = get_tree().get_first_node_in_group("Player") as CharacterBody2D

	_set_pose_stand()
	_apply_facing(dir)

	if work_area_path != NodePath():
		work_area = get_node_or_null(work_area_path) as AttackArea_caterpillar

	if work_area != null:
		work_area.body_entered.connect(_on_work_area_body_entered)
		work_area.body_exited.connect(_on_work_area_body_exited)
		area_rect = work_area.get_world_rect()

func _physics_process(delta: float) -> void:
	col_top_kill.position = col_top.position
	col_top_kill.rotation = col_top.rotation

	_apply_gravity(delta)

	if work_area != null:
		area_rect = work_area.get_world_rect()

	match state:
		STATE_PATROL:
			anim.play("walking")
			if not move_sound.is_playing():
				move_sound.play()
			velocity.x = dir * patrol_speed

			if work_area != null and player_in_zone:
				state = STATE_CHASE

		STATE_CHASE:
			if not move_sound.is_playing():
				move_sound.play()

			if not player_in_zone:
				_to_patrol()
			else:
				_face_player()
				velocity.x = dir * chase_speed

		STATE_PREPARE:
			move_sound.stop()
			velocity.x = 0.0


		STATE_LIE:
			move_sound.stop()
			velocity.x = 0.0

	move_and_slide()

	if work_area != null:
		_enforce_work_area_bounds()

	if state in [STATE_PATROL, STATE_CHASE]:
		_turn_on_wall_or_no_floor_ahead()

	_apply_facing(dir)

func _on_work_area_body_entered(body: Node) -> void:
	if body.is_in_group("Player"):
		player_in_zone = true
		if state == STATE_PATROL:
			state = STATE_CHASE

func _on_work_area_body_exited(body: Node) -> void:
	if body.is_in_group("Player"):
		player_in_zone = false

func _on_attack_trigger_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	player_in_attack = true
	if player_in_zone and state in [STATE_CHASE, STATE_PATROL]:
		_start_prepare()

func _start_prepare() -> void:
	_face_player()
	anim.play("charge_up")
	ray.position.x = ray_move * dir
	state = STATE_PREPARE
	attack_timer.stop()
	attack_timer.start(prepare_time)

func _on_attack_timer_timeout() -> void:
	match state:
		STATE_PREPARE:
			state = STATE_LIE
			_set_pose_slam()
			attack_timer.start(lie_time)
			

		STATE_LIE:
			_set_pose_stand()
			if player_in_zone:
				state = STATE_CHASE
			else:
				_to_patrol()

func _to_patrol() -> void:
	attack_timer.stop()
	state = STATE_PATROL
	_set_pose_stand()

func _face_player() -> void:
	if player == null or not player.is_inside_tree():
		return
	var s := signi(player.global_position.x - global_position.x)
	if s != 0:
		dir = s

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

func _enforce_work_area_bounds() -> void:
	var left_x := area_rect.position.x
	var right_x := area_rect.position.x + area_rect.size.x

	if global_position.x < left_x:
		global_position.x = left_x
		dir = 1
	elif global_position.x > right_x:
		global_position.x = right_x
		dir = -1

	if state == STATE_PATROL:
		if (dir < 0 and global_position.x <= left_x + 1.0) or (dir > 0 and global_position.x >= right_x - 1.0):
			dir = -dir

func _turn_on_wall_or_no_floor_ahead() -> void:
	if is_on_wall() or not ray.is_colliding():
		dir = -dir
		ray.position.x = ray_move * dir

func _apply_facing(new_dir: int) -> void:
	if new_dir == 0:
		return
	dir = new_dir
	pivot.scale.x = dir

func _set_pose_stand() -> void:
	anim.play("going_back_up")
	col_top.position = stand_position
	col_top.rotation_degrees = stand_rotation_deg

func _set_pose_slam() -> void:
	if !pound_sound.is_playing():
		pound_sound.play()
	anim.play("slam_down")
	await anim.animation_finished
	
	
	col_top.position = slam_position
	col_top.rotation_degrees = slam_rotation_deg
	anim.play("slam_down_wait")
	

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.respawn()
