extends Control

var next_scene_path : String
var packed_scene : PackedScene
var timer  = 3
var loading_screen_sounds = []
var loading_screens = []
var current_loading_screen
@onready var loading_sounds = $loading_sounds
@onready var black_scene: ShaderMaterial = $ColorRect.material
@onready var leaf : Sprite2D = $Node2D/leaf
@onready var fiddle : Sprite2D = $Node2D/fiddle
@onready var total : Node2D = $Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	loading_screen_sounds = [
		preload("res://Music/Menu/loading_screen1.wav"),
		preload("res://Music/Menu/loading_screen2.wav"),
		preload("res://Music/Menu/loading_screen3.wav")
	]

	if next_scene_path == "res://Scenes/Levels/level_1.tscn":
		black_scene.set("shader_parameter/fade", 1)
		#loading_sounds.stream = loading_screen_sounds[0]
		
	elif next_scene_path == "res://Scenes/Levels/level_4":
		black_scene.set("shader_parameter/fade", 1)
		#loading_sounds.stream = loading_screen_sounds[2]
	elif next_scene_path == "res://Scenes/Levels/level_3":
		black_scene.set("shader_parameter/fade", 1)
		#loading_sounds.stream = loading_screen_sounds[2]
	elif next_scene_path == "res://Scenes/Levels/level_2":
		black_scene.set("shader_parameter/fade", 1)
		#loading_sounds.stream = loading_screen_sounds[2]
	else: 
		black_scene.set("shader_parameter/fade", 1)
		#loading_sounds.stream = loading_screen_sounds[1]
	ResourceLoader.load_threaded_request(next_scene_path)
	timer = 3
func _input(event):
	if event.is_action_pressed("quit"):
		get_tree().quit()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	fiddle.rotate(2*delta)
	timer += delta

	if timer > 3:
		loading_sounds.play()
		timer = 0

		#if !loading_sounds.is_playing():
		#loading_sounds.play()
	
	#if !loading_sounds.is_playing() and int(timer)%2 == 0 and loading_sounds.finished:
		#loading_sounds.play()


	var progress = []
	ResourceLoader.load_threaded_get_status(next_scene_path,progress)
	$progress_number.text = str(round(progress[0]*1000)/10)+"%"
	
	if progress[0] == 1:
		packed_scene = ResourceLoader.load_threaded_get(next_scene_path)
		get_tree().change_scene_to_packed(packed_scene)
