extends Node
class_name StateMachine

@export var initial_state: State
var curr_state: State
var curr_state_name: String
var states: Dictionary = {}

@onready var char_ref: CharacterBody3D = $".."

func _ready() -> void:
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child.transitioned.connect(on_state_child_transition)
	if initial_state:
		await get_tree().create_timer(0.1).timeout
		if not is_instance_valid(initial_state):
			return
		initial_state.enter(char_ref)
		curr_state = initial_state
		curr_state_name = curr_state.state_name

func _process(delta: float) -> void:
	if curr_state:
		curr_state.update(delta)

func _physics_process(delta: float) -> void:
	if curr_state:
		curr_state.physics_update(delta)

func on_state_child_transition(state: State, new_state_name: String) -> void:
	if state != curr_state:
		return
	var new_state = states.get(new_state_name.to_lower())
	if not new_state:
		push_warning("SUPERCELL controller state not found: " + new_state_name)
		return
	if curr_state:
		curr_state.exit()
	new_state.enter(char_ref)
	curr_state = new_state
	curr_state_name = curr_state.state_name
