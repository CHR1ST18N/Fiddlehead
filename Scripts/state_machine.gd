class_name StateMachine extends Node

#Switches to the idle state at the start of the game the state variable
#Stores the active state.
@export var initial_state: State = null
@onready var state: State = (func get_initial_state() -> State:
	return initial_state if initial_state != null else get_child(0)
	).call()
var previous_state: State = null

#Goes through all the child nodes of type State and connects their
#finished signal to the _transition_to_next_state.
func _ready() -> void:
	for state_node: State in find_children("*","State"):
		state_node.finished.connect(_transition_to_next_state)
	#Makes sure the player is initialized before activating the state.
	await owner.ready
	#calls the enter function of the state.
	state.enter("")

#makes sure that the state handles the inputs, processes and physics processes.
func _unhandled_input(event: InputEvent) -> void:
	state.handle_input(event)

func _process(delta: float) -> void:
	state.update(delta)

func _physics_process(delta: float) -> void:
	state.physics_update(delta)

#Handles the transitioning to the next state. It also sets the previous state.
func _transition_to_next_state(target_state_path: String, data: Dictionary = {}) -> void:
	if not has_node(target_state_path):
		printerr(owner.name + ":Trying to transition to state"+ target_state_path +" but it does not exist")
		return
	previous_state = state
	state.exit()
	state = get_node(target_state_path)
	state.enter(previous_state.name, data)
