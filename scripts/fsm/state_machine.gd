class_name StateMachine
extends Node
## Maquina de estados desacoplada que gestiona transiciones y emite state_changed.

signal state_changed(old_state: String, new_state: String)

@export var initial_state_name: String = "Idle"
var current_state: State = null
var current_state_name: String = ""
var states: Dictionary = {}

func setup(owner_actor: Node, start_state: String = "") -> void:
	states.clear()
	for child in get_children():
		if child is State:
			states[child.name] = child
			child.state_machine = self
			child.actor = owner_actor
	var target: String = start_state if not start_state.is_empty() else initial_state_name
	if states.has(target):
		current_state = states[target]
		current_state_name = target
		current_state.enter({})

func transition_to(new_state_name: String, data: Dictionary = {}) -> void:
	if not states.has(new_state_name):
		return
	if new_state_name == current_state_name and not data.get("force", false):
		return
	var old_name: String = current_state_name
	if current_state != null:
		current_state.exit()
	current_state = states[new_state_name]
	current_state_name = new_state_name
	current_state.enter(data)
	state_changed.emit(old_name, new_state_name)

func physics_update(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)

func update(delta: float) -> void:
	if current_state != null:
		current_state.update(delta)
