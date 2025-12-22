extends Node2D

var Room = preload("res://Scenes/Levels/Procedural Level/Room.tscn")
var h_spread = 200 
var tile_size := 5
var num_rooms := 50
var min_size := 4
var max_size := 10
var cull = 0.5
var path

func _ready():
	randomize()
	make_rooms()
	queue_redraw()

func make_rooms():
	for i in range(num_rooms):
		var room = Room.instantiate()

		var w = randi_range(min_size, max_size)
		var h = randi_range(min_size, max_size)

		var pos = Vector2(randi_range(-h_spread,h_spread),0)
		var size = Vector2(w, h) * tile_size

		room.make_room(pos, size)
		$Room.add_child(room)
	
	await get_tree().create_timer(2).timeout
	
	for r in $Room.get_children():
		if randf()<cull:
			r.queue_free()



func _draw():
	for r in $Room.get_children():
		# Draw using room position & size directly
		draw_rect(
			Rect2(r.position-r.size, r.size*2),
			Color.AZURE,
			false
		)
func _process(delta):
	queue_redraw()
	
func _input(event):
	if Input.is_action_just_pressed("ui_accept"):
		for n in $Room.get_children():
			n.queue_free()
		make_rooms()
