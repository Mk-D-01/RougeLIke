class_name MouseTracker extends Node2D

@export var parent_node: Node2D

func get_angle_to_mouse() -> float:
	# Returns the global angle (degrees) from the player to the mouse.
	var to_mouse: Vector2 = get_global_mouse_position() - parent_node.global_position
	if to_mouse.length_squared() < 0.000001:
		return rotation
	return rad_to_deg(to_mouse.angle())

func get_mouse_global_pos() -> Vector2:
	return global_position

func is_left_of_player() -> bool:
	return get_global_mouse_position().x < parent_node.global_position.x
