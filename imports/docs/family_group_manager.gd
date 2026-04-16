extends Node3D
class_name FamilyGroupManager

## Spawns and manages NPC family groups using shader presets
## Works with FamilyRegistry and CharacterPresets

signal family_spawned(family_id: String, members: Array[Node3D])
signal member_spawned(family_id: String, member_id: String, node: Node3D)
signal family_dismissed(family_id: String)

# Preloaded resources
var character_tint_shader: Shader
var magic_aura_shader: Shader

# Active family groups
var active_families: Dictionary = {}  # family_id -> Array[Node3D]
var active_members: Dictionary = {}   # member_id -> Node3D

# Player save data reference (set by game manager)
var player_unlocked_npcs: Array = []

func _ready():
	# Load shaders
	character_tint_shader = load("res://assets/shaders/characters/character_tint.gdshader")
	magic_aura_shader = load("res://assets/shaders/characters/magic_aura.gdshader")

# =============================================================================
# SPAWN FAMILY GROUP
# =============================================================================

## Spawn an entire family at a position
func spawn_family(family_id: String, center_position: Vector3, radius: float = 3.0) -> Array[Node3D]:
	var family_data = FamilyRegistry.get_family(family_id)
	if family_data.is_empty():
		push_error("Unknown family: " + family_id)
		return []

	var base_model_path = family_data.get("base_model", "")
	var members_data = family_data.get("members", {})
	var spawned: Array[Node3D] = []

	var index = 0
	var total = members_data.size()

	for member_id in members_data:
		var member_data = members_data[member_id]

		# Check if unlocked
		if not _is_member_unlocked(member_data):
			continue

		# Calculate position in circle around center
		var angle = (float(index) / float(total)) * TAU
		var offset = Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		var spawn_pos = center_position + offset

		# Spawn the member
		var node = spawn_member(family_id, member_id, spawn_pos)
		if node:
			spawned.append(node)
			index += 1

	active_families[family_id] = spawned
	family_spawned.emit(family_id, spawned)

	return spawned

## Spawn specific family members only
func spawn_members(family_id: String, member_ids: Array, center_position: Vector3, radius: float = 3.0) -> Array[Node3D]:
	var family_data = FamilyRegistry.get_family(family_id)
	if family_data.is_empty():
		push_error("Unknown family: " + family_id)
		return []

	var spawned: Array[Node3D] = []
	var index = 0
	var total = member_ids.size()

	for member_id in member_ids:
		var angle = (float(index) / float(total)) * TAU
		var offset = Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		var spawn_pos = center_position + offset

		var node = spawn_member(family_id, member_id, spawn_pos)
		if node:
			spawned.append(node)
			index += 1

	return spawned

## Spawn a single family member
func spawn_member(family_id: String, member_id: String, position: Vector3) -> Node3D:
	var family_data = FamilyRegistry.get_family(family_id)
	var member_data = FamilyRegistry.get_member(family_id, member_id)

	if member_data.is_empty():
		push_error("Unknown member: " + member_id + " in family: " + family_id)
		return null

	# Load base model
	var model_path = family_data.get("base_model", "")
	if not ResourceLoader.exists(model_path):
		push_error("Model not found: " + model_path)
		return null

	var model_scene = load(model_path)
	var model_instance = model_scene.instantiate()

	# Set position
	model_instance.position = position
	model_instance.name = member_data.get("name", member_id).replace(" ", "_")

	# Apply tint shader
	var tint_preset = member_data.get("tint_preset", "")
	if tint_preset != "":
		_apply_tint_to_model(model_instance, tint_preset)

	# Apply aura if specified
	var aura_preset = member_data.get("aura_preset")
	if aura_preset != null and aura_preset != "":
		_add_aura_to_model(model_instance, aura_preset)

	# Add to scene
	add_child(model_instance)
	active_members[member_id] = model_instance

	# Store metadata
	model_instance.set_meta("family_id", family_id)
	model_instance.set_meta("member_id", member_id)
	model_instance.set_meta("member_data", member_data)

	member_spawned.emit(family_id, member_id, model_instance)

	return model_instance

# =============================================================================
# SHADER APPLICATION
# =============================================================================

func _apply_tint_to_model(model: Node3D, preset_name: String):
	# Find all MeshInstance3D children and apply shader
	_apply_shader_recursive(model, preset_name)

