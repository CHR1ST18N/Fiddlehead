extends Node2D
@onready var camera := $Camera2D
@onready var black_out : ShaderMaterial= $Death.material
@onready var black_scene : ShaderMaterial = $ColorRect.material
@onready var audio := $AudioStreamPlayer
@onready var screen_shake := $Screenshake
@onready var falling := $Falling
@onready var label := $Label
var ready_for_transition = false
var value = 0
var timer = 0
var sound_played = false
var should_play = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	falling.play()
	black_out.set("shader_parameter/fade", 0)
	if not audio.is_connected("finished", _on_audio_finished):
		audio.finished.connect(_on_audio_finished)


func _input(event):
	#if event.is_action_pressed("quit"):
		#get_tree().quit()
	if event.is_action_pressed("Reset"):
		get_tree().reload_current_scene()
		
func _process(delta: float) -> void:
	if $Player.velocity.y > 0:
		if !falling.is_playing() and should_play == true:
			falling.play(2.5)
	elif $Player.velocity.y < 0:
		should_play = false
	if timer < 1:
		timer+= delta
		black_scene.set("shader_parameter/fade", 1-timer)
	var player_x = $Player.position.x
	if int($Player.position.y) > 2400 and sound_played == false:
		audio.play()
		label.visible = true
		screen_shake.play()
		$PlayerCrack.play()
		sound_played = true
		
	if player_x > 1900:
	
		if value< 1:
			value += delta
			black_out.set("shader_parameter/fade", value)
		else:
			if ready_for_transition:
				go_to_next_level()

func _on_audio_finished():
	label.visible = false
	ready_for_transition = true
	
	
func go_to_next_level():
	var loading_screen = load("res://Scenes/Levels/loading_screen.tscn").instantiate()
	loading_screen.next_scene_path = "res://Scenes/Levels/level_1.tscn"
	get_tree().root.add_child(loading_screen)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = loading_screen
	
func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	falling.play()
