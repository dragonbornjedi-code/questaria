extends Node3D
class_name TownManager
## Town Manager - Dark Cloud 2 / Georama style town building
## Every player has their own town with movable buildings and roaming companions

signal building_placed(building: Building, position: Vector3)
signal building_moved(building: Building, old_pos: Vector3, new_pos: Vector3)
signal building_upgraded(building: Building, new_level: int)
signal town_expanded(new_size: Vector2i)
signal npc_happiness_changed(npc_id: String, happiness: float)
signal companion_spawned(companion: CompanionEntity)
signal town_piece_unlocked(piece_id: String)

## Town grid settings
@export_category("Grid Settings")
@export var grid_cell_size: float = 4.0
@export var initial_town_size: Vector2i = Vector2i(10, 10)
@export var max_town_size: Vector2i = Vector2i(50, 50)

@export_category("Environment")
@export var terrain: Node3D
@export var water_areas: Array[Area3D] = []
@export var sun_direction: Vector3 = Vector3(-1, -1, -1).normalized()

## Town state
var town_size: Vector2i = Vector2i(10, 10)
var placed_buildings: Dictionary = {}  # grid_pos -> Building
var unlocked_building_pieces: Array[String] = []
var npc_assignments: Dictionary = {}  # npc_id -> building_id
var npc_happiness: Dictionary = {}  # npc_id -> float (0-100)

## Companions in town
var active_companions: Array[CompanionEntity] = []
var companion_spawn_points: Array[Marker3D] = []

## Building placement mode
var is_placing: bool = false
var placement_ghost: Node3D = null
var current_building_type: String = ""

## Grid occupancy (true = occupied)
var grid_occupancy: Dictionary = {}


func _ready() -> void:
	# Initialize town
	_init_grid()
	_spawn_starter_buildings()
	_spawn_companions()

	# Connect to events
	EventBus.dungeon_piece_collected.connect(_on_piece_collected)


func _init_grid() -> void:
	town_size = initial_town_size
	grid_occupancy.clear()


## Convert world position to grid position
func world_to_grid(world_pos: Vector3) -> Vector2i:
	return Vector2i(
		int(floor(world_pos.x / grid_cell_size)),
		int(floor(world_pos.z / grid_cell_size))
	)


## Convert grid position to world position (center of cell)
func grid_to_world(grid_pos: Vector2i) -> Vector3:
	return Vector3(
		grid_pos.x * grid_cell_size + grid_cell_size / 2,
		0,
		grid_pos.y * grid_cell_size + grid_cell_size / 2
	)


## Check if grid position is valid and unoccupied
func is_valid_placement(grid_pos: Vector2i, building_size: Vector2i = Vector2i(1, 1)) -> bool:
	# Check bounds
	if grid_pos.x < 0 or grid_pos.y < 0:
		return false
	if grid_pos.x + building_size.x > town_size.x:
		return false
	if grid_pos.y + building_size.y > town_size.y:
		return false

	# Check occupancy for all cells
	for x in range(building_size.x):
		for y in range(building_size.y):
			var check_pos := grid_pos + Vector2i(x, y)
			if grid_occupancy.get(check_pos, false):
				return false

	return true


## Place a building at grid position
func place_building(building: Building, grid_pos: Vector2i) -> bool:
	if not is_valid_placement(grid_pos, building.grid_size):
		return false

	# Set position
	var world_pos := grid_to_world(grid_pos)
	building.global_position = world_pos
	building.grid_position = grid_pos

	# Mark cells as occupied
	for x in range(building.grid_size.x):
		for y in range(building.grid_size.y):
			grid_occupancy[grid_pos + Vector2i(x, y)] = true

	# Add to scene and tracking
	add_child(building)
	placed_buildings[grid_pos] = building

	emit_signal("building_placed", building, world_pos)

	# Check NPC preferences if assigned
	if building.assigned_npc_id != "":
		_evaluate_npc_happiness(building.assigned_npc_id)

	return true


