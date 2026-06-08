extends Node2D
@onready var level_1_music := $music_and_effects/Music
@onready var level_1_ambience := $music_and_effects/Ambience
#@onready var level_1_droplets := $music_and_effects/Droplets
@onready var camera := $Camera2D
var button_held_time : float = 0
var can_play_droplets = true
@onready var colorrect = $ColorRect
@onready var black_out : ShaderMaterial= $Death.material
var value = 0
@onready var black_scene : ShaderMaterial = $ColorRect.material
var timer = 0
var transitioning = false
@onready var narration := $Player/narration
var ready_for_transition = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	timer = 0
	colorrect.visible = true
	black_scene.set("shader_parameter/fade",1)
	if not narration.is_connected("finished", _on_narration_finished):
		narration.finished.connect(_on_narration_finished)
	
func _on_narration_finished():
	if $Player.narration_index >1:
		ready_for_transition = true
 #Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if timer < 1:
		timer+= delta
		black_scene.set("shader_parameter/fade", 1-timer)

	if transitioning == true:
		if value< 1:
			value += delta
			black_out.set("shader_parameter/fade", value)
		elif value >= 1 and ready_for_transition == true:
			
			go_to_next_level()
	if !level_1_music.is_playing():
		level_1_music.play()
	if !level_1_ambience.is_playing():
		level_1_ambience.play()
	#if !level_1_droplets.is_playing() and can_play_droplets == true:
		#level_1_droplets.play()
		#can_play_droplets = false
		#start_droplets_cooldown()
		
func start_droplets_cooldown() -> void:
	await get_tree().create_timer(20).timeout
	can_play_droplets = true

func go_to_next_level():
	var loading_screen = load("res://Scenes/Levels/loading_screen.tscn").instantiate()
	loading_screen.next_scene_path = "res://Scenes/Levels/level_2.tscn"
	get_tree().root.add_child(loading_screen)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = loading_screen


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		transitioning = true
