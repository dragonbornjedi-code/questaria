extends CanvasLayer
class_name CelebrationManager
## Handles celebration effects: particles, floating text, screen flash
## Connects to GameManager and QuestManager signals

@onready var flash_rect: ColorRect = $FlashRect
@onready var floating_text_container: Control = $FloatingTextContainer
@onready var particles_3d_spawner: Node3D = $Particles3DSpawner

# Preload floating text scene
var floating_text_scene: PackedScene

# Colors for different celebration types
const COLORS := {
	"xp": Color(0.3, 0.7, 1.0),      # Blue
	"gold": Color(1.0, 0.85, 0.0),    # Gold
	"level_up": Color(1.0, 0.5, 0.0), # Orange
	"quest": Color(0.2, 0.9, 0.3),    # Green
}


func _ready() -> void:
	# Setup flash rect
	if not flash_rect:
		flash_rect = ColorRect.new()
		flash_rect.name = "FlashRect"
		flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash_rect.color = Color(1, 1, 1, 0)
		flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(flash_rect)

	# Setup floating text container
	if not floating_text_container:
		floating_text_container = Control.new()
		floating_text_container.name = "FloatingTextContainer"
		floating_text_container.set_anchors_preset(Control.PRESET_FULL_RECT)
		floating_text_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(floating_text_container)

	# Connect to signals
	if GameManager:
		GameManager.xp_changed.connect(_on_xp_changed)
		GameManager.gold_changed.connect(_on_gold_changed)
		GameManager.level_up.connect(_on_level_up)

	if QuestManager:
		QuestManager.quest_completed.connect(_on_quest_completed)


func _on_xp_changed(new_xp: int, level: int) -> void:
	# Calculate XP gained (rough estimate based on recent change)
	pass  # XP changes tracked separately


func _on_gold_changed(new_amount: int) -> void:
	# Gold changes tracked via quest completion
	pass


func _on_level_up(new_level: int) -> void:
	"""Big celebration for level up!"""
	# Screen flash
	flash_screen(COLORS["level_up"], 0.5)

	# Big floating text
	spawn_floating_text("LEVEL UP!", COLORS["level_up"], 1.5, Vector2(0.5, 0.3))
	spawn_floating_text("Level %d!" % new_level, COLORS["level_up"], 1.2, Vector2(0.5, 0.4))

	# Particles (if 3D spawner exists)
	if particles_3d_spawner:
		spawn_celebration_particles("level_up")


func _on_quest_completed(quest_id: String, rewards: Dictionary) -> void:
	"""Celebrate quest completion with rewards display."""
	var xp: int = rewards.get("xp", 0)
	var gold: int = rewards.get("gold", 0)

	# Quick flash
	flash_screen(COLORS["quest"], 0.2)

	# Floating rewards text
	var center := Vector2(0.5, 0.4)
	spawn_floating_text("Quest Complete!", COLORS["quest"], 1.3, center)

	if xp > 0:
		await get_tree().create_timer(0.2).timeout
		spawn_floating_text("+%d XP" % xp, COLORS["xp"], 1.0, center + Vector2(0, 0.08))

	if gold > 0:
		await get_tree().create_timer(0.3).timeout
		spawn_floating_text("+%d Gold" % gold, COLORS["gold"], 1.0, center + Vector2(0, 0.16))


func flash_screen(color: Color, duration: float = 0.3) -> void:
	"""Flash the screen with a color overlay."""
	if not flash_rect:
		return

	flash_rect.color = Color(color.r, color.g, color.b, 0.4)

	var tween := create_tween()
	tween.tween_property(flash_rect, "color:a", 0.0, duration)


func spawn_floating_text(text: String, color: Color, scale: float = 1.0, screen_pos: Vector2 = Vector2(0.5, 0.5)) -> void:
	"""Spawn floating text that rises and fades."""
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", int(32 * scale))
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	floating_text_container.add_child(label)

	# Position based on screen percentage
	await get_tree().process_frame
	var viewport_size := get_viewport().get_visible_rect().size
	label.position = Vector2(
		viewport_size.x * screen_pos.x - label.size.x / 2,
		viewport_size.y * screen_pos.y
	)

	# Animate: rise up and fade out
	var start_pos := label.position
	var end_pos := start_pos - Vector2(0, 100)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position", end_pos, 1.5).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 1.5).set_delay(0.5)

	# Clean up
	await tween.finished
	label.queue_free()


func spawn_celebration_particles(type: String) -> void:
	"""Spawn 3D particles at player position (if available)."""
	if not particles_3d_spawner:
		return

	# Get player position
	var player := get_tree().get_first_node_in_group("player")
	if not player:
		return

	# Create GPU particles
	var particles := GPUParticles3D.new()
	particles.position = player.global_position + Vector3(0, 2, 0)
	particles.amount = 50
	particles.lifetime = 1.5
	particles.one_shot = true
	particles.explosiveness = 0.9

	# Create particle material
	var mat := ParticleProcessMaterial.new()
	mat.direction = Vector3(0, 1, 0)
	mat.spread = 45.0
	mat.initial_velocity_min = 5.0
	mat.initial_velocity_max = 10.0
	mat.gravity = Vector3(0, -5, 0)
	mat.scale_min = 0.1
	mat.scale_max = 0.3

	# Color based on type
	match type:
		"level_up":
			mat.color = COLORS["level_up"]
		"quest":
			mat.color = COLORS["quest"]
		_:
			mat.color = Color.WHITE

	particles.process_material = mat

	# Simple mesh for particles
	var mesh := SphereMesh.new()
	mesh.radius = 0.1
	mesh.height = 0.2
	particles.draw_pass_1 = mesh

	particles_3d_spawner.add_child(particles)
	particles.emitting = true

	# Clean up after particles finish
	await get_tree().create_timer(2.0).timeout
	particles.queue_free()


## Manual trigger methods for testing or external calls
func celebrate_xp(amount: int) -> void:
	spawn_floating_text("+%d XP" % amount, COLORS["xp"], 1.0, Vector2(0.7, 0.1))


func celebrate_gold(amount: int) -> void:
	spawn_floating_text("+%d Gold" % amount, COLORS["gold"], 1.0, Vector2(0.8, 0.1))
