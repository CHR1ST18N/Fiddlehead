extends ColorRect

var spawning := true

func _ready():
	material.set("shader_parameter/spawn_enabled", true)

func stop_spawning():
	if spawning:
		spawning = false
		material.set("shader_parameter/spawn_enabled", false)
