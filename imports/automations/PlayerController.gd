extends CharacterBody3D
class_name PlayerController
## SM64-Style Player Controller - WORKING VERSION

@export_group("Ground Movement")
@export var walk_speed := 6.0
@export var run_speed := 12.0
@export var acceleration := 15.0
@export var deceleration := 20.0
@export var rotation_speed := 10.0

@export_group("Jumping")
@export var jump_force := 12.0
@export var double_jump_force := 14.0
@export var triple_jump_force := 18.0
@export var gravity := 30.0
@export var max_fall_speed := 50.0
@export var coyote_time := 0.15
@export var jump_buffer_time := 0.1
@export var triple_jump_window := 0.5

@export_group("Advanced Moves")
@export var air_control := 0.3
@export var dive_speed := 18.0
@export var ground_pound_speed := 25.0
@export var long_jump_horizontal := 15.0
@export var long_jump_vertical := 8.0
@export var wall_slide_speed := 2.0
@export var wall_jump_horizontal := 10.0
@export var wall_jump_vertical := 12.0
@export var backflip_height := 10.0
@export var backflip_distance := 4.0
@export var sidehop_height := 6.0
@export var sidehop_distance := 5.0

@export_group("Roll - Dark Souls Style")
@export var roll_speed := 14.0
@export var roll_duration := 0.5
@export var roll_cooldown := 0.3
@export var roll_invincibility := true

@export_group("Spin Attack - Zelda Style")
@export var spin_attack_radius := 3.0
@export var spin_attack_damage := 20
@export var spin_charge_time := 1.0

@export_group("Swimming")
@export var swim_speed := 5.0
@export var swim_fast_speed := 8.0
@export var swim_vertical_speed := 4.0
@export var water_drag := 0.95

@export_group("Climbing")
@export var climb_speed := 3.0
@export var climb_stamina_drain := 10.0
@export var max_climb_stamina := 100.0

@export_group("Flying Mount")
@export var flight_speed := 20.0
@export var flight_fast_speed := 35.0
@export var flight_vertical_speed := 15.0
@export var flight_acceleration := 8.0
@export var flight_unlock_level := 100
@export var mount_summon_time := 2.0

enum MountType { NONE, PHOENIX, DRAGON, CHARIZARD, PEGASUS, GRIFFIN, NIMBUS }

enum State {
	IDLE, WALK, RUN, JUMP, DOUBLE_JUMP, TRIPLE_JUMP,
	DIVE, GROUND_POUND, LONG_JUMP, WALL_SLIDE, WALL_JUMP,
	BACKFLIP, SIDEHOP, ROLL, SPIN_ATTACK, SWIMMING, CLIMBING,
	FLYING, MOUNT_SUMMONING
}

var is_locked_on := false
var lock_on_target: Node3D = null

# Roll state
var roll_timer := 0.0
var roll_cooldown_timer := 0.0
var roll_direction := Vector3.ZERO
var is_invincible := false

# Spin Attack state
var spin_charge_timer := 0.0
var is_charging_spin := false

# Swimming state
var is_in_water := false
var water_surface_y := 0.0

# Climbing state
var is_on_climbable := false
var climb_stamina := 100.0
var climb_surface_normal := Vector3.ZERO

# Flying mount state
var current_mount: MountType = MountType.NONE
var is_mounted := false
var mount_node: Node3D = null
var summon_timer := 0.0
var unlocked_mounts: Array[MountType] = []

var current_state := State.IDLE
var jump_count := 0
var last_jump_time := 0.0
var coyote_timer := 0.0
var jump_buffer_timer := 0.0

@export var camera_rig: Node3D
@export var mesh: Node3D

var input_dir := Vector2.ZERO
var camera_basis: Basis


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Load avatar customization
	call_deferred("_apply_avatar_customization")