## Move a building to new position
func move_building(building: Building, new_grid_pos: Vector2i) -> bool:
	var old_pos := building.grid_position

	# Clear old occupancy
	for x in range(building.grid_size.x):
		for y in range(building.grid_size.y):
			grid_occupancy.erase(old_pos + Vector2i(x, y))

	# Remove from old position tracking
	placed_buildings.erase(old_pos)

	# Check if new position is valid
	if not is_valid_placement(new_grid_pos, building.grid_size):
		# Restore old occupancy
		for x in range(building.grid_size.x):
			for y in range(building.grid_size.y):
				grid_occupancy[old_pos + Vector2i(x, y)] = true
		placed_buildings[old_pos] = building
		return false

	# Move to new position
	var world_pos := grid_to_world(new_grid_pos)
	building.global_position = world_pos
	building.grid_position = new_grid_pos

	# Mark new cells as occupied
	for x in range(building.grid_size.x):
		for y in range(building.grid_size.y):
			grid_occupancy[new_grid_pos + Vector2i(x, y)] = true

	placed_buildings[new_grid_pos] = building

	emit_signal("building_moved", building, grid_to_world(old_pos), world_pos)

	# Re-evaluate happiness
	if building.assigned_npc_id != "":
		_evaluate_npc_happiness(building.assigned_npc_id)

	return true


## Remove a building
func remove_building(building: Building) -> void:
	var grid_pos := building.grid_position

	# Clear occupancy
	for x in range(building.grid_size.x):
		for y in range(building.grid_size.y):
			grid_occupancy.erase(grid_pos + Vector2i(x, y))

	placed_buildings.erase(grid_pos)

	# Unassign NPC
	if building.assigned_npc_id != "":
		npc_assignments.erase(building.assigned_npc_id)

	building.queue_free()


## Expand town with new piece
func expand_town(expansion: Vector2i) -> void:
	var new_size := Vector2i(
		min(town_size.x + expansion.x, max_town_size.x),
		min(town_size.y + expansion.y, max_town_size.y)
	)

	if new_size != town_size:
		town_size = new_size
		emit_signal("town_expanded", town_size)


## Assign NPC to building
func assign_npc_to_building(npc_id: String, building: Building) -> void:
	# Remove from old building
	if npc_assignments.has(npc_id):
		var old_building := _get_building_by_id(npc_assignments[npc_id])
		if old_building:
			old_building.assigned_npc_id = ""

	# Assign to new building
	building.assigned_npc_id = npc_id
	npc_assignments[npc_id] = building.building_id

	# Evaluate happiness
	_evaluate_npc_happiness(npc_id)


## Evaluate NPC happiness based on building placement
func _evaluate_npc_happiness(npc_id: String) -> void:
	if not npc_assignments.has(npc_id):
		npc_happiness[npc_id] = 0.0
		return

	var building := _get_building_by_id(npc_assignments[npc_id])
	if not building:
		npc_happiness[npc_id] = 0.0
		return

	var happiness := 50.0  # Base happiness
	var preferences := NPCPreferences.get_preferences(npc_id)

	# Check each preference
	for pref in preferences:
		var satisfied := _check_preference(building, pref)
		if satisfied:
			happiness += pref.happiness_bonus
		elif pref.is_required:
			happiness -= 20.0  # Penalty for missing required preference

	happiness = clamp(happiness, 0.0, 100.0)
	npc_happiness[npc_id] = happiness

	emit_signal("npc_happiness_changed", npc_id, happiness)


