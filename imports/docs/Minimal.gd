extends CharacterBody3D

# Movement settings
var speed := 5.0
var run_speed := 10.0
var gravity := 25.0
var mouse_sens := 0.003

# Camera settings
var zoom_speed := 0.5
var min_zoom := 2.0
var max_zoom := 15.0

# Respawn
var spawn_point := Vector3(0, 2, 0)
var fall_limit := -20.0

# Collectibles
var gold := 0
var xp := 0

# === SM64 JUMP SYSTEM ===
var jump_forces := [10.0, 12.0, 16.0]  # Single, double, triple jump heights
var jump_count := 0
var jump_timer := 0.0
var jump_window := 0.4  # Time to chain jumps
var coyote_time := 0.1  # Grace period after leaving ground
var coyote_timer := 0.0
var was_on_floor := false

# === WALL JUMP ===
var wall_jump_force := 12.0
var wall_jump_push := 8.0
var wall_normal := Vector3.ZERO
var can_wall_jump := false

# === GROUND POUND ===
var is_ground_pounding := false
var ground_pound_speed := 30.0

# === LONG JUMP ===
var long_jump_force := 8.0
var long_jump_speed := 15.0
var is_long_jumping := false

# === DIVE ===
var is_diving := false
var dive_speed := 12.0

@onready var camera := $Camera
@onready var gold_label := $HUD/GoldLabel
@onready var xp_label := $HUD/XPLabel

func _ready() -> void:
	spawn_point = global_position
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Sync from GameManager if available
	if GameManager:
		gold = GameManager.player_data.gold
		xp = GameManager.player_data.xp
	update_hud()

	# Add to player group so NPCs can detect us
	add_to_group("player")

	# Connect to coins
	await get_tree().process_frame
	for coin in get_tree().get_nodes_in_group("coins"):
		if coin is Area3D and not coin.body_entered.is_connected(_on_coin_collected):
			coin.body_entered.connect(_on_coin_collected.bind(coin))

func _on_coin_collected(body: Node3D, coin: Area3D) -> void:
	if body == self:
		# Update GameManager (the real game state)
		GameManager.add_gold(10)
		GameManager.add_xp(5)
		GameManager.add_collectible("coin", 1)

		# Sync local display
		gold = GameManager.player_data.gold
		xp = GameManager.player_data.xp
		update_hud()

		# Signal for quests listening for coin collection
		EventBus.emit_signal("collectible_picked", "coin", 1)

		coin.queue_free()
		print("[Minimal] Coin collected! Gold: %d, XP: %d" % [gold, xp])

func update_hud() -> void:
	if gold_label:
		gold_label.text = "Gold: " + str(gold)
	if xp_label:
		xp_label.text = "XP: " + str(xp)