## Apply avatar colors and styles from saved data
func _apply_avatar_customization() -> void:
	if not GameManager:
		return

	var avatar_dict: Dictionary = GameManager.player_data.get("avatar", {})
	if avatar_dict.is_empty():
		return

	# Get body color
	var body_color_enum: int = avatar_dict.get("body_color", 0)
	var body_color := AvatarData.get_body_color_value(body_color_enum)

	# Apply to mesh
	if mesh:
		var body_mesh := mesh.get_node_or_null("Body")
		if body_mesh and body_mesh is MeshInstance3D:
			var mat: Material = body_mesh.get_surface_override_material(0)
			if mat is StandardMaterial3D:
				mat.albedo_color = body_color
			else:
				# Create new material
				var new_mat := StandardMaterial3D.new()
				new_mat.albedo_color = body_color
				body_mesh.set_surface_override_material(0, new_mat)

	print("[Player] Avatar applied: %s" % AvatarData.get_body_color_name(body_color_enum))


func _input(event: InputEvent) -> void:
	# ESC to release mouse
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Lock-on toggle (Z-targeting like OoT)
	if event.is_action_pressed("lock_on"):
		toggle_lock_on()

	# Flying mount controls (Level 100+ only)
	if event.is_action_pressed("summon_mount"):
		if is_mounted:
			dismount()
		else:
			summon_mount()

	if event.is_action_pressed("cycle_mount") and is_mounted:
		cycle_mount()

	# Camera rotation with mouse (disabled when locked on)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if camera_rig and not is_locked_on:
			camera_rig.rotate_y(-event.relative.x * 0.003)
			var spring_arm = camera_rig.get_node_or_null("SpringArm3D")
			if spring_arm:
				spring_arm.rotate_x(-event.relative.y * 0.003)
				spring_arm.rotation.x = clamp(spring_arm.rotation.x, -1.2, 0.5)


func _physics_process(delta: float) -> void:
	# Check if locked (for dialogues)
	if GameManager.is_player_locked():
		return

	# Get input
	input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	# Get camera direction
	if camera_rig:
		camera_basis = camera_rig.global_transform.basis
	else:
		camera_basis = global_transform.basis

	# Update timers
	_update_timers(delta)

	# Update player position for GameManager
	if GameManager:
		GameManager.player_position = global_position

	# Handle special states first
	match current_state:
		State.ROLL:
			_handle_roll(delta)
			move_and_slide()
			return
		State.SPIN_ATTACK:
			_handle_spin_attack(delta)
			move_and_slide()
			return
		State.SWIMMING:
			_handle_swimming(delta)
			move_and_slide()
			return
		State.CLIMBING:
			_handle_climbing(delta)
			move_and_slide()
			return
		State.FLYING:
			_handle_flying(delta)
			move_and_slide()
			return
		State.MOUNT_SUMMONING:
			_handle_mount_summoning(delta)
			return

	# Apply gravity (not in water or climbing)
	if not is_on_floor() and not is_in_water:
		velocity.y = move_toward(velocity.y, -max_fall_speed, gravity * delta)

	# Check for water entry
	if is_in_water and current_state != State.SWIMMING:
		current_state = State.SWIMMING
		return

	# Ground state
	if is_on_floor():
		_handle_ground_movement(delta)
	else:
		_handle_air_movement(delta)

	move_and_slide()


