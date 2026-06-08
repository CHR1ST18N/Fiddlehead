extends Area2D

@export var speed: float = 0.2       
@export var max_value: float = 1.5   
@export var max_value2:float = 1       
@export var player: Node2D
@export var camera_node: Node2D
var start:=false
var end:=false
@onready var color_rect: ColorRect = $ColorRect3
@onready var sun: ColorRect = $ColorRect2 
@onready var color = $ColorRect4
@onready var actual_player = $"../Player"
@onready var musicplayer = $"../music_and_effects/Music"
@onready var ambience = $"../music_and_effects/Ambience"
@onready var sun_sounds = $"../music_and_effects/LevelComplete"

var music 
var ambiencefile = []
var _mat: ShaderMaterial
var _mat2: ShaderMaterial
var _mat3: ShaderMaterial

func _ready() -> void:
	music = preload("res://Music/Level4/credits.mp3")
	ambiencefile = preload("res://Music/Level4/outro_ambience.wav")
	ambience.stream = ambiencefile
	_mat = color_rect.material as ShaderMaterial
	_mat2 = sun.material as ShaderMaterial
	_mat3 = color.material as ShaderMaterial

func _process(delta: float) -> void:

	if _mat == null:
		return
	if _mat2 == null:
		return
	if start:

		player.force_stand_still = true
		var v := float(_mat.get_shader_parameter(&"radius"))
		v += speed * delta

		if max_value >= 0.0:
			if v >= max_value:
				v = max_value

				player.global_position = Vector2(500., 2099.)
				start = false
				end = true
		_mat.set_shader_parameter(&"radius", v)
	if end:
		if !ambience.is_playing() and actual_player.ambience_should_play:
			ambience.play()
		var s:= float(_mat2.get_shader_parameter(&"u_phase"))
		s += speed*delta*0.8
		if s>= 0.7:
			var v := float(_mat3.get_shader_parameter(&"intensity"))
			v -= speed*delta*2
			_mat3.set_shader_parameter(&"intensity", v)
			if v <=1:
				player.force_stand_still = false
		if s>=max_value2:
			s = max_value2
		_mat2.set_shader_parameter(&"u_phase", s)
		
				
				


		


func _on_body_entered(body: Node2D) -> void:
	if body == player:
		var level = get_parent()
		level.should_play = false
		musicplayer.stop()
		sun_sounds.play()
		start = true
	pass # Replace with function body.
