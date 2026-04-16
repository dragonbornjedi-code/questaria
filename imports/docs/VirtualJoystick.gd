extends Control
class_name VirtualJoystick
## Virtual Joystick - Touch-friendly analog stick control
## Used for both movement (left) and camera (right) control

signal joystick_input(direction: Vector2)
signal joystick_released()

@export_category("Appearance")
@export var base_color: Color = Color(1, 1, 1, 0.3)
@export var stick_color: Color = Color(1, 1, 1, 0.8)
@export var active_color: Color = Color(1, 0.8, 0.2, 0.9)
@export var base_radius: float = 80.0
@export var stick_radius: float = 40.0

@export_category("Behavior")
## Dead zone as percentage of base radius
@export_range(0.0, 0.5) var dead_zone: float = 0.15
## Maximum output magnitude (1.0 = normalized)
@export var max_output: float = 1.0
## Return to center speed when released
@export var return_speed: float = 15.0
## Allow joystick to appear where touched (dynamic positioning)
@export var dynamic_position: bool = false
## Visibility when not active
@export_range(0.0, 1.0) var idle_alpha: float = 0.5
## Haptic feedback on touch (mobile)
@export var haptic_feedback: bool = true

## Internal state
var is_active: bool = false
var touch_index: int = -1
var stick_position: Vector2 = Vector2.ZERO
var output_vector: Vector2 = Vector2.ZERO

## Visual components
var base_center: Vector2 = Vector2.ZERO
var original_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	# Store original position for dynamic positioning
	original_position = position
	base_center = size / 2.0

	# Set up for input handling
	mouse_filter = Control.MOUSE_FILTER_STOP

	# Apply idle alpha
	modulate.a = idle_alpha


func _draw() -> void:
	# Draw base circle
	var base_draw_color := active_color if is_active else base_color
	draw_circle(base_center, base_radius, base_draw_color)

	# Draw inner ring
	var ring_color := base_draw_color
	ring_color.a *= 0.5
	draw_arc(base_center, base_radius * 0.7, 0, TAU, 32, ring_color, 2.0)

	# Draw dead zone indicator
	var dead_color := ring_color
	dead_color.a *= 0.3
	draw_circle(base_center, base_radius * dead_zone, dead_color)

	# Draw stick
	var stick_draw_color := active_color if is_active else stick_color
	var stick_center := base_center + stick_position
	draw_circle(stick_center, stick_radius, stick_draw_color)

	# Draw stick highlight
	var highlight_color := Color.WHITE
	highlight_color.a = 0.3
	draw_circle(stick_center + Vector2(-5, -5), stick_radius * 0.4, highlight_color)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if not is_active:
			_activate(event.index, event.position)
	else:
		if event.index == touch_index:
			_deactivate()


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == touch_index and is_active:
		_update_stick(event.position)


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if not is_active:
				_activate(-1, event.position)
		else:
			if is_active:
				_deactivate()


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if is_active and touch_index == -1:
		_update_stick(event.position)


func _activate(index: int, touch_pos: Vector2) -> void:
	is_active = true
	touch_index = index
	modulate.a = 1.0

	# Dynamic positioning - move joystick to touch location
	if dynamic_position:
		position = touch_pos - size / 2.0
		base_center = size / 2.0

	_update_stick(touch_pos)

	# Haptic feedback
	if haptic_feedback and OS.has_feature("mobile"):
		Input.vibrate_handheld(20)

	queue_redraw()


func _deactivate() -> void:
	is_active = false
	touch_index = -1
	modulate.a = idle_alpha

	# Reset stick position
	stick_position = Vector2.ZERO
	output_vector = Vector2.ZERO

	# Return to original position if dynamic
	if dynamic_position:
		position = original_position

	emit_signal("joystick_released")
	queue_redraw()


func _update_stick(touch_pos: Vector2) -> void:
	# Calculate local position relative to base center
	var local_pos := touch_pos - global_position - base_center

	# Calculate distance and direction
	var distance := local_pos.length()
	var direction := local_pos.normalized() if distance > 0 else Vector2.ZERO

	# Clamp to base radius
	var clamped_distance: float = min(distance, base_radius - stick_radius * 0.5)
	stick_position = direction * clamped_distance

	# Calculate output with dead zone
	var normalized_distance := distance / base_radius
	if normalized_distance < dead_zone:
		output_vector = Vector2.ZERO
	else:
		# Remap from dead_zone-1.0 to 0.0-1.0
		var remapped := (normalized_distance - dead_zone) / (1.0 - dead_zone)
		remapped = clamp(remapped, 0.0, 1.0)
		output_vector = direction * remapped * max_output

	emit_signal("joystick_input", output_vector)
	queue_redraw()


func _process(delta: float) -> void:
	# Smoothly return stick to center when released
	if not is_active and stick_position.length() > 0.1:
		stick_position = stick_position.lerp(Vector2.ZERO, return_speed * delta)
		queue_redraw()


## Get the current output vector (for polling instead of signals)
func get_output() -> Vector2:
	return output_vector


## Force reset the joystick
func reset() -> void:
	_deactivate()


## Check if joystick is currently being used
func is_pressed() -> bool:
	return is_active
