class_name State
extends Node
## Estado base para la maquina de estados finita (FSM).

var state_machine: StateMachine
var actor: Node

func enter(_data: Dictionary = {}) -> void:
	pass

func exit() -> void:
	pass

func physics_update(_delta: float) -> void:
	pass

func update(_delta: float) -> void:
	pass