## Check if a building placement satisfies a preference
func _check_preference(building: Building, preference: Dictionary) -> bool:
	match preference.type:
		"near_water":
			return _is_near_water(building.global_position, preference.get("distance", 10.0))

		"facing_sunrise":
			return _is_facing_direction(building, -sun_direction)

		"facing_sunset":
			return _is_facing_direction(building, sun_direction)

		"near_building":
			return _is_near_building_type(building, preference.building_type, preference.get("distance", 15.0))

		"away_from_building":
			return not _is_near_building_type(building, preference.building_type, preference.get("distance", 15.0))

		"elevated":
			return building.global_position.y > preference.get("min_height", 5.0)

		"near_trees":
			return _is_near_nature(building.global_position, "trees", preference.get("distance", 10.0))

		"near_flowers":
			return _is_near_nature(building.global_position, "flowers", preference.get("distance", 8.0))

	return false


func _is_near_water(pos: Vector3, max_distance: float) -> bool:
	for water_area in water_areas:
		if water_area.global_position.distance_to(pos) < max_distance:
			return true
	return false


func _is_facing_direction(building: Building, direction: Vector3) -> bool:
	var building_facing := -building.global_transform.basis.z
	var dot := building_facing.dot(direction.normalized())
	return dot > 0.7  # Within ~45 degrees


func _is_near_building_type(building: Building, type: String, max_distance: float) -> bool:
	for other in placed_buildings.values():
		if other == building:
			continue
		if other.building_type == type:
			if other.global_position.distance_to(building.global_position) < max_distance:
				return true
	return false


func _is_near_nature(pos: Vector3, nature_type: String, max_distance: float) -> bool:
	var nature_group := "nature_" + nature_type
	for node in get_tree().get_nodes_in_group(nature_group):
		if node.global_position.distance_to(pos) < max_distance:
			return true
	return false


func _get_building_by_id(building_id: String) -> Building:
	for building in placed_buildings.values():
		if building.building_id == building_id:
			return building
	return null


# =============================================
# COMPANION FREE ROAMING
# =============================================

func _spawn_companions() -> void:
	# Get all owned companions
	var companions := CompanionManager.get_owned_companions()

	for companion_data in companions:
		_spawn_companion(companion_data)


func _spawn_companion(companion_data: Dictionary) -> void:
	var companion_scene := load(companion_data.scene_path) as PackedScene
	if not companion_scene:
		return

	var companion := companion_scene.instantiate() as CompanionEntity
	if not companion:
		return

	# Find spawn point
	var spawn_pos := _get_random_roam_point()
	companion.global_position = spawn_pos

	# Set to roaming mode
	companion.set_roaming_mode(true)
	companion.set_roam_bounds(_get_town_bounds())

	add_child(companion)
	active_companions.append(companion)

	emit_signal("companion_spawned", companion)


func _get_random_roam_point() -> Vector3:
	# Get random point within town bounds
	var x := randf_range(0, town_size.x * grid_cell_size)
	var z := randf_range(0, town_size.y * grid_cell_size)

	# Avoid buildings
	var grid_pos := world_to_grid(Vector3(x, 0, z))
	while grid_occupancy.get(grid_pos, false):
		x = randf_range(0, town_size.x * grid_cell_size)
		z = randf_range(0, town_size.y * grid_cell_size)
		grid_pos = world_to_grid(Vector3(x, 0, z))

	return Vector3(x, 0, z)


func _get_town_bounds() -> AABB:
	return AABB(
		Vector3.ZERO,
		Vector3(town_size.x * grid_cell_size, 50, town_size.y * grid_cell_size)
	)


## Teleport companion to dungeon
func summon_companion_to_dungeon(companion: CompanionEntity) -> void:
	if companion in active_companions:
		active_companions.erase(companion)
		remove_child(companion)
		# Companion will be added to dungeon scene by caller


## Return companion to town
func return_companion_to_town(companion: CompanionEntity) -> void:
	companion.global_position = _get_random_roam_point()
	companion.set_roaming_mode(true)
	add_child(companion)
	active_companions.append(companion)


# =============================================
# BUILDING PLACEMENT MODE
# =============================================

