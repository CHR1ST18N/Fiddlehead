extends CharacterBody2D

# --- Nodes ---
@onready var dash_timer: Timer = $Dashtimer
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

# --- Tuning ---
@export var patrol_speed: float = 120.0
@export var dash_speed: float = 520.0
@export var prepare_time: float = 0.6
@export var recover_time: float = 2.0
@export var gravity: float = 1400.0
@onready var walk : AudioStreamPlayer2D = $"walk"
@onready var alert : AudioStreamPlayer2D = $"alert"
@onready var grunt : AudioStreamPlayer2D = $"grunt"
@onready var crash : AudioStreamPlayer2D = $"crash"

var rhino_walk : Array[AudioStream] = []
var rhino_alert : Array[AudioStream] = []

var alert_index:= 0
var index:= 0
var rhino_walk_sound_bool:= true
var move: int  = 40
# --- FSM ---
const PATROL := 0
const PREPARE := 1
const DASH := 2
const RECOVER := 3

var state: int = PATROL
var dir: int = -1

# --- Zone / target ---
var attack_area: AttackArea = null
var area_rect: Rect2

var player: CharacterBody2D = null
var player_in_zone: bool = false
var scene_number : int = 0
var level_map := {
	"Level_1": 1,
	"Level_2": 2,
	"Level_3": 3,
	"Level_4": 4,
	"LevelFuckAround": 4,
	"Falling_sequence": 0
}

func get_current_level_number() -> void:
	var scene_name = get_tree().current_scene.name
	scene_number = level_map.get(scene_name,-1)



func _ready() -> void:


	
	get_current_level_number()
	rhino_walk = [
		preload("res://Music/Enemies/Rhino/rhino_walk1.wav"),
		preload("res://Music/Enemies/Rhino/rhino_walk2.wav"),
	]
	rhino_alert = [
		preload("res://Music/Enemies/Rhino/rhino_alert1.wav"),
		preload("res://Music/Enemies/Rhino/rhino_alert2.wav"),
	]
	dash_timer.timeout.connect(_on_timer_timeout)

# ========== Called by AttackArea ==========
func set_attack_area(a: AttackArea) -> void:
	attack_area = a
	area_rect = a.get_world_rect()

func clear_attack_area(a: AttackArea) -> void:
	if attack_area == a:
		attack_area = null
		_drop_target()
		_change_state(PATROL)

func on_player_entered_attack_area(p: Node) -> void:
	if attack_area == null:
		return
	if not (p is CharacterBody2D):
		return
	if not p.is_in_group("Player"):
		return

	player = p as CharacterBody2D
	player_in_zone = true

	if state == PATROL:
		alert.stream = rhino_alert[alert_index]
		alert.play()
		alert_index += 1
		if alert_index == rhino_alert.size():
			alert_index = 0
		_change_state(PREPARE, prepare_time)
	elif state == RECOVER:
		_change_state(PREPARE, prepare_time)

func on_player_left_attack_area(p: Node) -> void:
	if p == player:
		_drop_target()
		if state == PREPARE:
			_change_state(PATROL)

func _physics_process(delta: float) -> void:
	if dir > 0:
		anim.flip_h = true
	else:
		anim.flip_h = false
	if attack_area == null:
		velocity.x = 0.0
		_apply_gravity(delta)
		move_and_slide()
		if scene_number == 3:
			anim.play("stun_level_3")
		elif scene_number == 4:
			anim.play("stun_level_4")
		return

	area_rect = attack_area.get_world_rect()


	if state == PREPARE and player != null and player_in_zone:
		var s := signi(player.global_position.x - global_position.x)
		if s != 0:
			dir = s

	_apply_gravity(delta)

	match state:
		PATROL:
			if scene_number == 3:
				anim.play("walk_level_3")
			elif scene_number == 4:
				anim.play("walk_level_4")
			velocity.x = dir * patrol_speed
			if rhino_walk_sound_bool:
				walk.stream = rhino_walk[index]
				walk.play()
				index += 1
				if index == rhino_walk.size():
					index = 0
				rhino_walk_sound_bool = false
				start_run_sound_cooldown()

		PREPARE:
			if scene_number == 3:
				anim.play("aware_level_3")
			elif scene_number == 4:
				anim.play("aware_level_4")
			velocity.x = 0.0

		DASH:
			if scene_number == 3:
				anim.play("charging_level_3")
			elif scene_number == 4:
				anim.play("charging_level_4")
			velocity.x = dir * dash_speed
			if rhino_walk_sound_bool:
				walk.stream = rhino_walk[index]
				walk.play()
				index += 1
				if index == rhino_walk.size():
					index = 0
				rhino_walk_sound_bool = false
				start_run_sound_cooldown()

		RECOVER:
			if scene_number == 3:
				anim.play("stun_level_3")
			elif scene_number == 4:
				anim.play("stun_level_4")
			velocity.x = 0.0

	move_and_slide()

	_enforce_attack_area_bounds()
	if state == PATROL and is_on_wall():
		dir *= -1
		
	elif state == DASH and is_on_wall():
		dir *= -1
		crash.pitch_scale = randf_range(0.97, 1.03)
		crash.play()
		_big_hit_shake()
		_change_state(RECOVER, recover_time)

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

func start_run_sound_cooldown() -> void:
	var second_timer
	match state:
		PATROL:
			second_timer = 0.57
		DASH:
			second_timer = 0.3
			
	await get_tree().create_timer(second_timer).timeout
	rhino_walk_sound_bool = true
	
func _enforce_attack_area_bounds() -> void:
	var left_x := area_rect.position.x
	var right_x := area_rect.position.x + area_rect.size.x

	if global_position.x < left_x:
		global_position.x = left_x
		dir = 1
	elif global_position.x > right_x:
		global_position.x = right_x
		dir = -1

	if state == PATROL:
		if (dir < 0 and global_position.x <= left_x + 1.0) or (dir > 0 and global_position.x >= right_x - 1.0):
			dir *= -1

func _drop_target() -> void:
	player = null
	player_in_zone = false

func _change_state(next: int, timer_sec: float = 0.0) -> void:
	state = next
	dash_timer.stop()
	if timer_sec > 0.0:
		dash_timer.start(timer_sec)

func _on_timer_timeout() -> void:
	match state:
		PREPARE:
			_change_state(DASH)
		RECOVER:
			if player != null and player_in_zone:
				_change_state(PREPARE, prepare_time)
			else:
				_change_state(PATROL)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.respawn()
		
func _big_hit_shake() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(1)
