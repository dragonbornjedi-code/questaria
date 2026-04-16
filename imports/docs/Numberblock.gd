extends Node3D
class_name Numberblock
## Stackable number entities that combine like Numberblocks TV show
## 5 + 5 = 10, blocks physically merge

signal combined(result_value: int)
signal split(values: Array[int])
signal selected
signal deselected

@export var value: int = 1:
	set(v):
		value = clampi(v, 1, 100)
		_update_appearance()

@export var block_color: Color = Color.RED
@export var is_combinable := true
@export var is_splittable := true

# Visual components
var mesh_instance: MeshInstance3D
var label_3d: Label3D
var collision_shape: CollisionShape3D

# State
var is_selected := false
var is_animating := false

# Block colors by value (Numberblocks style)
const VALUE_COLORS := {
	1: Color(1.0, 0.2, 0.2),      # Red (One)
	2: Color(1.0, 0.5, 0.0),      # Orange (Two)
	3: Color(1.0, 1.0, 0.0),      # Yellow (Three)
	4: Color(0.0, 0.8, 0.0),      # Green (Four)
	5: Color(0.0, 0.8, 1.0),      # Cyan (Five)
	6: Color(0.0, 0.4, 1.0),      # Blue (Six)
	7: Color(0.5, 0.0, 1.0),      # Purple (Seven)
	8: Color(1.0, 0.4, 0.7),      # Pink (Eight)
	9: Color(0.0, 0.6, 0.6),      # Teal (Nine)
	10: Color(1.0, 0.84, 0.0),    # Gold (Ten)
}


func _ready() -> void:
	_setup_visuals()
	_update_appearance()


func _setup_visuals() -> void:
	"""Create the visual representation of the Numberblock."""
	# Create mesh
	mesh_instance = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(1, 1, 1)
	mesh_instance.mesh = box
	add_child(mesh_instance)

	# Create material
	var material = StandardMaterial3D.new()
	material.albedo_color = block_color
	mesh_instance.material_override = material

	# Create label showing the number
	label_3d = Label3D.new()
	label_3d.text = str(value)
	label_3d.font_size = 64
	label_3d.position = Vector3(0, 0, 0.51)
	label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label_3d)

	# Create collision for interaction
	var static_body = StaticBody3D.new()
	collision_shape = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(1, 1, 1)
	collision_shape.shape = box_shape
	static_body.add_child(collision_shape)
	add_child(static_body)


func _update_appearance() -> void:
	"""Update visuals based on current value."""
	if not is_inside_tree():
		return

	# Update color
	block_color = VALUE_COLORS.get(value, Color.WHITE)
	if mesh_instance and mesh_instance.material_override:
		mesh_instance.material_override.albedo_color = block_color

	# Update label
	if label_3d:
		label_3d.text = str(value)

	# Update size based on value (stack vertically for larger numbers)
	_update_block_stack()


func _update_block_stack() -> void:
	"""Create stacked block appearance for values > 1."""
	if not mesh_instance:
		return

	# For simplicity, just scale vertically
	# In a full implementation, you'd create multiple cube meshes stacked
	var height = min(value, 10)  # Cap visual height at 10
	mesh_instance.scale = Vector3(1, height * 0.5, 1)
	mesh_instance.position.y = height * 0.25


func combine_with(other: Numberblock) -> Numberblock:
	"""Combine this Numberblock with another, returning the result."""
	if not is_combinable or not other.is_combinable:
		return null

	if is_animating or other.is_animating:
		return null

	var new_value = value + other.value

	# Create new Numberblock with combined value
	var result = Numberblock.new()
	result.value = new_value
	result.position = (position + other.position) / 2

	# Animate combination
	await _animate_combine(other, result)

	combined.emit(new_value)

	# Remove originals
	queue_free()
	other.queue_free()

	return result


func split_into(parts: Array[int]) -> Array[Numberblock]:
	"""Split this Numberblock into multiple smaller ones."""
	if not is_splittable:
		return []

	var sum = 0
	for part in parts:
		sum += part

	if sum != value:
		push_error("[Numberblock] Split parts don't equal value: %s != %d" % [parts, value])
		return []

	var results: Array[Numberblock] = []
	var offset := 0.0

	for part_value in parts:
		var new_block = Numberblock.new()
		new_block.value = part_value
		new_block.position = position + Vector3(offset, 0, 0)
		results.append(new_block)
		offset += 1.5

	split.emit(parts)

	# Animate split
	await _animate_split(results)

	queue_free()

	return results


func _animate_combine(other: Numberblock, result: Numberblock) -> void:
	"""Animate two blocks combining."""
	is_animating = true
	other.is_animating = true

	var tween = create_tween()
	tween.set_parallel(true)

	# Move both blocks toward center
	var center = (position + other.position) / 2
	tween.tween_property(self, "position", center, 0.3)
	tween.tween_property(other, "position", center, 0.3)

	# Scale down
	tween.tween_property(self, "scale", Vector3(0.5, 0.5, 0.5), 0.3)
	tween.tween_property(other, "scale", Vector3(0.5, 0.5, 0.5), 0.3)

	await tween.finished

	# Flash effect on result
	if result.mesh_instance and result.mesh_instance.material_override:
		var flash_tween = create_tween()
		flash_tween.tween_property(
			result.mesh_instance.material_override,
			"emission_energy",
			2.0,
			0.2
		)
		flash_tween.tween_property(
			result.mesh_instance.material_override,
			"emission_energy",
			0.0,
			0.3
		)


func _animate_split(parts: Array[Numberblock]) -> void:
	"""Animate block splitting into parts."""
	is_animating = true

	# Scale down original
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector3(0.1, 0.1, 0.1), 0.2)
	await tween.finished

	# Pop in the new parts
	for i in range(parts.size()):
		var part = parts[i]
		part.scale = Vector3(0.1, 0.1, 0.1)
		var pop_tween = part.create_tween()
		pop_tween.tween_property(part, "scale", Vector3(1, 1, 1), 0.2).set_delay(i * 0.1)


func select() -> void:
	"""Select this Numberblock for interaction."""
	is_selected = true
	selected.emit()

	# Visual feedback
	if mesh_instance and mesh_instance.material_override:
		mesh_instance.material_override.emission_enabled = true
		mesh_instance.material_override.emission = block_color
		mesh_instance.material_override.emission_energy = 0.5


func deselect() -> void:
	"""Deselect this Numberblock."""
	is_selected = false
	deselected.emit()

	# Remove visual feedback
	if mesh_instance and mesh_instance.material_override:
		mesh_instance.material_override.emission_enabled = false


func get_factors() -> Array[int]:
	"""Get all factors of this Numberblock's value."""
	var factors: Array[int] = []
	for i in range(1, value + 1):
		if value % i == 0:
			factors.append(i)
	return factors


func can_split_into(parts: Array[int]) -> bool:
	"""Check if this block can split into the given parts."""
	if not is_splittable:
		return false

	var sum = 0
	for part in parts:
		sum += part

	return sum == value
