extends Node3D
class_name MountAnimator
## Mount Animation Controller - Handles all 6 mount animations
## Phoenix, Dragon, Charizard, Pegasus, Griffin, Nimbus

signal mount_animation_started(anim_name: String)
signal mount_animation_finished(anim_name: String)

@export var animation_player: AnimationPlayer
@export var animation_tree: AnimationTree

## Reference to player for state
var player: PlayerController

## Current mount visual
var mount_mesh: Node3D
var mount_type: int = 0  # PlayerController.MountType

## Animation state
var current_anim := "idle"
var flight_blend := 0.0  # 0 = hover, 1 = fast flight

## Mount-specific animation sets
const MOUNT_ANIMATIONS := {
	# Phoenix
	1: {
		"idle": "phoenix_hover",
		"fly": "phoenix_fly",
		"fast": "phoenix_fast",
		"summon": "phoenix_appear",
		"dismiss": "phoenix_vanish",
		"ability": "phoenix_fire",
		"turn_left": "phoenix_bank_left",
		"turn_right": "phoenix_bank_right"
	},
	# Dragon
	2: {
		"idle": "dragon_hover",
		"fly": "dragon_fly",
		"fast": "dragon_fast",
		"summon": "dragon_appear",
		"dismiss": "dragon_vanish",
		"ability": "dragon_breath",
		"turn_left": "dragon_bank_left",
		"turn_right": "dragon_bank_right"
	},
	# Charizard
	3: {
		"idle": "charizard_hover",
		"fly": "charizard_fly",
		"fast": "charizard_fast",
		"summon": "charizard_appear",
		"dismiss": "charizard_vanish",
		"ability": "charizard_flamethrower",
		"turn_left": "charizard_bank_left",
		"turn_right": "charizard_bank_right"
	},
	# Pegasus
	4: {
		"idle": "pegasus_hover",
		"fly": "pegasus_gallop",
		"fast": "pegasus_dash",
		"summon": "pegasus_appear",
		"dismiss": "pegasus_vanish",
		"ability": "pegasus_boost",
		"turn_left": "pegasus_bank_left",
		"turn_right": "pegasus_bank_right"
	},
	# Griffin
	5: {
		"idle": "griffin_hover",
		"fly": "griffin_fly",
		"fast": "griffin_dive",
		"summon": "griffin_appear",
		"dismiss": "griffin_vanish",
		"ability": "griffin_screech",
		"turn_left": "griffin_bank_left",
		"turn_right": "griffin_bank_right"
	},
	# Nimbus (Flying Cloud)
	6: {
		"idle": "nimbus_float",
		"fly": "nimbus_cruise",
		"fast": "nimbus_zoom",
		"summon": "nimbus_appear",
		"dismiss": "nimbus_poof",
		"ability": "nimbus_sparkle",
		"turn_left": "nimbus_tilt_left",
		"turn_right": "nimbus_tilt_right"
	}
}

## Special effects per mount
const MOUNT_EFFECTS := {
	1: {"trail": "fire_trail", "particles": "phoenix_embers"},
	2: {"trail": "smoke_trail", "particles": "dragon_scales"},
	3: {"trail": "fire_trail", "particles": "char_sparks"},
	4: {"trail": "light_trail", "particles": "pegasus_feathers"},
	5: {"trail": "wind_trail", "particles": "griffin_feathers"},
	6: {"trail": "cloud_trail", "particles": "nimbus_sparkles"}
}


func _ready() -> void:
	# Connect to mount events
	EventBus.mount_summoned.connect(_on_mount_summoned)
	EventBus.mount_dismissed.connect(_on_mount_dismissed)
	EventBus.mount_ability_used.connect(_on_mount_ability_used)
	EventBus.spawn_mount_visual.connect(_on_spawn_mount_visual)


func _process(delta: float) -> void:
	if not mount_mesh or mount_type == 0:
		return

	_update_flight_animation(delta)
	_update_banking(delta)
	_update_effects(delta)


func _on_spawn_mount_visual(type: int, _mount_name: String) -> void:
	mount_type = type
	_spawn_mount_mesh(type)


func _spawn_mount_mesh(type: int) -> void:
	# Get mount scene path
	var mount_name := _get_mount_name(type).to_lower().replace(" ", "_")
	var scene_path := "res://scenes/mounts/%s.tscn" % mount_name

	# Load and instantiate mount
	if ResourceLoader.exists(scene_path):
		var mount_scene := load(scene_path) as PackedScene
		if mount_scene:
			mount_mesh = mount_scene.instantiate()
			add_child(mount_mesh)

			# Get animation components
			animation_player = mount_mesh.get_node_or_null("AnimationPlayer")
			animation_tree = mount_mesh.get_node_or_null("AnimationTree")

			# Play summon animation
			play_animation("summon")
	else:
		# Fallback - create placeholder
		_create_placeholder_mount(type)