func _apply_shader_recursive(node: Node, preset_name: String):
	if node is MeshInstance3D:
		var mesh_instance = node as MeshInstance3D

		# Create new shader material
		var mat = ShaderMaterial.new()
		mat.shader = character_tint_shader

		# Get original texture if exists
		var original_mat = mesh_instance.get_active_material(0)
		if original_mat and original_mat is StandardMaterial3D:
			var std_mat = original_mat as StandardMaterial3D
			if std_mat.albedo_texture:
				mat.set_shader_parameter("albedo_texture", std_mat.albedo_texture)

		# Apply preset
		CharacterPresets.apply_tint_preset(mat, preset_name)

		mesh_instance.material_override = mat

	# Recurse into children
	for child in node.get_children():
		_apply_shader_recursive(child, preset_name)

func _add_aura_to_model(model: Node3D, aura_preset: String):
	# Find the first MeshInstance3D to duplicate for aura
	var mesh_instance = _find_first_mesh(model)
	if not mesh_instance:
		return

	# Create aura mesh (slightly larger duplicate)
	var aura_mesh = MeshInstance3D.new()
	aura_mesh.name = "Aura"
	aura_mesh.mesh = mesh_instance.mesh
	aura_mesh.scale = Vector3(1.15, 1.15, 1.15)

	# Create aura shader material
	var aura_mat = ShaderMaterial.new()
	aura_mat.shader = magic_aura_shader
	CharacterPresets.apply_aura_preset(aura_mat, aura_preset)

	aura_mesh.material_override = aura_mat

	# Add as child of model
	model.add_child(aura_mesh)

func _find_first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D

	for child in node.get_children():
		var result = _find_first_mesh(child)
		if result:
			return result

	return null

# =============================================================================
# FAMILY MANAGEMENT
# =============================================================================

## Dismiss (remove) an entire family
func dismiss_family(family_id: String):
	if not active_families.has(family_id):
		return

	for member in active_families[family_id]:
		if is_instance_valid(member):
			member.queue_free()

	active_families.erase(family_id)
	family_dismissed.emit(family_id)

## Dismiss a specific member
func dismiss_member(member_id: String):
	if active_members.has(member_id):
		var member = active_members[member_id]
		if is_instance_valid(member):
			member.queue_free()
		active_members.erase(member_id)

## Get active member node
func get_member_node(member_id: String) -> Node3D:
	return active_members.get(member_id, null)

## Check if member is currently spawned
func is_member_active(member_id: String) -> bool:
	return active_members.has(member_id) and is_instance_valid(active_members[member_id])

## Dismiss all families
func dismiss_all():
	for family_id in active_families.keys():
		dismiss_family(family_id)
	active_members.clear()

# =============================================================================
# UNLOCK CHECKING
# =============================================================================

func _is_member_unlocked(member_data: Dictionary) -> bool:
	if member_data.get("unlocked_by_default", false):
		return true

	# Check player save data for unlocked NPCs
	var member_name = member_data.get("name", "")
	return player_unlocked_npcs.has(member_name)

## Update unlocked NPCs list (call from save system)
func update_unlocked_npcs(unlocked: Array):
	player_unlocked_npcs = unlocked

# =============================================================================
# QUEST INTEGRATION
# =============================================================================

## Spawn family for a quest
func spawn_for_quest(quest_data: Dictionary, center_position: Vector3) -> Array[Node3D]:
	var family_id = quest_data.get("family", "")
	if family_id == "":
		push_error("Quest has no family defined")
		return []

	var required = quest_data.get("required_members", [])
	var optional = quest_data.get("optional_members", [])

	# Combine required and available optional members
	var to_spawn = required.duplicate()
	for member_id in optional:
		if _is_member_unlocked(FamilyRegistry.get_member(family_id, member_id)):
			to_spawn.append(member_id)

	return spawn_members(family_id, to_spawn, center_position)

## Check if quest family requirements are met
func can_start_quest(quest_data: Dictionary) -> bool:
	var family_id = quest_data.get("family", "")
	var required = quest_data.get("required_members", [])

	for member_id in required:
		var member_data = FamilyRegistry.get_member(family_id, member_id)
		if not _is_member_unlocked(member_data):
			return false

	return true
