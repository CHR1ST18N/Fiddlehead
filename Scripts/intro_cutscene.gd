extends Node2D

var hasnt_set_yet = true
var next_scene = "res://Scenes/Levels/loading_screen.tscn"
@onready var video : VideoStreamPlayer= $VideoStreamPlayer


@onready var black_out : ShaderMaterial = $Death.material
@onready var black_scene : ShaderMaterial = $ColorRect.material

var timer = 0
var value = 0
var transitioning = false

@onready var skip_label = $Label

var hold_time := 1.5
var hold_progress := 0.0
var holding := false
var pressed_this_frame := false


func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	video.paused = true
	set_process_input(true)

func _physics_process(delta: float) -> void:
	if holding:
		hold_progress += delta

		if hold_progress >= hold_time:
			go_to_next_level()
	else:
		hold_progress = 0.0

	
	

	if timer < 1:
		timer += delta
		black_scene.set("shader_parameter/fade", 1 - timer)
		video.paused = false
		

		

	if transitioning:
		if value < 1:
			value += delta
			black_out.set("shader_parameter/fade", value)
		else:
			go_to_next_level()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		pressed_this_frame = true
		holding = true
		hold_progress = 0.0
		skip_label.visible = true

	if event.is_action_released("jump"):
		holding = false
		skip_label.visible = false

func go_to_next_level():
	var loading_screen = load("res://Scenes/Levels/loading_screen.tscn").instantiate()
	loading_screen.next_scene_path = "res://Scenes/Levels/Falling_sequence.tscn"
	get_tree().root.add_child(loading_screen)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = loading_screen


func _on_video_stream_player_finished() -> void:
	transitioning = true
