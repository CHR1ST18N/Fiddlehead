extends CharacterBody2D
class_name Player


#Dev option
@export var infinite_jump = false

#Every var for bouncing
var max_player_y_velocity = 0
var start_position = Vector2(0,0)
var is_bouncing := false
@export var bounce_speed := -800

#Every var for running:
@export var speed := 450
@export var gravity := 3500

#Every var for jumping
@export var jump_speed: float = -600
@export var jump_hold_force: float =  -300
@export var max_jump_time: float = 0.17

#Every var for grapple ability:
var active_grapple_points: Array[Vector2] = []
var can_grapple := false
var grapple_target: Vector2
var indicator_grapple := preload("res://Scenes/Shaders/Indicator_grapple.tscn")
var indicators := {}
@export var grapple_speed := 800
@export var x_grapple_min := 30
@onready var ray = $RayCast2D
@onready var grapplehitbox := $GrapplingCheck


#Every var for swinging ability
var active_swing_points: Array[Vector2] = []
var can_swing := false
var swing_target: Vector2
@export var swing_speed := 800
@onready var line2 := $StateMachine/Swinging/Line2D

#Every var for propellor ability:
var can_propellor := true
var propellor_count = 0
@export var propellor_duration := 2
@export var propellor_windup := 0.75
@export var propellor_speed := 2000

#Every var for idle
var fall_height = 0

#Every var for climbing ability
var is_climbing := false
var reached_climbing_top = false
var reached_climbing_low = false
var can_respawn = false
var climbing_sideways = true
var climbing_upwards = true
var climbing_backwards = true
@export var climbing_speed: = 350
@onready var line1 := $StateMachine/Grappling/Line2D

#Every var for emerging
var is_emerging = true

#Every var for growing
var growth_state_updated = false

#Every var for animations
@onready var animations: AnimatedSprite2D = $PlayerAnimations

#Player hitbox
@onready var playerhitbox: CollisionShape2D = $Hitbox

#General variables
var scene_number : int = 0
var last_direction = 1
var force_growing := false
var growth_state = 1
var force_stand_still = false
var particle_path: NodePath
@onready var particle : CPUParticles2D = $Splash
var checkpoint_tutorial_shown = false
var music_can_start = false
var level_map := {
	"Level_1": 1,
	"Level_2": 2,
	"Level_3": 3,
	"Level_4": 4,
	"LevelFuckAround": 4,
	"Falling_sequence": 0
}
@onready var damage_sound := $damage
@onready var subtitle_label: Label
@onready var subtitle_background: ColorRect
var is_respawning = false
var play_sound = false
var ambience_should_play = true

#Every var for narration
var narration_sounds = [
	#preload("res://Music/Narration/9d. climbing way up high.wav"),
	preload("res://Music/Narration/10. he approached the.wav"),
	preload("res://Music/Narration/11a. a small stem.wav")
]
var narration_index = 0
var narration_done = true
@onready var narration = $narration



#Ready and physics update functions
func _ready() -> void:
	var scene_name = get_tree().current_scene.name
	scene_number = level_map.get(scene_name,-1)
	get_current_level_number()
	if scene_number == 0 or scene_number == 1:
		is_emerging = false
	if scene_number == 1:
		subtitle_label = get_parent().get_node("CanvasLayer/Label")
		subtitle_background = get_parent().get_node("CanvasLayer/ColorRect")
		if growth_state_updated == false:
			growth_state = 1
	elif scene_number == 2:
		if growth_state_updated == false:
			growth_state = 2
	elif scene_number == 3 or scene_number == 4:
		if growth_state_updated == false:
			growth_state = 3
	if not narration.is_connected("finished", _on_narration_finished):
		narration.finished.connect(_on_narration_finished)
		
func _physics_process(_delta: float) -> void:
	if scene_number == 1:
		if growth_state == 2 and narration_done == true:
			if narration_index < 2:
				narration.stream = narration_sounds[narration_index]
				narration.play()
				subtitle_label.visible = true
				#subtitle_background.visible = true
				narration_index += 1
				narration_done = false

#Narration functions
func _on_narration_finished():
	if narration_index > 1:
		subtitle_label.visible = false
	narration_done = true

func get_current_level_number() -> void:
	var scene_name = get_tree().current_scene.name
	scene_number = level_map.get(scene_name,-1)

#Functions for grappling and swinging
func _on_grappling_check_area_entered(area: Area2D) -> void:
	if area.is_in_group("grapple_block"): 
		var target_pos = area.get_parent().global_position
		active_grapple_points.append(target_pos)
		_update_grapple_target()
		if active_grapple_points.size()==1:
			var indicator = indicator_grapple.instantiate()
			indicator.global_position = grapple_target + Vector2(-55,-55)
			get_tree().current_scene.add_child(indicator)
			indicators[area] = indicator
		else:
			var indicator = indicator_grapple.instantiate()
			indicator.global_position = active_grapple_points[1]  + Vector2(-55,-55)
			get_tree().current_scene.add_child(indicator)
			indicators[area] = indicator
	if area.is_in_group("swing_block"): 
		var target_pos = area.get_parent().global_position
		active_swing_points.append(target_pos)
		_update_swing_target()
		if active_swing_points.size()==1:
			var indicator = indicator_grapple.instantiate()
			indicator.global_position = swing_target+ Vector2(-55,-55)
			get_tree().current_scene.add_child(indicator)
			indicators[area] = indicator
		else:
			var indicator = indicator_grapple.instantiate()
			indicator.global_position = active_swing_points[1]  + Vector2(-55,-55)
			get_tree().current_scene.add_child(indicator)
			indicators[area] = indicator

