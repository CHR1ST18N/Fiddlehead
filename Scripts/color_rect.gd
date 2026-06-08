extends ColorRect

@onready var mat := material

func shake_for(duration: float, strength: float = 20.0) -> void:
	mat.set("shader_parameter/shake_strength", strength)

	var t := get_tree().create_timer(duration)
	await t.timeout
	
	mat.set("shader_parameter/shake_strength", 0.0)