func _handle_ground_movement(delta: float) -> void:
	# Reset jump count after landing (with window for combos)
	var current_time := Time.get_ticks_msec() / 1000.0
	if current_time - last_jump_time > triple_jump_window:
		jump_count = 0

	# Calculate movement direction relative to camera
	var direction := (camera_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	direction.y = 0

	# Determine speed
	var target_speed := run_speed if Input.is_action_pressed("run") else walk_speed

	# Apply movement
	if direction.length() > 0.1:
		velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)

		# Rotate mesh to face movement
		if mesh:
			var target_rotation := atan2(direction.x, direction.z)
			mesh.rotation.y = lerp_angle(mesh.rotation.y, target_rotation, rotation_speed * delta)

		current_state = State.RUN if target_speed == run_speed else State.WALK
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration * delta)
		velocity.z = move_toward(velocity.z, 0, deceleration * delta)
		current_state = State.IDLE

	# Jump
	if Input.is_action_just_pressed("jump") or jump_buffer_timer > 0:
		_perform_jump()

	# Dive (run + attack while moving)
	if Input.is_action_pressed("run") and Input.is_action_just_pressed("attack"):
		if velocity.length() > walk_speed:
			_perform_dive()

	# Long Jump (run + crouch + jump while moving fast)
	if Input.is_action_pressed("run") and Input.is_action_just_pressed("crouch"):
		if velocity.length() > run_speed * 0.7:
			_perform_long_jump()

	# OoT-style moves when locked on
	if is_locked_on and Input.is_action_just_pressed("jump"):
		# Backflip (lock-on + back + jump)
		if input_dir.y > 0.5:  # Pushing back
			_perform_backflip()
			return
		# Sidehop (lock-on + left/right + jump)
		elif abs(input_dir.x) > 0.5:
			_perform_sidehop(sign(input_dir.x))
			return

	# Dark Souls Roll (crouch while moving, not running)
	if Input.is_action_just_pressed("crouch") and roll_cooldown_timer <= 0:
		if direction.length() > 0.1 and not Input.is_action_pressed("run"):
			_perform_roll(direction)
			return

	# Zelda Spin Attack (hold attack to charge)
	if Input.is_action_pressed("attack") and not Input.is_action_pressed("run"):
		spin_charge_timer += delta
		is_charging_spin = true
		if spin_charge_timer >= spin_charge_time:
			_perform_spin_attack()
	elif is_charging_spin:
		# Released before full charge
		spin_charge_timer = 0.0
		is_charging_spin = false

	# Check for climbable surface
	if is_on_climbable and Input.is_action_just_pressed("interact"):
		current_state = State.CLIMBING
		climb_stamina = max_climb_stamina


