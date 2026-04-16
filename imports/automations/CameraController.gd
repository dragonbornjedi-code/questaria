extends Node3D
class_name CameraController
## Camera Controller with SM64 orbit + OoT lock-on targeting

@export_group("Orbit Camera")
@export var mouse_sensitivity := 0.003
@export var controller_sensitivity := 2.0
@export var min_pitch := -60.0
@export var max_pitch := 60.0
@export var default_distance := 8.0
@export var min_distance := 3.0
@export var max_distance := 15.0
@export var zoom_speed := 2.0

@export_group("Lock-On")
@export var lock_on_lerp_speed := 8.0
@export var lock_on_height_offset := 1.5
@export var lock_on_distance := 6.0

@export_group("References")
@export var player: CharacterBody3D
@export var spring_arm: SpringArm3D
@export var camera: Camera3D

var pitch := 0.0
var yaw := 0.0
var current_distance: float

# Lock-on state (read from player)
var _player_controller: PlayerController


func _ready() -> void:
	current_distance = default_distance
	if spring_arm:
		spring_arm.spring_length = current_distance

	# Get player controller reference
	if player and player is PlayerController:
		_player_controller = player as PlayerController


func _process(delta: float) -> void:
	if not player:
		return

	# Follow player position
	global_position = player.global_position

	# Check lock-on state from player
	var is_locked := false
	var lock_target: Node3D = null

	if _player_controller:
		is_locked = _player_controller.is_locked_on
		lock_target = _player_controller.lock_on_target

	if is_locked and lock_target:
		_handle_lock_on_camera(delta, lock_target)
	else:
		_handle_orbit_camera(delta)

	# Apply rotation
	rotation = Vector3(pitch, yaw, 0)


func _handle_orbit_camera(delta: float) -> void:
	# Controller input for camera
	var look_input := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	yaw -= look_input.x * controller_sensitivity * delta
	pitch -= look_input.y * controller_sensitivity * delta
	pitch = clamp(pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))

	# Zoom with triggers or scroll
	if Input.is_action_pressed("zoom_in"):
		current_distance = max(min_distance, current_distance - zoom_speed * delta)
	elif Input.is_action_pressed("zoom_out"):
		current_distance = min(max_distance, current_distance + zoom_speed * delta)

	if spring_arm:
		spring_arm.spring_length = current_distance


func _handle_lock_on_camera(delta: float, target: Node3D) -> void:
	# Calculate direction to target
	var target_pos := target.global_position + Vector3.UP * lock_on_height_offset
	var player_pos := player.global_position + Vector3.UP * lock_on_height_offset

	# Position camera behind player, facing target
	var to_target := (target_pos - player_pos).normalized()
	var target_yaw := atan2(to_target.x, to_target.z)

	# Smooth lerp to target yaw
	yaw = lerp_angle(yaw, target_yaw, lock_on_lerp_speed * delta)

	# Keep pitch relatively level during lock-on
	var target_pitch := -0.2  # Slight downward angle
	pitch = lerp(pitch, target_pitch, lock_on_lerp_speed * delta)

	# Closer camera distance during lock-on
	if spring_arm:
		spring_arm.spring_length = lerp(spring_arm.spring_length, lock_on_distance, 5.0 * delta)


func _unhandled_input(event: InputEvent) -> void:
	# Mouse look (only when not locked on)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var is_locked := false
		if _player_controller:
			is_locked = _player_controller.is_locked_on

		if not is_locked:
			yaw -= event.relative.x * mouse_sensitivity
			pitch -= event.relative.y * mouse_sensitivity
			pitch = clamp(pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))

	# Mouse wheel zoom
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			current_distance = max(min_distance, current_distance - 0.5)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			current_distance = min(max_distance, current_distance + 0.5)


## Get the camera's forward direction on the XZ plane
func get_camera_forward() -> Vector3:
	var forward := -global_transform.basis.z
	forward.y = 0
	return forward.normalized()


## Get the camera's right direction on the XZ plane
func get_camera_right() -> Vector3:
	var right := global_transform.basis.x
	right.y = 0
	return right.normalized()