func _input(event: InputEvent) -> void:
	# ESC to toggle mouse capture
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	# Mouse look
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sens)
		camera.rotate_x(-event.relative.y * mouse_sens)
		camera.rotation.x = clamp(camera.rotation.x, -1.2, 0.8)

	# Scroll wheel zoom
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.position.z = max(camera.position.z - zoom_speed, min_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.position.z = min(camera.position.z + zoom_speed, max_zoom)

func _physics_process(delta: float) -> void:
	# Fall respawn
	if global_position.y < fall_limit:
		respawn()
		return

	var on_floor := is_on_floor()

	# === COYOTE TIME ===
	if on_floor:
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

	# === LANDING DETECTION ===
	if on_floor and not was_on_floor:
		# Just landed
		if is_ground_pounding:
			is_ground_pounding = false
			# Ground pound landing effect could go here
		if is_diving:
			is_diving = false
		if is_long_jumping:
			is_long_jumping = false

	was_on_floor = on_floor

	# === JUMP TIMER (for triple jump chain) ===
	if on_floor:
		jump_timer -= delta
		if jump_timer <= 0:
			jump_count = 0

	# === GRAVITY ===
	if not on_floor:
		if is_ground_pounding:
			velocity.y = -ground_pound_speed
		else:
			velocity.y -= gravity * delta

	# === MOVEMENT INPUT ===
	var input_dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		input_dir.z -= 1
	if Input.is_key_pressed(KEY_S):
		input_dir.z += 1
	if Input.is_key_pressed(KEY_A):
		input_dir.x -= 1
	if Input.is_key_pressed(KEY_D):
		input_dir.x += 1

	var is_running := Input.is_key_pressed(KEY_SHIFT)
	var is_crouching := Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_C)
	var current_speed := run_speed if is_running else speed

	# === GROUND POUND (Ctrl/C in air) ===
	if not on_floor and is_crouching and not is_ground_pounding and not is_diving:
		if Input.is_action_just_pressed("ui_focus_next") or Input.is_key_pressed(KEY_CTRL):
			is_ground_pounding = true
			velocity.x = 0
			velocity.z = 0
			velocity.y = -ground_pound_speed

	# === MOVEMENT ===
	if not is_ground_pounding and not is_diving:
		if input_dir != Vector3.ZERO:
			input_dir = input_dir.normalized()
			var direction := transform.basis * input_dir

			if is_long_jumping:
				# Reduced control during long jump
				velocity.x = lerp(velocity.x, direction.x * long_jump_speed, 0.02)
				velocity.z = lerp(velocity.z, direction.z * long_jump_speed, 0.02)
			else:
				velocity.x = direction.x * current_speed
				velocity.z = direction.z * current_speed
		else:
			if not is_long_jumping:
				velocity.x = move_toward(velocity.x, 0, current_speed * 0.5)
				velocity.z = move_toward(velocity.z, 0, current_speed * 0.5)

	# === DIVE (Left click in air while moving) ===
	if not on_floor and not is_ground_pounding and not is_diving:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and input_dir != Vector3.ZERO:
			is_diving = true
			var dive_dir := (transform.basis * input_dir).normalized()
			velocity.x = dive_dir.x * dive_speed
			velocity.z = dive_dir.z * dive_speed
			velocity.y = 2.0  # Slight upward boost

	# === JUMP LOGIC ===
	var jump_pressed := Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_SPACE)

	if jump_pressed and not is_ground_pounding:
		# === LONG JUMP (Run + Crouch + Jump) ===
		if (on_floor or coyote_timer > 0) and is_running and is_crouching:
			is_long_jumping = true
			velocity.y = long_jump_force
			var forward := -transform.basis.z.normalized()
			velocity.x = forward.x * long_jump_speed
			velocity.z = forward.z * long_jump_speed
			coyote_timer = 0
		# === WALL JUMP ===
		elif can_wall_jump and not on_floor:
			velocity.y = wall_jump_force
			velocity += wall_normal * wall_jump_push
			can_wall_jump = false
			jump_count = 1  # Reset to allow double/triple after wall jump
		# === TRIPLE JUMP SYSTEM ===
		elif on_floor or coyote_timer > 0:
			var jump_index := mini(jump_count, 2)
			velocity.y = jump_forces[jump_index]
			jump_count += 1
			jump_timer = jump_window
			coyote_timer = 0

			# Visual feedback for triple jump
			if jump_index == 2:
				# Could add particle effect or sound here
				pass

	# === WALL DETECTION ===
	can_wall_jump = false
	if not on_floor and velocity.y < 0:
		# Check for wall collision
		for i in get_slide_collision_count():
			var collision := get_slide_collision(i)
			var normal := collision.get_normal()
			# Wall is mostly vertical (not floor/ceiling)
			if abs(normal.y) < 0.3:
				wall_normal = normal
				can_wall_jump = true
				break

	# Q/E for quick rotate
	if Input.is_key_pressed(KEY_Q):
		rotate_y(0.03)
	if Input.is_key_pressed(KEY_E):
		rotate_y(-0.03)

	move_and_slide()

func respawn() -> void:
	global_position = spawn_point
	velocity = Vector3.ZERO
	is_ground_pounding = false
	is_diving = false
	is_long_jumping = false
	jump_count = 0
