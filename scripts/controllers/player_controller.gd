class_name PlayerController
extends Node

@export var unit: Unit


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(unit) or unit.is_dead:
		return
	
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	
	unit._move_in_direction(direction)
	
	#ToDo Must block based on direction, not mouse position. 
	var aim := (
		unit.get_global_mouse_position()
		- unit.global_position
	)
	
	unit.set_guarding(
		Input.is_action_pressed("guard"),
		aim
	)
	
	if Input.is_action_pressed("attack"):
		unit._attack(aim)
