extends CanvasLayer
class_name MobileControls
## Mobile Controls - Dual virtual joysticks + action buttons
## Left joystick = movement, Right joystick = camera

signal move_input(direction: Vector2)
signal camera_input(direction: Vector2)
signal jump_pressed()
signal interact_pressed()
signal mount_pressed()
signal aim_pressed()
signal aim_released()
signal fire_pressed()
signal special_pressed()

@export_category("Joysticks")
@export var left_joystick: VirtualJoystick
@export var right_joystick: VirtualJoystick

@export_category("Action Buttons")
@export var jump_button: TouchScreenButton
@export var interact_button: TouchScreenButton
@export var mount_button: TouchScreenButton
@export var aim_button: TouchScreenButton
@export var fire_button: TouchScreenButton
@export var special_button: TouchScreenButton

@export_category("Settings")
## Show/hide mobile controls
@export var visible_on_desktop: bool = false
## Button scale for different screen sizes
@export var button_scale: float = 1.0
## Camera sensitivity multiplier
@export var camera_sensitivity: float = 2.0

## State
var is_mobile: bool = false
var is_aiming: bool = false

## References
var player: Node = null


func _ready() -> void:
	# Detect if on mobile
	is_mobile = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")

	# Show/hide based on platform
	if not is_mobile and not visible_on_desktop:
		visible = false
		set_process(false)
		return

	# Connect joystick signals
	if left_joystick:
		left_joystick.joystick_input.connect(_on_left_joystick_input)
		left_joystick.joystick_released.connect(_on_left_joystick_released)

	if right_joystick:
		right_joystick.joystick_input.connect(_on_right_joystick_input)
		right_joystick.joystick_released.connect(_on_right_joystick_released)

	# Connect button signals
	_connect_buttons()

	# Apply button scale
	_apply_scale()

	# Get player reference
	await get_tree().process_frame
	player = get_tree().get_first_node_in_group("player")


func _connect_buttons() -> void:
	if jump_button:
		jump_button.pressed.connect(_on_jump_pressed)

	if interact_button:
		interact_button.pressed.connect(_on_interact_pressed)

	if mount_button:
		mount_button.pressed.connect(_on_mount_pressed)

	if aim_button:
		aim_button.pressed.connect(_on_aim_pressed)
		aim_button.released.connect(_on_aim_released)

	if fire_button:
		fire_button.pressed.connect(_on_fire_pressed)

	if special_button:
		special_button.pressed.connect(_on_special_pressed)


func _apply_scale() -> void:
	# Scale buttons based on screen size and setting
	var scale_vec := Vector2.ONE * button_scale

	# Adjust for screen DPI
	if is_mobile:
		var screen_dpi := DisplayServer.screen_get_dpi()
		if screen_dpi > 300:
			scale_vec *= 1.2
		elif screen_dpi > 200:
			scale_vec *= 1.0
		else:
			scale_vec *= 0.8

	# Apply to all buttons
	var buttons := [jump_button, interact_button, mount_button, aim_button, fire_button, special_button]
	for button in buttons:
		if button:
			button.scale = scale_vec


## Joystick callbacks
func _on_left_joystick_input(direction: Vector2) -> void:
	emit_signal("move_input", direction)


func _on_left_joystick_released() -> void:
	emit_signal("move_input", Vector2.ZERO)


func _on_right_joystick_input(direction: Vector2) -> void:
	emit_signal("camera_input", direction * camera_sensitivity)


func _on_right_joystick_released() -> void:
	emit_signal("camera_input", Vector2.ZERO)


## Button callbacks
func _on_jump_pressed() -> void:
	emit_signal("jump_pressed")
	_haptic_light()


func _on_interact_pressed() -> void:
	emit_signal("interact_pressed")
	_haptic_light()


func _on_mount_pressed() -> void:
	emit_signal("mount_pressed")
	_haptic_light()


func _on_aim_pressed() -> void:
	is_aiming = true
	emit_signal("aim_pressed")
	_show_aim_ui()
	_haptic_light()


func _on_aim_released() -> void:
	is_aiming = false
	emit_signal("aim_released")
	_hide_aim_ui()


func _on_fire_pressed() -> void:
	emit_signal("fire_pressed")
	_haptic_medium()


func _on_special_pressed() -> void:
	emit_signal("special_pressed")
	_haptic_light()


## Haptic feedback
func _haptic_light() -> void:
	if is_mobile:
		Input.vibrate_handheld(15)


func _haptic_medium() -> void:
	if is_mobile:
		Input.vibrate_handheld(30)


func _haptic_heavy() -> void:
	if is_mobile:
		Input.vibrate_handheld(50)


## Aim mode UI changes
func _show_aim_ui() -> void:
	# When aiming, adjust controls for precision
	if right_joystick:
		right_joystick.max_output = 0.5  # Slower camera for aiming

	# Show fire button prominently
	if fire_button:
		fire_button.visible = true


func _hide_aim_ui() -> void:
	# Reset camera sensitivity
	if right_joystick:
		right_joystick.max_output = 1.0

	# Hide fire button if using separate aim/fire
	# (keep visible if combined)


## Get current movement input (for polling)
func get_movement() -> Vector2:
	if left_joystick:
		return left_joystick.get_output()
	return Vector2.ZERO


## Get current camera input (for polling)
func get_camera_look() -> Vector2:
	if right_joystick:
		return right_joystick.get_output() * camera_sensitivity
	return Vector2.ZERO


## Show specific button based on context
func show_interact_button(show: bool) -> void:
	if interact_button:
		interact_button.visible = show


func show_mount_button(show: bool) -> void:
	if mount_button:
		mount_button.visible = show


## Update button icons based on context
func set_interact_icon(texture: Texture2D) -> void:
	if interact_button:
		interact_button.texture_normal = texture


## Enable/disable all controls
func set_controls_enabled(enabled: bool) -> void:
	if left_joystick:
		left_joystick.visible = enabled
		left_joystick.set_process_input(enabled)

	if right_joystick:
		right_joystick.visible = enabled
		right_joystick.set_process_input(enabled)

	var buttons := [jump_button, interact_button, mount_button, aim_button, fire_button, special_button]
	for button in buttons:
		if button:
			button.visible = enabled


## Resize for screen orientation
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_SIZE_CHANGED:
		_reposition_controls()


func _reposition_controls() -> void:
	var screen_size := get_viewport().get_visible_rect().size

	# Left joystick - bottom left
	if left_joystick:
		left_joystick.position = Vector2(50, screen_size.y - 200)

	# Right joystick - bottom right
	if right_joystick:
		right_joystick.position = Vector2(screen_size.x - 200, screen_size.y - 200)

	# Buttons - right side
	var button_x := screen_size.x - 100
	var button_y := screen_size.y - 350

	if jump_button:
		jump_button.position = Vector2(button_x, button_y)
	if interact_button:
		interact_button.position = Vector2(button_x - 80, button_y + 60)
	if aim_button:
		aim_button.position = Vector2(button_x, button_y - 80)
