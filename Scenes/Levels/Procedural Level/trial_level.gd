extends Node2D

@export var h_spread := 200
@export var tile_size := 5
@export var num_rooms := 50
@export var min_size := 4
@export var max_size := 10
@export var cull := 0.5

var RoomScene := preload("res://Scenes/Levels/Procedural Level/Room.tscn")
var path: AStar2D = null

func _ready():
	randomize()
	generate()
	queue_redraw()

func generate():
	# Clear old rooms
	for r in $Room.get_children():
		r.queue_free()

	path = null
#gf
	# Create rooms
	for i in range(num_rooms):
		var room = RoomScene.instantiate()

		var w := randi_range(min_size, max_size)
		var h := randi_range(min_size, max_size)

		var pos := Vector2(randi_range(-h_spread, h_spread), 0)
		var size := Vector2(w, h) * tile_size

		room.make_room(pos, size)
		$Room.add_child(room)

	# Wait so physics settles / visible debug
	await get_tree().create_timer(2.0).timeout

	# Cull rooms
	var room_positions: Array[Vector2] = []
	for r in $Room.get_children():
		if randf() < cull:
			r.queue_free()
		else:
			room_positions.append(r.position)

	await get_tree().process_frame

	# Build MST
	path = find_mst(room_positions)
	queue_redraw()

func _draw():
	# Draw room bounds
	for r in $Room.get_children():
		draw_rect(
			Rect2(r.position - r.size, r.size * 2),
			Color.AZURE,
			false
		)

	# Draw MST corridors
	if path:
		for id in path.get_point_ids():
			for c in path.get_point_connections(id):
				var p1 := path.get_point_position(id)
				var p2 := path.get_point_position(c)
				draw_line(p1, p2, Color.FOREST_GREEN, 15.0, true)

func _input(event):
	if Input.is_action_just_pressed("ui_accept"):
		generate()

# ----------------------------------------------------
# Minimum Spanning Tree (Prim's Algorithm)
# ----------------------------------------------------
func find_mst(nodes: Array[Vector2]) -> AStar2D:
	var astar := AStar2D.new()

	if nodes.is_empty():
		return astar

	# Add first node
	var first_id := astar.get_available_point_id()
	astar.add_point(first_id, nodes[0])
	nodes.remove_at(0)

	while not nodes.is_empty():
		var min_dist := INF
		var closest_existing_id := -1
		var closest_node := Vector2.ZERO

		for id in astar.get_point_ids():
			var p1 := astar.get_point_position(id)
			for p2 in nodes:
				var d := p1.distance_to(p2)
				if d < min_dist:
					min_dist = d
					closest_existing_id = id
					closest_node = p2

		var new_id := astar.get_available_point_id()
		astar.add_point(new_id, closest_node)
		astar.connect_points(closest_existing_id, new_id)

		nodes.erase(closest_node)

	return astar