func _create_placeholder_mount(type: int) -> void:
	mount_mesh = Node3D.new()
	mount_mesh.name = "MountPlaceholder"

	# Create simple mesh based on type
	var mesh_instance := MeshInstance3D.new()

	match type:
		6:  # Nimbus - cloud shape
			var sphere := SphereMesh.new()
			sphere.radius = 1.5
			sphere.height = 0.8
			mesh_instance.mesh = sphere
			mesh_instance.scale = Vector3(1.5, 0.5, 1.0)
		_:  # Other mounts - bird-like shape
			var capsule := CapsuleMesh.new()
			capsule.radius = 0.5
			capsule.height = 2.0
			mesh_instance.mesh = capsule
			mesh_instance.rotation_degrees.x = 90

	# Set color based on mount
	var material := StandardMaterial3D.new()
	material.albedo_color = _get_mount_color(type)
	mesh_instance.material_override = material

	mount_mesh.add_child(mesh_instance)
	add_child(mount_mesh)


func _get_mount_color(type: int) -> Color:
	match type:
		1: return Color(1.0, 0.4, 0.1)  # Phoenix - orange/fire
		2: return Color(0.2, 0.6, 0.2)  # Dragon - green
		3: return Color(1.0, 0.5, 0.2)  # Charizard - orange
		4: return Color(1.0, 1.0, 1.0)  # Pegasus - white
		5: return Color(0.6, 0.4, 0.2)  # Griffin - brown
		6: return Color(1.0, 0.9, 0.5)  # Nimbus - golden/cloud
		_: return Color.WHITE


func _get_mount_name(type: int) -> String:
	match type:
		1: return "Phoenix"
		2: return "Dragon"
		3: return "Charizard"
		4: return "Pegasus"
		5: return "Griffin"
		6: return "Flying Nimbus"
		_: return "Unknown"


func _on_mount_summoned(type: int, _mount_name: String) -> void:
	mount_type = type
	play_animation("fly")


func _on_mount_dismissed(_type: int) -> void:
	play_animation("dismiss")
	await get_tree().create_timer(0.5).timeout
	_cleanup_mount()


func _on_mount_ability_used(ability: String, type: int) -> void:
	if type == mount_type:
		play_animation("ability")


func play_animation(anim_key: String) -> void:
	if mount_type == 0:
		return

	var anims: Dictionary = MOUNT_ANIMATIONS.get(mount_type, {})
	var anim_name: String = anims.get(anim_key, "idle")

	if anim_name == current_anim:
		return

	current_anim = anim_name
	emit_signal("mount_animation_started", anim_name)

	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)
	elif animation_tree:
		var state_machine = animation_tree.get("parameters/playback")
		if state_machine:
			state_machine.travel(anim_name)


func _update_flight_animation(delta: float) -> void:
	if not player:
		return

	# Determine flight intensity
	var speed := player.velocity.length()
	var max_speed := player.flight_fast_speed
	var target_blend: float = clamp(speed / max_speed, 0.0, 1.0)

	flight_blend = lerp(flight_blend, target_blend, 5.0 * delta)

	# Switch between hover/fly/fast based on speed
	if flight_blend < 0.1:
		play_animation("idle")
	elif flight_blend < 0.7:
		play_animation("fly")
	else:
		play_animation("fast")


func _update_banking(delta: float) -> void:
	if not mount_mesh or not player:
		return

	# Bank into turns
	var turn_amount := 0.0
	if player.velocity.length() > 0.5:
		var move_dir := player.velocity.normalized()
		var facing := -mount_mesh.global_transform.basis.z
		turn_amount = facing.cross(move_dir).y

	# Apply banking rotation
	var target_roll := turn_amount * 30.0  # Max 30 degree bank
	mount_mesh.rotation.z = lerp(mount_mesh.rotation.z, deg_to_rad(target_roll), 5.0 * delta)

	# Pitch based on vertical movement
	var pitch_amount := player.velocity.y / player.flight_vertical_speed
	var target_pitch := pitch_amount * -20.0  # Nose up when climbing
	mount_mesh.rotation.x = lerp(mount_mesh.rotation.x, deg_to_rad(target_pitch), 5.0 * delta)


func _update_effects(_delta: float) -> void:
	if mount_type == 0:
		return

	# Trigger trail effects based on speed
	var effects: Dictionary = MOUNT_EFFECTS.get(mount_type, {})
	if flight_blend > 0.3:
		# Enable trail
		_set_trail_visible(true)
	else:
		_set_trail_visible(false)


func _set_trail_visible(visible: bool) -> void:
	if mount_mesh:
		var trail = mount_mesh.get_node_or_null("Trail")
		if trail:
			trail.visible = visible


func _cleanup_mount() -> void:
	if mount_mesh:
		mount_mesh.queue_free()
		mount_mesh = null
	mount_type = 0
	animation_player = null
	animation_tree = null


## Get current mount position for player riding
func get_rider_position() -> Vector3:
	if mount_mesh:
		var seat = mount_mesh.get_node_or_null("RiderSeat")
		if seat:
			return seat.global_position
	return global_position + Vector3.UP * 0.5


## Special animation for Nimbus cloud wobble
func apply_nimbus_wobble(delta: float) -> void:
	if mount_type != 6 or not mount_mesh:
		return

	# Gentle floating wobble
	var time: float = Time.get_ticks_msec() / 1000.0
	mount_mesh.position.y = sin(time * 2.0) * 0.1
	mount_mesh.rotation.z = sin(time * 1.5) * 0.05
