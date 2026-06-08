extends PlayerState
@onready var splash: CPUParticles2D = $Splash
@onready var growing_sound : AudioStreamPlayer = $"../../growing"
var whiteness = 0

# Called when the node enters the scene tree for the first time.
func enter(_previous_state_path: String, _data := {}) -> void:
	splash.emitting = true
	player.growth_state_updated = true
	
	
	player.velocity = Vector2(0,0)
	var tween = create_tween()
	tween.tween_property(player, "position:y", player.position.y - 40, 1.5)
	tween.tween_property(player,"position:y",player.position.y-40,2)
	tween.finished.connect(_on_tween_finished)
	
func physics_update(delta: float) -> void:
	player.current_state = "evolution"
	player.animation_handler()
	if whiteness < 1:
		whiteness += delta*1.5
	player.animations.material.set_shader_parameter("whiteness", whiteness)
	if !growing_sound.is_playing(): growing_sound.play()
	
	
func _on_tween_finished():
	player.force_growing = false
	player.animations.material.set_shader_parameter("whiteness", 0)
	player.growth_state += 1
	finished.emit(FALLING)
	