## Enter building placement mode
func start_placement_mode(building_type: String) -> void:
	if not unlocked_building_pieces.has(building_type):
		EventBus.emit_signal("notification", "Building not unlocked!", "error")
		return

	is_placing = true
	current_building_type = building_type

	# Create ghost preview
	var building_scene: PackedScene = BuildingDatabase.get_building_scene(building_type)
	if building_scene:
		placement_ghost = building_scene.instantiate()
		# Note: 3D nodes don't have modulate - visual feedback handled differently
		add_child(placement_ghost)


## Update ghost position during placement
func update_placement_preview(world_pos: Vector3) -> void:
	if not is_placing or not placement_ghost:
		return

	var grid_pos := world_to_grid(world_pos)
	var snapped_pos := grid_to_world(grid_pos)
	placement_ghost.global_position = snapped_pos

	# Color based on validity
	var building := placement_ghost as Building
	var size := building.grid_size if building else Vector2i(1, 1)

	# Note: 3D placement preview uses material changes instead of modulate
	# Validity is checked but visual feedback requires mesh material setup
	var _is_valid := is_valid_placement(grid_pos, size)


## Confirm placement
func confirm_placement() -> void:
	if not is_placing or not placement_ghost:
		return

	var grid_pos := world_to_grid(placement_ghost.global_position)

	# Create actual building
	var building_scene: PackedScene = BuildingDatabase.get_building_scene(current_building_type)
	var building := building_scene.instantiate() as Building
	building.building_type = current_building_type
	building.building_id = _generate_building_id()

	if place_building(building, grid_pos):
		EventBus.emit_signal("sfx_requested", "building_place", building.global_position)
	else:
		building.queue_free()

	cancel_placement()


## Cancel placement mode
func cancel_placement() -> void:
	is_placing = false
	current_building_type = ""

	if placement_ghost:
		placement_ghost.queue_free()
		placement_ghost = null


func _generate_building_id() -> String:
	return "building_%d" % Time.get_ticks_msec()


# =============================================
# UNLOCKING & PROGRESSION
# =============================================

## Called when dungeon piece is collected
func _on_piece_collected(piece_id: String) -> void:
	if not unlocked_building_pieces.has(piece_id):
		unlocked_building_pieces.append(piece_id)
		emit_signal("town_piece_unlocked", piece_id)
		EventBus.emit_signal("notification", "New building unlocked!", "discovery")


func _spawn_starter_buildings() -> void:
	# Spawn player's house at center
	# TODO: Load from save or create default
	pass


# =============================================
# SAVE/LOAD
# =============================================

func get_save_data() -> Dictionary:
	var buildings_data := []
	for building in placed_buildings.values():
		buildings_data.append(building.get_save_data())

	return {
		"town_size": {"x": town_size.x, "y": town_size.y},
		"buildings": buildings_data,
		"unlocked_pieces": unlocked_building_pieces,
		"npc_assignments": npc_assignments,
		"npc_happiness": npc_happiness
	}


func load_save_data(data: Dictionary) -> void:
	# Clear current town
	for building in placed_buildings.values():
		building.queue_free()
	placed_buildings.clear()
	grid_occupancy.clear()

	# Load size
	if data.has("town_size"):
		town_size = Vector2i(data.town_size.x, data.town_size.y)

	# Load unlocked pieces
	if data.has("unlocked_pieces"):
		unlocked_building_pieces = data.unlocked_pieces

	# Load buildings
	if data.has("buildings"):
		for building_data in data.buildings:
			var scene: PackedScene = BuildingDatabase.get_building_scene(building_data.type)
			if scene:
				var building := scene.instantiate() as Building
				building.load_save_data(building_data)
				place_building(building, building.grid_position)

	# Load NPC data
	if data.has("npc_assignments"):
		npc_assignments = data.npc_assignments
	if data.has("npc_happiness"):
		npc_happiness = data.npc_happiness
