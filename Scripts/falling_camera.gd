extends Camera2D
class_name PlayerCamera2
@export var speed : int = 10
@export var target : Player
var can_switch = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not target:
		printerr("You didnt select a target for the camera you *BLEEP* ")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	if target.global_position.y > -27805 and target.global_position.y < 2280 and can_switch == true:
		global_position = Vector2(960, target.global_position.y)

	elif target.global_position.y > 2080:
		can_switch = false
		global_position = Vector2(960, 2186)
