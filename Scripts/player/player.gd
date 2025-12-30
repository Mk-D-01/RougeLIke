extends CharacterBody2D

@export var PlayerSpeed: float = 200.0
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var mouse_tracker: MouseTracker = $MouseTracker

const anim_list: Dictionary = {
	IDLE = "idle-",
	WALK = "walk-",
	RUN = "run-"
}

const bucket_list: Dictionary = {
	UP = "up",
	UP_SIDE = "up-side",
	SIDE = "side",
	DOWN_SIDE = "down-side",
	DOWN = "down"
}

var last_flip_h: bool = false

func _physics_process(_delta: float) -> void:
	var dir: Vector2 = Input.get_vector("left", "right", "up", "down")
	velocity = dir * PlayerSpeed
	move_and_slide()
	_update_animation()

func _update_animation() -> void:
	# Decide bucket according to velocity/direction
	var moving: bool = velocity != Vector2.ZERO
	var bucket: String = _bucket_from_mouse_angle(mouse_tracker.get_angle_to_mouse())
	
	# Decide prefix according to moving state
	var prefix: String = anim_list.IDLE if not moving else anim_list.WALK
	
	# Flip if the mouse is to the left of the player
	if bucket.contains("side"):
		anim.flip_h = mouse_tracker.is_left_of_player()
	
	var anim_name: String = prefix + bucket
	if anim.animation != anim_name:
		anim.play(anim_name)

func _bucket_from_mouse_angle(mouse_angle: float) -> String:
	# 0°=right, 90°=down, -90°=up
	
	if mouse_angle >= -112.5 and mouse_angle < -67.5:
		return bucket_list.UP
	elif (mouse_angle >= -157.5 and mouse_angle < -112.5) or (mouse_angle >= -67.5 and mouse_angle < -22.5):
		return bucket_list.UP_SIDE
	elif (mouse_angle >= -22.5 and mouse_angle < 22.5) or (mouse_angle >= 157.5 or mouse_angle < -157.5):
		return bucket_list.SIDE
	elif (mouse_angle >= 22.5 and mouse_angle < 67.5) or (mouse_angle >= 112.5 and mouse_angle < 157.5):
		return bucket_list.DOWN_SIDE
	elif mouse_angle >= 67.5 and mouse_angle < 112.5:
		return bucket_list.DOWN
	else:
		return bucket_list.DOWN
