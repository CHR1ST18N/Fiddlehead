extends Area2D
	
@export var player: Node2D
var start:=false
var speed = 0.4
@onready var fade_rect: ColorRect = $ColorRect
var _mat : ShaderMaterial 
@onready var video :VideoStreamPlayer = $VideoStreamPlayer
@onready var music = $"../music_and_effects/Music"
@onready var ambience = $"../music_and_effects/Ambience"
var music_file = []
var ambience_file = []
@onready var actual_player = $"../Player"
func _ready() -> void:
	music_file = preload("res://Music/Outro/ending.mp3")
	_mat = fade_rect.material as ShaderMaterial
	video.paused = true	
func _physics_process(delta: float) -> void:
	if music.is_playing() and music.volume_db < 3:
		music.volume_db += 4 * delta
	if start:		
		if ambience.is_playing():
			ambience.stop()
		var v := float(_mat.get_shader_parameter(&"fade"))
		v += speed * delta
		_mat.set_shader_parameter(&"fade", v)
		if v > 1:
			video.paused = false
			video.z_index = 100

func _on_body_entered(body: Node2D) -> void:
	if body == player:
		actual_player.ambience_should_play = false
		if ambience.is_playing():
			ambience.stop()
		get_tree().paused = true
		player.z_index = -2
		start=true
		

		
