extends Node2D

# --- 1. SETTINGS ---
@export_group("Map Shape")
@export var h_spread := 400        # How far apart rooms can spawn
@export var num_rooms := 40        # How many rooms to try to make
@export var cull_chance := 0.5     # Chance to delete a room (0.5 = 50%)

@export_group("Tile Settings")
@export var tile_size := 16        # Pixel size of your tiles
@export var terrain_set := 0       # The Terrain Set ID from your TileSet
@export var terrain_id := 0        # The Terrain ID from your TileSet
@export var hallway_width := 3     # How many tiles wide hallways are

@onready var Map: TileMapLayer = $TileMapLayer
var RoomScene := preload("res://Scenes/Levels/Procedural Level/Room.tscn")
var path: AStar2D = null

# --- 2. THE MAIN PROCESS ---

func _ready():
	randomize()
	generate_level()

func _input(event):
	if Input.is_action_just_pressed("ui_accept"): # Press Enter to restart
		generate_level()

func generate_level():
	# Step 1: Clear everything
	for r in $Room.get_children(): r.queue_free()
	Map.clear()
	path = null

	# Step 2: Create Random Rooms
	for i in range(num_rooms):
		var room = RoomScene.instantiate()
		var w = randi_range(4, 10)
		var h = randi_range(4, 10)
		var pos = Vector2(randi_range(-h_spread, h_spread), randi_range(-h_spread, h_spread))
		
		room.make_room(pos, Vector2(w, h) * tile_size)
		$Room.add_child(room)

	# Step 3: Wait for rooms to stop overlapping
	await get_tree().create_timer(1.5).timeout

	# Step 4: Delete random rooms to make the map less crowded
	var room_positions: Array[Vector2] = []
	for r in $Room.get_children():
		if randf() < cull_chance:
			r.queue_free()
		else:
			room_positions.append(r.position)

	# Step 5: Connect rooms with a "Path Skeleton" (MST)
	path = find_mst(room_positions)
	
	# Step 6: Paint the tiles
	draw_tilemap()
	queue_redraw()

# --- 3. PAINTING & MATH ---

func draw_tilemap():
	Map.clear()
	var cells: Array[Vector2i] = []

	# Add coordinates for every Room
	for room in $Room.get_children():
		var start = Map.local_to_map(room.position - room.size)
		var end = Map.local_to_map(room.position + room.size)
		for x in range(start.x, end.x):
			for y in range(start.y, end.y):
				cells.append(Vector2i(x, y))

	# Add coordinates for every Hallway
	if path:
		for id in path.get_point_ids():
			for c in path.get_point_connections(id):
				var p1 = Map.local_to_map(path.get_point_position(id))
				var p2 = Map.local_to_map(path.get_point_position(c))
				
				# Fill Horizontal part of hallway
				for x in range(min(p1.x, p2.x), max(p1.x, p2.x) + 1):
					for t in range(hallway_width):
						cells.append(Vector2i(x, p1.y + t))
						
				# Fill Vertical part of hallway
				for y in range(min(p1.y, p2.y), max(p1.y, p2.y) + 1):
					for t in range(hallway_width):
						cells.append(Vector2i(p2.x + t, y))

	# Magic function that picks the right lilac tiles for you
	Map.set_cells_terrain_connect(cells, terrain_set, terrain_id)

# Math helper to find the best way to connect rooms
func find_mst(nodes):
	var astar = AStar2D.new()
	if nodes.is_empty(): return astar
	astar.add_point(astar.get_available_point_id(), nodes.pop_at(0))
	
	while not nodes.is_empty():
		var min_dist = INF
		var connection = [-1, Vector2.ZERO]
		for id in astar.get_point_ids():
			var p1 = astar.get_point_position(id)
			for p2 in nodes:
				if p1.distance_to(p2) < min_dist:
					min_dist = p1.distance_to(p2)
					connection = [id, p2]
		
		var new_id = astar.get_available_point_id()
		astar.add_point(new_id, connection[1])
		astar.connect_points(connection[0], new_id)
		nodes.erase(connection[1])
	return astar