func _on_grappling_check_area_exited(area: Area2D) -> void:
	if area.is_in_group("grapple_block"): 
		var target_pos = area.get_parent().global_position
		active_grapple_points.erase(target_pos)
		_update_grapple_target()
		if indicators.has(area):
			indicators[area].queue_free()
			indicators.erase(area)
	if area.is_in_group("swing_block"): 
		var target_pos = area.get_parent().global_position
		active_swing_points.erase(target_pos)
		_update_swing_target()
		if indicators.has(area):
			indicators[area].queue_free()
			indicators.erase(area)

func _update_grapple_target() -> void:
	if active_grapple_points.size() > 0:
		can_grapple = true
		grapple_target = active_grapple_points[0]
		var shortest = (grapple_target -global_position).length()
		for p in active_grapple_points:
			var distance_to_point = (p - global_position).length()
			if distance_to_point < shortest:
				shortest = distance_to_point
				grapple_target = p
	else:
		can_grapple = false
		grapple_target = Vector2.ZERO
			
func _update_swing_target() -> void:
	if active_swing_points.size() > 0:
		can_swing = true
		swing_target = active_swing_points[0]
		var shortest = (swing_target -global_position).length()
		for p in active_swing_points:
			var distance_to_point = (p - global_position).length()
			if distance_to_point < shortest:
				shortest = distance_to_point
				swing_target = p
	else:
		can_swing = false
		swing_target = Vector2.ZERO

#Functions for propelloring
func _on_propellor_check_body_entered(_body: Node2D) -> void:
	can_propellor = false
	
func _on_propellor_check_body_exited(_body: Node2D) -> void:
	can_propellor = true

func _on_bounce_check_body_entered(_body: Node2D) -> void:
	is_bouncing = true

#Functions for respawning
func respawn():
	is_respawning = true
	damage_sound.play()
	var respawn_pos = CheckpointManager.current_respawn_position
	is_emerging = true
	line1.points = [Vector2(0,0), Vector2(0,0)]
	line2.points = [Vector2(0,0), Vector2(0,0)]
	if respawn_pos != Vector2.ZERO:
		global_position = respawn_pos
	else:
		global_position = start_position
#Functions for evolving
func _on_waterdrop_check_area_entered(area: Area2D) -> void:
	_init_particle()
	particle.emitting = true
	if area.is_in_group("waterdrop"):
		area.get_parent().queue_free()
		force_growing = true
func _init_particle():
	if particle_path != NodePath("") and has_node(particle_path):
		particle = get_node(particle_path) as CPUParticles2D

#All functions and variables for climbing
func _on_climbing_check_body_entered(_body: Node2D) -> void:
	if _body.is_in_group("sidewaysclimbing"):
		climbing_upwards = false
		climbing_sideways = true
		climbing_backwards = false
	elif _body.is_in_group("upwardsclimbing"):
		climbing_upwards = true
		climbing_sideways = false
		climbing_backwards = false
	elif _body.is_in_group("backwardsclimbing"):
		climbing_upwards = false
		climbing_sideways = false
		climbing_backwards = true
	is_climbing = true

func _on_climbing_check_body_exited(_body: Node2D) -> void:
	is_climbing = false
	
func _on_climbing_top_body_exited(body: Node2D) -> void:
	if body.is_in_group("upwardsclimbing"):
		reached_climbing_top = true
	elif body.is_in_group("sidewaysclimbing"):
		reached_climbing_low = false
	elif body.is_in_group("backwardsclimbing"):
		reached_climbing_low = false
		reached_climbing_top = false
		
func _on_climbing_top_body_entered(body: Node2D) -> void:
	if body.is_in_group("upwardsclimbing"):
		reached_climbing_top = false
	elif body.is_in_group("sidewaysclimbing"):
		reached_climbing_low = false
	elif body.is_in_group("backwardsclimbing"):
		reached_climbing_low = false
		reached_climbing_top = false

func _on_climbing_low_body_exited(body: Node2D) -> void:
	if body.is_in_group("upwardsclimbing"):
		reached_climbing_low = true
	else:
		reached_climbing_low = false

func _on_climbing_low_body_entered(body: Node2D) -> void:
	if body.is_in_group("upwardsclimbing"):
		reached_climbing_low = false
	else: 
		reached_climbing_low = false

#Animations handler
var current_state = "idle"
func animation_handler():
	if current_state != "climbingsideways":
		if growth_state == 1:
			playerhitbox.position.y = 38
		elif growth_state == 2:
			playerhitbox.position.y = 46
		elif growth_state == 3:
			playerhitbox.position.y = 48
		animations.scale = Vector2(0.54,0.54)
		if current_state == "climbingbackwards":
			animations.scale = Vector2(0.45,0.45)
		if current_state == "falling_scene":
			playerhitbox.position.y = 0
		if growth_state == 0:
			scale = Vector2(1.08,1.08)
		elif growth_state == 1:
			animations.position.y = -15
			scale = Vector2(0.72,0.72)
		elif growth_state == 2:
			animations.position.y = 0
			scale = Vector2(0.702,0.702)
		elif growth_state == 3:
			animations.position.y = 2
			scale = Vector2(0.612,0.612)

	else:
		if growth_state == 1:
			playerhitbox.position.y = 38
		elif growth_state == 2:
			playerhitbox.position.y = 46
		if growth_state == 1:
			animations.scale = Vector2(0.36,0.36)
		elif growth_state == 2:
			animations.scale = Vector2(0.36,0.36)
		elif growth_state == 3:
			animations.scale = Vector2(0.567,0.567)

	
	
	var animation_name = current_state + str(growth_state)
	animations.play(animation_name)
		
