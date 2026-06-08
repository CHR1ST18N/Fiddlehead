extends Node2D


var images = [
	preload("res://Art/outro/1.png"),
	preload("res://Art/outro/2.png"),
	preload("res://Art/outro/3.png"),
	preload("res://Art/outro/4.png"),
	preload("res://Art/outro/5.png"),
	preload("res://Art/outro/6.png")
	]
	
	
var narration = [
	preload("res://Music/Narration/1. in the middle.wav"),
	preload("res://Music/Narration/2. each of them.wav"),
	preload("res://Music/Narration/3. waiting patiently.wav"),
	preload("res://Music/Narration/4. suddenly a dark.wav"),
	preload("res://Music/Narration/5. terrified our little.wav"),
	preload("res://Music/Narration/6. without a warning.wav"),
	preload("res://Music/Narration/7. spiraling through.wav"),

]
var index:= 0
@onready var black_scene : ShaderMaterial = $ColorRect.material
var can_play =false
var has_played = false
var timer = 0
func _ready():
	set_process_input(true)
	$Sprite2D.texture = images[index]

	#$AudioStreamPlayer2D2.stream = narration[index]
	#$AudioStreamPlayer2D2.play()
func _physics_process(delta: float) -> void:
	if timer < 1:
		timer+= delta
		black_scene.set("shader_parameter/fade", 1-timer)
	if timer > 1:
		can_play = true
	if can_play == true and has_played == false:
		has_played = true
		$AudioStreamPlayer2D.play()
		_on_next_image()
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		_on_next_image()
func _input(event):
	if event.is_action_pressed("quit"):
		get_tree().quit()

func _on_next_image():
	await get_tree().create_timer(2).timeout
	
	index += 1
	if index < images.size():
		$Sprite2D.texture = images[index]
		_on_next_image()
		#$AudioStreamPlayer2D2.stream = narration[index]
		#$AudioStreamPlayer2D2.play()
	else:
		$AudioStreamPlayer2D.stop()
		go_to_next_level()


func go_to_next_level():
	var loading_screen = load("res://Scenes/Levels/loading_screen.tscn").instantiate()
	loading_screen.next_scene_path = "res://Scenes/Levels/Start_menu.tscn"
	get_tree().root.add_child(loading_screen)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = loading_screen
