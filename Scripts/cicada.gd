extends CharacterBody2D

@export var cicada_speed: float = 150.0
@export var wave_amplitude: float = 50.0
@export var wave_frequency: float = 4.0
@onready var animation := $AnimatedSprite2D
@onready var wing_sound := $wing_sounds

var wing_sounds_choice : Array[AudioStream] = []

var direction := 1
var wave_timer: float = 0.0
var base_y: float
var index = 0



func _ready() -> void:
	wing_sounds_choice = [
	preload("res://Music/Enemies/Cicada/cicada_wings1.wav"),
	preload("res://Music/Enemies/Cicada/cicada_wings2.wav")
]
	base_y = global_position.y

func _physics_process(delta: float) -> void:
	if !animation.is_playing():
		animation.play("flying")
	if !wing_sound.playing:
		wing_sound.stream = wing_sounds_choice[index]
		wing_sound.play()
		index += 1
		if index == wing_sounds_choice.size():
			index = 0

	
	wave_timer += delta
	velocity.x = -direction * cicada_speed

	var offset_y = (sin(wave_timer * wave_frequency) * wave_amplitude)
	global_position.y = base_y + offset_y

	move_and_slide()

	if is_on_wall():
		direction *= -1
	if direction > 0:
		animation.flip_h = false
	elif direction < 0:
		animation.flip_h = true
		
#func start_run_sound_cooldown() -> void:
	#await get_tree().create_timer(1).timeout
	#can_play_screech_sound = true


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.respawn()
		return