func _handle_air_movement(delta: float) -> void:
	# Check for wall slide first
	if current_state == State.WALL_SLIDE:
		_handle_wall_slide(delta)
		return

	# Air control
	var direction := (camera_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	direction.y = 0

	velocity.x += direction.x * acceleration * air_control * delta
	velocity.z += direction.z * acceleration * air_control * delta

	# Rotate to face movement
	if mesh and direction.length() > 0.1:
		var target_rotation := atan2(direction.x, direction.z)
		mesh.rotation.y = lerp_angle(mesh.rotation.y, target_rotation, rotation_speed * 0.5 * delta)

	# Double/Triple jump
	if Input.is_action_just_pressed("jump") and jump_count < 3:
		_perform_jump()

	# Ground pound (crouch while falling)
	if Input.is_action_just_pressed("crouch") and velocity.y < 0:
		velocity = Vector3(0, -ground_pound_speed, 0)
		current_state = State.GROUND_POUND

	# Wall detection for wall slide (only when falling)
	if is_on_wall() and velocity.y < 0 and current_state != State.GROUND_POUND:
		current_state = State.WALL_SLIDE


func _handle_wall_slide(delta: float) -> void:
	# Slow descent on wall
	velocity.y = -wall_slide_speed

	# Wall jump
	if Input.is_action_just_pressed("jump"):
		_perform_wall_jump()
		return

	# Exit wall slide if no longer on wall or landed
	if not is_on_wall():
		current_state = State.JUMP
	elif is_on_floor():
		current_state = State.IDLE


func _perform_jump() -> void:
	jump_count += 1
	last_jump_time = Time.get_ticks_msec() / 1000.0
	coyote_timer = 0
	jump_buffer_timer = 0

	match jump_count:
		1:
			velocity.y = jump_force
			current_state = State.JUMP
		2:
			velocity.y = double_jump_force
			current_state = State.DOUBLE_JUMP
		3:
			velocity.y = triple_jump_force
			# Add forward boost
			if mesh:
				var forward := -mesh.global_transform.basis.z
				velocity += forward * 5.0
			current_state = State.TRIPLE_JUMP


func _perform_dive() -> void:
	if mesh:
		var forward := -mesh.global_transform.basis.z
		velocity = forward * dive_speed + Vector3.UP * 3.0
	current_state = State.DIVE


func _perform_long_jump() -> void:
	if mesh:
		var forward := -mesh.global_transform.basis.z
		velocity = forward * long_jump_horizontal + Vector3.UP * long_jump_vertical
	current_state = State.LONG_JUMP
	jump_count = 3  # Prevent additional jumps during long jump
	EventBus.emit_signal("long_jump")


func _perform_wall_jump() -> void:
	var wall_normal := get_wall_normal()
	velocity = wall_normal * wall_jump_horizontal + Vector3.UP * wall_jump_vertical
	current_state = State.WALL_JUMP
	jump_count = 1  # Allow one more jump after wall jump

	# Rotate to face away from wall
	if mesh:
		var target_rotation := atan2(wall_normal.x, wall_normal.z)
		mesh.rotation.y = target_rotation

	EventBus.emit_signal("wall_jump")


func _perform_backflip() -> void:
	# OoT-style backflip - jump backward while facing forward
	if mesh:
		var backward := mesh.global_transform.basis.z  # Positive Z is backward
		velocity = backward * backflip_distance + Vector3.UP * backflip_height
	else:
		velocity = Vector3.BACK * backflip_distance + Vector3.UP * backflip_height
	current_state = State.BACKFLIP
	jump_count = 3  # Prevent additional jumps
	EventBus.emit_signal("backflip")


func _perform_sidehop(direction: float) -> void:
	# OoT-style sidehop - quick lateral dodge
	if mesh:
		var right := mesh.global_transform.basis.x
		velocity = right * direction * sidehop_distance + Vector3.UP * sidehop_height
	else:
		velocity = Vector3.RIGHT * direction * sidehop_distance + Vector3.UP * sidehop_height
	current_state = State.SIDEHOP
	jump_count = 3  # Prevent additional jumps
	EventBus.emit_signal("sidehop")


func toggle_lock_on() -> void:
	if is_locked_on:
		# Release lock-on
		is_locked_on = false
		lock_on_target = null
	else:
		# Find nearest lockable target
		var targets := get_tree().get_nodes_in_group("lockable")
		var nearest: Node3D = null
		var nearest_dist := 20.0  # Max lock range

		for target in targets:
			if target is Node3D:
				var dist := global_position.distance_to(target.global_position)
				if dist < nearest_dist:
					nearest_dist = dist
					nearest = target

		if nearest:
			lock_on_target = nearest
			is_locked_on = true


func _update_timers(delta: float) -> void:
	if coyote_timer > 0:
		coyote_timer -= delta
	if jump_buffer_timer > 0:
		jump_buffer_timer -= delta
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time


func is_grounded() -> bool:
	return current_state in [State.IDLE, State.WALK, State.RUN]


# ============ ROLL - Dark Souls Style ============
func _perform_roll(direction: Vector3) -> void:
	roll_direction = direction.normalized()
	roll_timer = roll_duration
	roll_cooldown_timer = roll_duration + roll_cooldown
	current_state = State.ROLL
	is_invincible = roll_invincibility
	EventBus.emit_signal("roll")


func _handle_roll(delta: float) -> void:
	roll_timer -= delta

	# Move in roll direction
	velocity = roll_direction * roll_speed
	velocity.y = 0  # Stay grounded

	# Rotate mesh to face roll direction
	if mesh:
		var target_rotation := atan2(roll_direction.x, roll_direction.z)
		mesh.rotation.y = target_rotation

	# End roll
	if roll_timer <= 0:
		current_state = State.IDLE
		is_invincible = false
		velocity = Vector3.ZERO


# ============ SPIN ATTACK - Zelda Style ============
func _perform_spin_attack() -> void:
	current_state = State.SPIN_ATTACK
	spin_charge_timer = 0.0
	is_charging_spin = false

	# Damage all enemies in radius
	var enemies := get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if enemy is Node3D:
			var dist := global_position.distance_to(enemy.global_position)
			if dist <= spin_attack_radius:
				if enemy.has_method("take_damage"):
					enemy.take_damage(spin_attack_damage)
				EventBus.emit_signal("enemy_damaged", enemy, spin_attack_damage)

	EventBus.emit_signal("spin_attack")


func _handle_spin_attack(delta: float) -> void:
	# Brief pause during spin, then return to idle
	velocity = Vector3.ZERO

	# Spin animation timing (0.4 seconds)
	await get_tree().create_timer(0.4).timeout
	if current_state == State.SPIN_ATTACK:
		current_state = State.IDLE


# ============ SWIMMING ============
func _handle_swimming(delta: float) -> void:
	# Get 3D movement input
	var direction := (camera_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	# Determine swim speed
	var target_speed := swim_fast_speed if Input.is_action_pressed("run") else swim_speed

	# Horizontal movement with water drag
	velocity.x = lerp(velocity.x, direction.x * target_speed, 5.0 * delta)
	velocity.z = lerp(velocity.z, direction.z * target_speed, 5.0 * delta)
	velocity.x *= water_drag
	velocity.z *= water_drag

	# Vertical movement
	if Input.is_action_pressed("jump"):
		velocity.y = lerp(velocity.y, swim_vertical_speed, 5.0 * delta)
	elif Input.is_action_pressed("crouch"):
		velocity.y = lerp(velocity.y, -swim_vertical_speed, 5.0 * delta)
	else:
		# Slowly rise to surface
		if global_position.y < water_surface_y - 0.5:
			velocity.y = lerp(velocity.y, 1.0, 2.0 * delta)
		else:
			velocity.y = lerp(velocity.y, 0.0, 3.0 * delta)

	# Rotate to face movement
	if mesh and direction.length() > 0.1:
		var target_rotation := atan2(direction.x, direction.z)
		mesh.rotation.y = lerp_angle(mesh.rotation.y, target_rotation, rotation_speed * delta)

	# Exit water
	if not is_in_water:
		current_state = State.IDLE
		velocity.y = jump_force * 0.5  # Small hop out of water


# ============ CLIMBING - BotW Style ============
func _handle_climbing(delta: float) -> void:
	# Drain stamina
	climb_stamina -= climb_stamina_drain * delta

	# Fall off if out of stamina
	if climb_stamina <= 0:
		current_state = State.JUMP
		velocity = climb_surface_normal * 3.0  # Push away from wall
		EventBus.emit_signal("climb_stamina_depleted")
		return

	# Climbing movement (relative to wall)
	var up_input := -input_dir.y  # Forward = up
	var side_input := input_dir.x

	# Calculate climb direction on wall surface
	var wall_up := Vector3.UP
	var wall_right := climb_surface_normal.cross(wall_up).normalized()

	velocity = (wall_up * up_input + wall_right * side_input) * climb_speed

	# Jump off wall
	if Input.is_action_just_pressed("jump"):
		current_state = State.JUMP
		velocity = climb_surface_normal * wall_jump_horizontal * 0.7 + Vector3.UP * wall_jump_vertical * 0.8
		jump_count = 1
		EventBus.emit_signal("climb_jump")
		return

	# Release climb
	if Input.is_action_just_pressed("crouch") or not is_on_climbable:
		current_state = State.JUMP
		velocity = climb_surface_normal * 2.0

	# Reached top - mantle up
	if is_on_floor():
		current_state = State.IDLE
		climb_stamina = max_climb_stamina


# ============ Water/Climb Zone Detection ============
func enter_water(surface_y: float) -> void:
	is_in_water = true
	water_surface_y = surface_y
	current_state = State.SWIMMING
	EventBus.emit_signal("entered_water")


func exit_water() -> void:
	is_in_water = false
	EventBus.emit_signal("exited_water")


func enter_climbable(surface_normal: Vector3) -> void:
	is_on_climbable = true
	climb_surface_normal = surface_normal


func exit_climbable() -> void:
	is_on_climbable = false


# ============ FLYING MOUNT SYSTEM ============

## Mount data with stats and visual info
const MOUNT_DATA := {
	MountType.PHOENIX: {
		"name": "Phoenix",
		"speed_bonus": 1.0,
		"unlock_level": 100,
		"description": "Rise from the ashes! A blazing bird of rebirth.",
		"element": "fire",
		"special_ability": "rebirth"  # Auto-revive once per flight
	},
	MountType.DRAGON: {
		"name": "Dragon",
		"speed_bonus": 1.2,
		"unlock_level": 100,
		"description": "Ancient and powerful. Breathe fire upon your foes!",
		"element": "fire",
		"special_ability": "fire_breath"
	},
	MountType.CHARIZARD: {
		"name": "Charizard",
		"speed_bonus": 1.1,
		"unlock_level": 100,
		"description": "The flame Pokemon! A childhood dream come true.",
		"element": "fire",
		"special_ability": "flamethrower"
	},
	MountType.PEGASUS: {
		"name": "Pegasus",
		"speed_bonus": 1.3,
		"unlock_level": 100,
		"description": "Graceful winged horse. Fastest in the sky!",
		"element": "light",
		"special_ability": "dash"
	},
	MountType.NIMBUS: {
		"name": "Flying Nimbus",
		"speed_bonus": 1.0,
		"unlock_level": 0,  # Can be unlocked early via Dragon Ball wish!
		"description": "The magical cloud from Dragon Ball! Only the pure of heart can ride it.",
		"element": "cloud",
		"special_ability": "pure_heart",  # Immune to negative status effects
		"wish_unlockable": true  # Can be obtained from Shenron
	},
	MountType.GRIFFIN: {
		"name": "Griffin",
		"speed_bonus": 1.15,
		"unlock_level": 100,
		"description": "Half eagle, half lion. Majestic and fierce!",
		"element": "wind",
		"special_ability": "dive_attack"
	}
}


func can_fly() -> bool:
	return GameManager.player_data.level >= flight_unlock_level and unlocked_mounts.size() > 0


func unlock_mount(mount_type: MountType) -> void:
	if not mount_type in unlocked_mounts:
		unlocked_mounts.append(mount_type)
		var mount_name = MOUNT_DATA[mount_type].name
		EventBus.emit_signal("mount_unlocked", mount_type, mount_name)


func summon_mount(mount_type: MountType = MountType.NONE) -> void:
	# Check if can fly
	if not can_fly():
		EventBus.emit_signal("mount_summon_failed", "Reach level %d to unlock flying!" % flight_unlock_level)
		return

	# Default to first unlocked mount
	if mount_type == MountType.NONE:
		if unlocked_mounts.size() > 0:
			mount_type = unlocked_mounts[0]
		else:
			return

	# Check if mount is unlocked
	if not mount_type in unlocked_mounts:
		EventBus.emit_signal("mount_summon_failed", "Mount not unlocked!")
		return

	# Start summoning
	current_mount = mount_type
	current_state = State.MOUNT_SUMMONING
	summon_timer = mount_summon_time
	EventBus.emit_signal("mount_summoning", MOUNT_DATA[mount_type].name)


func _handle_mount_summoning(delta: float) -> void:
	summon_timer -= delta
	velocity = Vector3.ZERO  # Stand still while summoning

	if summon_timer <= 0:
		# Summon complete - start flying!
		_spawn_mount()
		current_state = State.FLYING
		is_mounted = true
		EventBus.emit_signal("mount_summoned", current_mount, MOUNT_DATA[current_mount].name)


func _spawn_mount() -> void:
	# Create mount visual (will be replaced with actual scene)
	# For now, just signal that mount should appear
	var mount_name = MOUNT_DATA[current_mount].name
	EventBus.emit_signal("spawn_mount_visual", current_mount, mount_name)


func _handle_flying(delta: float) -> void:
	# Get speed bonus from mount
	var speed_bonus: float = float(MOUNT_DATA.get(current_mount, {}).get("speed_bonus", 1.0))
	var current_flight_speed: float = flight_speed * speed_bonus
	var current_fast_speed: float = flight_fast_speed * speed_bonus

	# Determine target speed
	var target_speed: float = current_fast_speed if Input.is_action_pressed("run") else current_flight_speed

	# Get 3D movement direction from camera
	var direction := (camera_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	# Smooth horizontal movement
	velocity.x = lerp(velocity.x, direction.x * target_speed, flight_acceleration * delta)
	velocity.z = lerp(velocity.z, direction.z * target_speed, flight_acceleration * delta)

	# Vertical movement
	if Input.is_action_pressed("jump"):
		velocity.y = lerp(velocity.y, flight_vertical_speed, flight_acceleration * delta)
	elif Input.is_action_pressed("crouch"):
		velocity.y = lerp(velocity.y, -flight_vertical_speed, flight_acceleration * delta)
	else:
		# Hover in place
		velocity.y = lerp(velocity.y, 0.0, flight_acceleration * 0.5 * delta)

	# Rotate mount to face movement direction
	if mesh and direction.length() > 0.1:
		var target_rotation := atan2(direction.x, direction.z)
		mesh.rotation.y = lerp_angle(mesh.rotation.y, target_rotation, rotation_speed * delta)

	# Tilt based on movement (visual flair)
	if mesh:
		mesh.rotation.x = lerp(mesh.rotation.x, -velocity.z * 0.02, 5.0 * delta)
		mesh.rotation.z = lerp(mesh.rotation.z, velocity.x * 0.02, 5.0 * delta)

	# Dismount (interact or land)
	if Input.is_action_just_pressed("interact"):
		dismount()
	elif is_on_floor() and velocity.y <= 0:
		# Landed
		dismount()

	# Mount special ability (attack button)
	if Input.is_action_just_pressed("attack"):
		_use_mount_ability()


func _use_mount_ability() -> void:
	var ability = MOUNT_DATA.get(current_mount, {}).get("special_ability", "")
	match ability:
		"fire_breath", "flamethrower":
			EventBus.emit_signal("mount_ability_used", "fire_breath", current_mount)
		"dash":
			# Pegasus speed boost
			var forward := -mesh.global_transform.basis.z if mesh else Vector3.FORWARD
			velocity += forward * 30.0
			EventBus.emit_signal("mount_ability_used", "dash", current_mount)
		"dive_attack":
			# Griffin dive
			velocity.y = -40.0
			EventBus.emit_signal("mount_ability_used", "dive_attack", current_mount)
		"rebirth":
			# Phoenix passive - handled elsewhere
			pass


func dismount() -> void:
	is_mounted = false
	current_state = State.IDLE
	EventBus.emit_signal("mount_dismissed", current_mount)

	# Despawn mount visual
	if mount_node:
		mount_node.queue_free()
		mount_node = null

	current_mount = MountType.NONE

	# Reset mesh rotation
	if mesh:
		mesh.rotation.x = 0
		mesh.rotation.z = 0


func cycle_mount() -> void:
	# Cycle through unlocked mounts
	if unlocked_mounts.size() <= 1:
		return

	var current_index := unlocked_mounts.find(current_mount)
	var next_index := (current_index + 1) % unlocked_mounts.size()
	current_mount = unlocked_mounts[next_index]
	EventBus.emit_signal("mount_changed", current_mount, MOUNT_DATA[current_mount].name)
