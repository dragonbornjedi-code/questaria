extends CharacterBody3D

## Mario 64-style player controller with triple jump, coyote time, and variable jump height.

# Movement
@export var move_speed := 8.0
@export var acceleration := 12.0
@export var deceleration := 10.0
@export var air_control := 0.4  # Reduced steering authority in air
@export var rotation_speed := 10.0

# Jumping — Mario 64 style
@export var jump_velocity := 10.0
@export var double_jump_multiplier := 1.3
@export var triple_jump_multiplier := 1.8
@export var jump_cut_gravity_mult := 3.0  # Extra gravity when releasing jump early
@export var coyote_time := 0.15
@export var jump_buffer_time := 0.1
@export var combo_window := 0.4  # Time on ground before combo resets

# Physics
@export var gravity := 28.0
@export var max_fall_speed := 40.0

# Camera
@export var camera_distance := 8.0
@export var camera_height := 4.0
@export var camera_look_height := 1.5
@export var camera_smooth := 5.0

# State
var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _combo_count := 0  # 0 = single, 1 = double, 2 = triple
var _combo_timer := 0.0
var _was_on_floor := false
var _jump_held := false
var _is_jumping := false

# Node references
@onready var model: Node3D = $Model
@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D


func _ready() -> void:
	# Capture mouse for camera control later if needed
	pass


func _physics_process(delta: float) -> void:
	_handle_timers(delta)
	_handle_gravity(delta)
	_handle_jump()
	_handle_movement(delta)
	_handle_camera(delta)

	_was_on_floor = is_on_floor()
	move_and_slide()


func _handle_timers(delta: float) -> void:
	# Coyote time: allow jumping briefly after walking off edge
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer -= delta

	# Jump buffer: remember jump press slightly before landing
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer -= delta

	# Combo timer: reset combo if on ground too long
	if is_on_floor():
		_combo_timer += delta
		if _combo_timer > combo_window:
			_combo_count = 0

	# Track jump hold state
	_jump_held = Input.is_action_pressed("jump")


func _handle_gravity(delta: float) -> void:
	if is_on_floor():
		if not _is_jumping:
			velocity.y = 0.0
		return

	# Variable jump height: heavier gravity when not holding jump (during ascent)
	var grav := gravity
	if velocity.y > 0.0 and not _jump_held:
		grav *= jump_cut_gravity_mult

	velocity.y -= grav * delta
	velocity.y = max(velocity.y, -max_fall_speed)


func _handle_jump() -> void:
	var can_jump := _coyote_timer > 0.0
	var wants_jump := _jump_buffer_timer > 0.0

	if can_jump and wants_jump:
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_is_jumping = true

		# Determine jump power based on combo
		var power := jump_velocity
		match _combo_count:
			1:
				power *= double_jump_multiplier
			2:
				power *= triple_jump_multiplier

		velocity.y = power

		# Advance combo (cycles: single → double → triple → single)
		_combo_count = (_combo_count + 1) % 3
		_combo_timer = 0.0

	# Reset jumping flag on landing
	if is_on_floor() and _was_on_floor:
		_is_jumping = false


func _handle_movement(delta: float) -> void:
	# Get input direction
	var input_dir := Vector2.ZERO
	input_dir.x = Input.get_axis("move_left", "move_right")
	input_dir.y = Input.get_axis("move_forward", "move_back")
	input_dir = input_dir.limit_length(1.0)

	# Transform input relative to camera facing direction
	var cam_basis := camera_pivot.global_basis
	var forward := -cam_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	var right := cam_basis.x
	right.y = 0.0
	right = right.normalized()

	var move_dir := (forward * -input_dir.y + right * input_dir.x)

	# Apply movement with different control on ground vs air
	var control := 1.0 if is_on_floor() else air_control
	var accel := acceleration if input_dir.length() > 0.1 else deceleration

	var target_vel := move_dir * move_speed
	velocity.x = move_toward(velocity.x, target_vel.x, accel * control * delta * move_speed)
	velocity.z = move_toward(velocity.z, target_vel.z, accel * control * delta * move_speed)

	# Rotate model to face movement direction
	if move_dir.length() > 0.1:
		var target_angle := atan2(move_dir.x, move_dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_angle, rotation_speed * delta)


func _handle_camera(delta: float) -> void:
	# Simple follow camera — orbits behind the player
	var target_pos := global_position + Vector3(0, camera_height, camera_distance)
	camera_pivot.global_position = camera_pivot.global_position.lerp(target_pos, camera_smooth * delta)
	camera.look_at(global_position + Vector3.UP * camera_look_height)
