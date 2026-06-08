extends Node2D
var phase: float = 0.0
var base_y: float = 0
var amplitude: float = 40
var speed: float = 2.0
@onready var waterdrop := $Sprite2D
func _process(delta):
	phase += delta * speed
	waterdrop.position.y = base_y + sin(phase) * amplitude
# Called when the node enters the scene tree for the first time.
