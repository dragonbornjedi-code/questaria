extends CanvasLayer
class_name TutorialUI
## TutorialUI - Visual overlay for tutorial guidance
##
## DESIGN FOR A 6-YEAR-OLD:
## - Big, friendly text
## - Colorful arrows pointing to things
## - Celebration effects
## - Simple, clear instructions
## - Dragon mascot speaking

@onready var panel: PanelContainer = $Panel
@onready var instruction_label: Label = $Panel/VBox/InstructionLabel
@onready var arrow: TextureRect = $Arrow
@onready var highlight: ColorRect = $Highlight
@onready var skip_button: Button = $Panel/VBox/SkipButton
@onready var dragon_icon: TextureRect = $Panel/VBox/DragonIcon
@onready var progress_bar: ProgressBar = $Panel/VBox/ProgressBar
@onready var celebration_particles: GPUParticles2D = $CelebrationParticles

## Arrow textures for different directions
var arrow_textures := {
	"up": preload("res://assets/ui/arrow_up.png") if ResourceLoader.exists("res://assets/ui/arrow_up.png") else null,
	"down": preload("res://assets/ui/arrow_down.png") if ResourceLoader.exists("res://assets/ui/arrow_down.png") else null,
	"left": preload("res://assets/ui/arrow_left.png") if ResourceLoader.exists("res://assets/ui/arrow_left.png") else null,
	"right": preload("res://assets/ui/arrow_right.png") if ResourceLoader.exists("res://assets/ui/arrow_right.png") else null,
}

var current_highlight_target: Node = null
var tween: Tween = null


func _ready() -> void:
	# Register with TutorialManager
	if TutorialManager:
		TutorialManager.tutorial_ui = self
		TutorialManager.tutorial_started.connect(_on_tutorial_started)
		TutorialManager.tutorial_completed.connect(_on_tutorial_completed)

	# Setup UI
	if skip_button:
		skip_button.pressed.connect(_on_skip_pressed)

	# Start hidden
	hide_tutorial()


func show_step(step) -> void:
	"""Display a tutorial step."""
	visible = true

	# Update instruction text
	if instruction_label:
		instruction_label.text = step.instruction
		# Animate text appearance
		instruction_label.modulate.a = 0.0
		var text_tween := create_tween()
		text_tween.tween_property(instruction_label, "modulate:a", 1.0, 0.3)

	# Show/position arrow
	_update_arrow(step.arrow_direction, step.highlight_target)

	# Show highlight on target
	_update_highlight(step.highlight_target)

	# Pulse the panel for attention
	_pulse_panel()


func hide_tutorial() -> void:
	"""Hide the tutorial overlay."""
	visible = false
	if arrow:
		arrow.visible = false
	if highlight:
		highlight.visible = false
	current_highlight_target = null


func _update_arrow(direction: String, target_path: String) -> void:
	"""Position and show the directional arrow."""
	if not arrow:
		return

	if direction == "none" or direction.is_empty():
		arrow.visible = false
		return

	# Set arrow texture based on direction
	if arrow_textures.has(direction) and arrow_textures[direction]:
		arrow.texture = arrow_textures[direction]

	arrow.visible = true

	# If we have a target, position arrow near it
	if not target_path.is_empty():
		var target := _find_target(target_path)
		if target:
			var target_pos := _get_screen_position(target)
			_position_arrow_near(target_pos, direction)
		else:
			# Default to center of screen
			arrow.position = Vector2(get_viewport().get_visible_rect().size / 2)
	else:
		# Center the arrow
		arrow.position = Vector2(get_viewport().get_visible_rect().size / 2)

	# Animate arrow bouncing
	_animate_arrow(direction)


func _update_highlight(target_path: String) -> void:
	"""Highlight a UI element or world object."""
	if not highlight:
		return

	if target_path.is_empty():
		highlight.visible = false
		current_highlight_target = null
		return

	var target := _find_target(target_path)
	if not target:
		highlight.visible = false
		return

	current_highlight_target = target
	highlight.visible = true

	# Position highlight over target
	if target is Control:
		highlight.global_position = target.global_position
		highlight.size = target.size
	elif target is Node3D:
		# For 3D objects, we'll show highlight in center with fixed size
		highlight.size = Vector2(100, 100)
		highlight.position = get_viewport().get_visible_rect().size / 2 - highlight.size / 2

	# Animate highlight pulsing
	_animate_highlight()


