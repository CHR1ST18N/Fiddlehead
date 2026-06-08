class_name  State extends Node
#The functions every State has acces to.
signal finished(_next_state_path: String, _data: Dictionary)
var animations: AnimatedSprite2D

func handle_input(_event: InputEvent)-> void:
	pass

func update(_delta: float) -> void:
	pass
	
func physics_update(_delta: float) -> void:
	pass

func enter(_previous_state_path: String, _data := {}) -> void:
	pass

func exit() -> void:
	pass

func get_previous_state() -> State:
	var sm = get_parent() as StateMachine
	return sm.previous_state if sm != null else null
