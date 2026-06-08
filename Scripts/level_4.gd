extends Node2D
@onready var level_4_music := $music_and_effects/Music
@onready var level_4_ambience := $music_and_effects/Ambience
@onready var camera := $Camera2D
var button_held_time : float = 0
var can_play_droplets = true

var timer = 0
@onready var black_scene : ShaderMaterial = $ColorRect.material
@onready var black_out : ShaderMaterial= $Death.material
var value = 0
var transitioning = false
var timer_reset = false
var can_press_reset = 0
var got_the_position = false
var start_pos: Vector2
var should_play = true
@onready var player = $Player
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	CheckpointManager.current_respawn_position = Vector2(966, 10661)
	pass
	
		
var is_respawning = false
func _on_tween_finished():
	is_respawning = false
func _process(delta: float) -> void:
	can_press_reset += delta
	if timer < 1:
		timer+= delta
		black_scene.set("shader_parameter/fade", 1-timer)

	if transitioning == true:
		if value< 1:
			value += delta
			black_out.set("shader_parameter/fade", value)
		elif value >= 1:
			go_to_next_level()
	if Input.is_action_pressed("Reset") and can_press_reset > 0.6 and player.can_respawn == true:
		if $Player.is_on_floor():
			is_respawning = true
		if is_respawning == true:
			if $Player.growth_state == 1:
				$Player.animations.play("climbingbackwards1")
			elif $Player.growth_state == 2:
				$Player.animations.play("climbingbackwards2")
			elif $Player.growth_state == 3:
				$Player.animations.play("climbingbackwards3")
			if timer_reset == false:
				timer = 0
				timer_reset = true
			timer += delta
			black_scene.set("shader_parameter/fade", timer/0.9)
			$Player.z_index = -1
			if got_the_position == false:
				start_pos = Vector2($Player.global_position.x,$Player.global_position.y)
				got_the_position = true
			button_held_time += delta
			$Player.collision_mask = 0
			$Player.collision_layer = 0
			if button_held_time > 1:
				$Player.collision_mask = 2
				$Player.collision_layer = 1
				$Player.respawn()
			else:
				$Player.position.y = start_pos.y + 100 * button_held_time/1
			
	elif Input.is_action_just_released("Reset") and button_held_time < 1 and player.can_respawn == true:
		if is_respawning == true:
			can_press_reset = 0
			got_the_position = false
			timer_reset = false
			button_held_time = 0
			$Player.z_index = 10
			$Player.collision_mask = 2
			$Player.collision_layer = 1
			$Player.position.y = start_pos.y
			
			var tween := create_tween()
			tween.tween_property(
				black_scene,
				"shader_parameter/fade",
				0.0,
				0.5
				)
			tween.finished.connect(_on_tween_finished)
		
	elif Input.is_action_just_released("Reset") and button_held_time > 1 and player.can_respawn == true:
		if is_respawning == true:
			if $Player.growth_state == 1:
				$Player.animations.play("idle1")
			elif $Player.growth_state == 2:
				$Player.animations.play("idle2")
			elif $Player.growth_state == 3:
				$Player.animations.play("idle3")
			can_press_reset = 0
			timer_reset = false
			got_the_position = false
			button_held_time = 0
			var tween := create_tween()
			
			tween.tween_property(
				black_scene,
				"shader_parameter/fade",
				0.0,
				0.5
				)
			tween.finished.connect(_on_tween_finished)

	
	
		
	if !level_4_music.is_playing() and should_play == true:
		level_4_music.play()


func go_to_next_level():
	var loading_screen = load("res://Scenes/Levels/loading_screen.tscn").instantiate()
	loading_screen.next_scene_path = "res://Scenes/Levels/outro_cutscene.tscn"
	get_tree().root.add_child(loading_screen)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = loading_screen


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.force_stand_still = true
		var cam := get_viewport().get_camera_2d()
		if cam and cam.has_method("add_trauma"):
			cam.add_trauma(15)
		await get_tree().create_timer(2).timeout
		if cam and cam.has_method("add_trauma"):
			cam.add_trauma(20)
		await get_tree().create_timer(3).timeout
		if cam and cam.has_method("add_trauma"):
			cam.add_trauma(30)
		await get_tree().create_timer(2).timeout
		transitioning = true