func _find_target(target_path: String) -> Node:
	"""Find a node by path (searches common locations)."""
	# Try direct path from root
	var target := get_tree().root.get_node_or_null(target_path)
	if target:
		return target

	# Try from current scene
	var scene := get_tree().current_scene
	if scene:
		target = scene.get_node_or_null(target_path)
		if target:
			return target

	# Search by name
	target = _find_by_name(get_tree().root, target_path.get_file())

	return target


func _find_by_name(node: Node, name: String) -> Node:
	"""Recursively search for a node by name."""
	if node.name == name:
		return node

	for child in node.get_children():
		var found := _find_by_name(child, name)
		if found:
			return found

	return null


func _get_screen_position(node: Node) -> Vector2:
	"""Get screen position of a node (works for 2D and 3D)."""
	if node is Control:
		return node.global_position + node.size / 2
	elif node is Node2D:
		return node.global_position
	elif node is Node3D:
		# Project 3D position to screen
		var camera := get_viewport().get_camera_3d()
		if camera:
			return camera.unproject_position(node.global_position)

	return get_viewport().get_visible_rect().size / 2


func _position_arrow_near(target_pos: Vector2, direction: String) -> void:
	"""Position arrow near a target based on direction."""
	var offset := 60.0

	match direction:
		"up":
			arrow.position = target_pos + Vector2(0, offset)
		"down":
			arrow.position = target_pos - Vector2(0, offset + arrow.size.y)
		"left":
			arrow.position = target_pos + Vector2(offset, 0)
		"right":
			arrow.position = target_pos - Vector2(offset + arrow.size.x, 0)


func _animate_arrow(direction: String) -> void:
	"""Make the arrow bounce to draw attention."""
	if tween:
		tween.kill()

	tween = create_tween().set_loops()

	var bounce_amount := 10.0
	var original_pos := arrow.position

	match direction:
		"up", "down":
			tween.tween_property(arrow, "position:y", original_pos.y - bounce_amount, 0.4)
			tween.tween_property(arrow, "position:y", original_pos.y, 0.4)
		"left", "right":
			tween.tween_property(arrow, "position:x", original_pos.x - bounce_amount, 0.4)
			tween.tween_property(arrow, "position:x", original_pos.x, 0.4)


func _animate_highlight() -> void:
	"""Pulse the highlight to draw attention."""
	if not highlight:
		return

	var pulse_tween := create_tween().set_loops()
	pulse_tween.tween_property(highlight, "modulate:a", 0.3, 0.5)
	pulse_tween.tween_property(highlight, "modulate:a", 0.7, 0.5)


func _pulse_panel() -> void:
	"""Subtle pulse on the instruction panel."""
	if not panel:
		return

	var pulse := create_tween()
	panel.modulate = Color(1.2, 1.2, 1.0)  # Slight glow
	pulse.tween_property(panel, "modulate", Color.WHITE, 0.5)


func play_celebration(celebration_type: String) -> void:
	"""Play celebration effects."""
	if celebration_particles:
		match celebration_type:
			"small":
				celebration_particles.amount = 10
				celebration_particles.emitting = true
			"medium":
				celebration_particles.amount = 30
				celebration_particles.emitting = true
			"big":
				celebration_particles.amount = 50
				celebration_particles.emitting = true

	# Screen flash for big celebrations
	if celebration_type == "big":
		var flash := ColorRect.new()
		flash.color = Color(1, 1, 0, 0.3)  # Yellow flash
		flash.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(flash)

		var flash_tween := create_tween()
		flash_tween.tween_property(flash, "color:a", 0.0, 0.5)
		flash_tween.tween_callback(flash.queue_free)


func _on_skip_pressed() -> void:
	"""Handle skip button press."""
	if TutorialManager:
		TutorialManager.skip_tutorial()


func _on_tutorial_started(_tutorial_id: String) -> void:
	"""Tutorial started - show UI."""
	visible = true


func _on_tutorial_completed(_tutorial_id: String) -> void:
	"""Tutorial finished - celebrate and hide."""
	play_celebration("big")
	await get_tree().create_timer(1.5).timeout
	hide_tutorial()


func _process(_delta: float) -> void:
	# Keep highlight following moving targets
	if current_highlight_target and is_instance_valid(current_highlight_target):
		if current_highlight_target is Control:
			highlight.global_position = current_highlight_target.global_position
		elif current_highlight_target is Node3D:
			var camera := get_viewport().get_camera_3d()
			if camera:
				var screen_pos := camera.unproject_position(current_highlight_target.global_position)
				highlight.position = screen_pos - highlight.size / 2
