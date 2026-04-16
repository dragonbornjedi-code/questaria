extends Node3D
class_name Building
## Building - Base class for all town buildings
## Can be placed, moved, upgraded, and assigned to NPCs

signal building_upgraded(new_level: int)
signal npc_entered(npc_id: String)
signal npc_exited(npc_id: String)
signal interaction_started()

## Building types
enum BuildingCategory {
	RESIDENTIAL,   # Houses for NPCs
	SHOP,          # Stores and markets
	CRAFTING,      # Forge, alchemy lab, etc.
	DECORATION,    # Fountains, statues, etc.
	UTILITY,       # Storage, wells, etc.
	SPECIAL        # Quest-related buildings
}

@export_category("Building Info")
@export var building_id: String = ""
@export var building_type: String = ""
@export var building_name: String = "Building"
@export var description: String = ""
@export var category: BuildingCategory = BuildingCategory.RESIDENTIAL

@export_category("Grid")
## Size in grid cells (width x depth)
@export var grid_size: Vector2i = Vector2i(1, 1)
## Current grid position
var grid_position: Vector2i = Vector2i.ZERO

@export_category("Upgrades")
@export var current_level: int = 1
@export var max_level: int = 3
@export var upgrade_costs: Array[Dictionary] = []

@export_category("NPC Assignment")
@export var can_house_npc: bool = true
@export var max_npcs: int = 1
var assigned_npc_id: String = ""

@export_category("Visual")
@export var level_meshes: Array[Node3D] = []
@export var windows: Array[MeshInstance3D] = []
@export var door_marker: Marker3D
@export var interaction_area: Area3D

## State
var is_being_moved: bool = false
var is_selected: bool = false


func _ready() -> void:
	# Set up interaction
	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)

	# Update visual for current level
	_update_level_visual()


func _update_level_visual() -> void:
	# Show only the mesh for current level
	for i in level_meshes.size():
		if level_meshes[i]:
			level_meshes[i].visible = (i == current_level - 1)


## Upgrade building to next level
func upgrade() -> bool:
	if current_level >= max_level:
		return false

	# Check if player has resources
	if upgrade_costs.size() > current_level - 1:
		var cost: Dictionary = upgrade_costs[current_level - 1]
		if not _can_afford(cost):
			EventBus.emit_signal("notification", "Not enough resources!", "error")
			return false

		# Consume resources
		for resource_id in cost.keys():
			EventBus.emit_signal("remove_from_inventory", resource_id, cost[resource_id])

	current_level += 1
	_update_level_visual()

	emit_signal("building_upgraded", current_level)
	EventBus.emit_signal("sfx_requested", "building_upgrade", global_position)

	return true


func _can_afford(cost: Dictionary) -> bool:
	var inventory: Dictionary = GameManager.get_inventory()
	for resource_id in cost.keys():
		if inventory.get(resource_id, 0) < cost[resource_id]:
			return false
	return true


## Rotate building
func rotate_building(degrees: float = 90.0) -> void:
	rotation_degrees.y += degrees

	# Update window orientations for NPC preferences
	_notify_rotation_changed()


func _notify_rotation_changed() -> void:
	# Re-evaluate NPC happiness if assigned
	if assigned_npc_id != "":
		var town := get_parent() as TownManager
		if town:
			town._evaluate_npc_happiness(assigned_npc_id)


## Get window facing directions
func get_window_directions() -> Array[Vector3]:
	var directions: Array[Vector3] = []
	for window in windows:
		if window:
			directions.append(-window.global_transform.basis.z)
	return directions


## Check if any window faces a direction
func has_window_facing(direction: Vector3, tolerance: float = 0.7) -> bool:
	for window_dir in get_window_directions():
		if window_dir.dot(direction) > tolerance:
			return true
	return false


## Get door position for NPC pathfinding
func get_door_position() -> Vector3:
	if door_marker:
		return door_marker.global_position
	return global_position


## Player interaction
func interact() -> void:
	emit_signal("interaction_started")

	# Show building menu
	EventBus.emit_signal("show_building_menu", self)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		EventBus.emit_signal("show_interaction_prompt", "Press E to interact")


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		EventBus.emit_signal("hide_interaction_prompt")


## Start moving this building
func start_move() -> void:
	is_being_moved = true
	# Note: Node3D doesn't have modulate - apply material tint to meshes if needed
	_set_mesh_tint(Color(0.7, 0.7, 1.0, 0.8))


## Finish moving
func finish_move() -> void:
	is_being_moved = false
	_set_mesh_tint(Color.WHITE)


## Apply tint to building meshes (3D alternative to modulate)
func _set_mesh_tint(_color: Color) -> void:
	# TODO: Implement mesh material tinting for visual feedback
	# For now, visual feedback is handled by selection state
	pass


## Select/deselect for editing
func set_selected(selected: bool) -> void:
	is_selected = selected

	# Visual feedback
	if selected:
		# Add outline or highlight
		pass
	else:
		pass


## Get info for UI
func get_display_info() -> Dictionary:
	return {
		"id": building_id,
		"name": building_name,
		"description": description,
		"type": building_type,
		"level": current_level,
		"max_level": max_level,
		"assigned_npc": assigned_npc_id,
		"can_upgrade": current_level < max_level,
		"upgrade_cost": upgrade_costs[current_level - 1] if upgrade_costs.size() > current_level - 1 else {}
	}


## Save/Load
func get_save_data() -> Dictionary:
	return {
		"id": building_id,
		"type": building_type,
		"grid_x": grid_position.x,
		"grid_y": grid_position.y,
		"rotation_y": rotation_degrees.y,
		"level": current_level,
		"assigned_npc": assigned_npc_id
	}


func load_save_data(data: Dictionary) -> void:
	building_id = data.get("id", building_id)
	building_type = data.get("type", building_type)
	grid_position = Vector2i(data.get("grid_x", 0), data.get("grid_y", 0))
	rotation_degrees.y = data.get("rotation_y", 0)
	current_level = data.get("level", 1)
	assigned_npc_id = data.get("assigned_npc", "")

	_update_level_visual()
