
extends Camera2D

class_name PlayerCamera

@export var speed : int = 10
@export var target : Player


var trauma: float = 0.0
const DECAY := 2.0
const MAX_OFFSET := 100.0
const MAX_ROT := 4.0
var timer = 0
@onready var next_level_box: Area2D = $"../Next_level_box"

func _ready() -> void:
	if not target:
		printerr("Heey you fucked up:(")
		

func _process(delta: float) -> void:
	timer += delta
	if trauma <= 0.0:
		offset.x = 0
		rotation = 0.0


	trauma = max(trauma - DECAY * delta, 0.0)
	var t := trauma * trauma
	offset.x = randf_range(-1.0, 1.0) * MAX_OFFSET * t
	if target.global_position.y > -7571 and target.position.y < 412 and target.scene_number == 1:
		looking_up_or_down()
	elif target.global_position.y > 412 and target.scene_number == 1:
		drag_vertical_enabled = false
		global_position = Vector2(960,512)
	elif target.global_position.y < -7571 and target.scene_number == 1:
		drag_vertical_enabled = false
		global_position = Vector2(960,-7519)
	elif target.global_position.y > 6100 and target.position.y < 12198 and target.scene_number == 2:
		looking_up_or_down()
	elif target.global_position.y >  12198 and target.scene_number == 2:
		drag_vertical_enabled = false
		global_position = Vector2(960, 12298)
	elif  target.scene_number == 2:
		drag_vertical_enabled = false
		global_position = Vector2(960, next_level_box.global_position.y+640)

	elif target.global_position.y >  7141 and target.scene_number == 3:
		drag_vertical_enabled = false
		global_position = Vector2(960, 7092)

	elif target.global_position.y < 7141 and target.global_position.y > 1680 and target.scene_number == 3:
		looking_up_or_down()
	elif  target.scene_number ==3:
		drag_vertical_enabled = false
		global_position = Vector2(960, next_level_box.global_position.y+1300)
	elif target.global_position.y >  10117 and target.scene_number == 4:
		drag_vertical_enabled = false
		global_position = Vector2(960, 10250)
	elif target.global_position.y <  3500 and target.scene_number == 4:
		drag_vertical_enabled = false
		if target.global_position.y <  2100 and target.scene_number == 4:
			global_position = Vector2(960, 1680)
	elif target.global_position.y <10117 and target.scene_number == 4:
		looking_up_or_down()
	else:
		global_position = Vector2(960,target.global_position.y)

		
		


func add_trauma(amount: float) -> void:
	trauma = clamp(trauma + amount, 0.0, 1.0)
	
func looking_up_or_down():
	position_smoothing_enabled = true
	if Input.is_action_pressed("look_down"):
		drag_vertical_enabled = false
		global_position.y = int(target.global_position.y+250)
		drag_vertical_enabled = true
		drag_bottom_margin = 0.2
		drag_top_margin = 0.5
	elif Input.is_action_pressed("look_up"):
		drag_vertical_enabled = false
		global_position.y = int(target.global_position.y-250)
		drag_vertical_enabled = true
		drag_bottom_margin = 0.5
		drag_top_margin = 0.2
	else:
		global_position = Vector2(960,target.global_position.y)
		drag_vertical_enabled = true



	
