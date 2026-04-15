@tool
extends Node
## PS5 Bridge integration for Questaria
## Provides communication with PlayStation 5 controllers and services

signal controller_connected(controller_id: int)
signal controller_disconnected(controller_id: int)
signal button_pressed(controller_id: int, button: String)
signal button_released(controller_id: int, button: String)
signal axis_moved(controller_id: int, axis: String, value: float)
signal ps5_service_connected()
signal ps5_service_disconnected()
signal ps5_error(error: String)

@export var auto_connect_controllers: bool = true
@export var controller_deadzone: float = 0.1
@export var ps5_service_port: int = 9090
@export var enable_remote_play: bool = false

var connected_controllers: Dictionary = {}
var ps5_service_socket: TCPServer
var ps5_client_socket: StreamPeerTCP
var is_ps5_service_connected: bool = false

# PS5 button mappings
const PS5_BUTTONS = {
	"cross": JOY_BUTTON_A,
	"circle": JOY_BUTTON_B,
	"square": JOY_BUTTON_X,
	"triangle": JOY_BUTTON_Y,
	"l1": JOY_BUTTON_LEFT_SHOULDER,
	"r1": JOY_BUTTON_RIGHT_SHOULDER,
	"l2": JOY_BUTTON_INVALID,  # L2 is axis, not button
	"r2": JOY_BUTTON_INVALID,  # R2 is axis, not button
	"l3": JOY_BUTTON_LEFT_STICK,
	"r3": JOY_BUTTON_RIGHT_STICK,
	"select": JOY_BUTTON_BACK,
	"start": JOY_BUTTON_START,
	"ps": JOY_BUTTON_GUIDE,
	"touchpad": JOY_BUTTON_MISC1
}

const PS5_AXES = {
	"left_x": JOY_AXIS_LEFT_X,
	"left_y": JOY_AXIS_LEFT_Y,
	"right_x": JOY_AXIS_RIGHT_X,
	"right_y": JOY_AXIS_RIGHT_Y,
	"l2_trigger": JOY_AXIS_TRIGGER_LEFT,
	"r2_trigger": JOY_AXIS_TRIGGER_RIGHT
}

func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	
	if auto_connect_controllers:
		_scan_existing_controllers()
	
	if enable_remote_play:
		_setup_ps5_service()

func _process(_delta: float) -> void:
	_process_controller_inputs()
	
	if is_ps5_service_connected and ps5_client_socket:
		_handle_ps5_service_messages()

func _scan_existing_controllers() -> void:
	for i in range(Input.get_connected_joypads().size()):
		var joy_id = Input.get_connected_joypads()[i]
		var joy_name = Input.get_joy_name(joy_id)
		
		if "dualsense" in joy_name.to_lower() or "ps5" in joy_name.to_lower():
			_connect_controller(joy_id, joy_name)

func _connect_controller(joy_id: int, joy_name: String) -> void:
	if connected_controllers.has(joy_id):
		return
	
	var controller_info = {
		"id": joy_id,
		"name": joy_name,
		"buttons_pressed": {},
		"axes_values": {},
		"last_update": Time.get_unix_time_from_system()
	}
	
	connected_controllers[joy_id] = controller_info
	print("[PS5Bridge] Controller connected: ", joy_name, " (ID: ", joy_id, ")")
	controller_connected.emit(joy_id)

func _disconnect_controller(joy_id: int) -> void:
	if not connected_controllers.has(joy_id):
		return
	
	var controller_info = connected_controllers[joy_id]
	print("[PS5Bridge] Controller disconnected: ", controller_info.name, " (ID: ", joy_id, ")")
	
	connected_controllers.erase(joy_id)
	controller_disconnected.emit(joy_id)

func _on_joy_connection_changed(device_id: int, connected: bool) -> void:
	var joy_name = Input.get_joy_name(device_id)
	var is_ps5_controller = "dualsense" in joy_name.to_lower() or "ps5" in joy_name.to_lower()
	
	if connected and is_ps5_controller:
		_connect_controller(device_id, joy_name)
	elif not connected:
		_disconnect_controller(device_id)

func _process_controller_inputs() -> void:
	for joy_id in connected_controllers.keys():
		var controller_info = connected_controllers[joy_id]
		_process_controller_buttons(joy_id, controller_info)
		_process_controller_axes(joy_id, controller_info)
		controller_info.last_update = Time.get_unix_time_from_system()

func _process_controller_buttons(joy_id: int, controller_info: Dictionary) -> void:
	for button_name in PS5_BUTTONS:
		var button_bit = PS5_BUTTONS[button_name]
		var is_pressed = Input.is_joy_button_pressed(joy_id, button_bit)
		var was_pressed = controller_info.buttons_pressed.get(button_name, false)
		
		if is_pressed and not was_pressed:
			controller_info.buttons_pressed[button_name] = true
			button_pressed.emit(joy_id, button_name)
			_send_ps5_service_button_event(joy_id, button_name, true)
		elif not is_pressed and was_pressed:
			controller_info.buttons_pressed[button_name] = false
			button_released.emit(joy_id, button_name)
			_send_ps5_service_button_event(joy_id, button_name, false)

func _process_controller_axes(joy_id: int, controller_info: Dictionary) -> void:
	for axis_name in PS5_AXES:
		var axis_bit = PS5_AXES[axis_name]
		var axis_value = Input.get_joy_axis(joy_id, axis_bit)
		var old_value = controller_info.axes_values.get(axis_name, 0.0)
		
		# Apply deadzone
		if abs(axis_value) < controller_deadzone:
			axis_value = 0.0
		
		if abs(axis_value - old_value) > 0.01:  # Threshold for axis movement
			controller_info.axes_values[axis_name] = axis_value
			axis_moved.emit(joy_id, axis_name, axis_value)
			_send_ps5_service_axis_event(joy_id, axis_name, axis_value)

func _setup_ps5_service() -> void:
	ps5_service_socket = TCPServer.new()
	var error = ps5_service_socket.listen(ps5_service_port, "0.0.0.0")
	
	if error != OK:
		push_error("[PS5Bridge] Failed to start PS5 service: ", error)
		ps5_error.emit("Failed to start service: " + str(error))
		return
	
	print("[PS5Bridge] PS5 service listening on port ", ps5_service_port)

func _handle_ps5_service_messages() -> void:
	if ps5_client_socket.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return
	
	var available_bytes = ps5_client_socket.get_available_bytes()
	if available_bytes == 0:
		return
	
	var data = ps5_client_socket.get_data(available_bytes)
	if data[0] != OK:
		return
	
	var message = data[1].get_string_from_utf8()
	_process_ps5_service_message(message)

func _process_ps5_service_message(message: String) -> void:
	var json = JSON.new()
	var parse_result = json.parse(message)
	
	if parse_result != OK:
		print("[PS5Bridge] Invalid PS5 service message: ", message)
		return
	
	var data = json.data
	if not data is Dictionary:
		return
	
	var command = data.get("command", "")
	
	match command:
		"vibrate":
			_handle_vibrate_command(data)
		"led_color":
			_handle_led_color_command(data)
		"get_status":
			_send_controller_status()
		_:
			print("[PS5Bridge] Unknown PS5 service command: ", command)

func _handle_vibrate_command(data: Dictionary) -> void:
	var controller_id = data.get("controller_id", 0)
	var left_motor = data.get("left_motor", 0.0)
	var right_motor = data.get("right_motor", 0.0)
	
	if connected_controllers.has(controller_id):
		Input.start_joy_vibration(controller_id, left_motor, right_motor, 0.1)
		print("[PS5Bridge] Vibration set for controller ", controller_id)

func _handle_led_color_command(data: Dictionary) -> void:
	var controller_id = data.get("controller_id", 0)
	var color = data.get("color", Color.WHITE)
	
	# PS5 LED control would require platform-specific implementation
	print("[PS5Bridge] LED color set for controller ", controller_id, ": ", color)

func _send_controller_status() -> void:
	if not is_ps5_service_connected:
		return
	
	var status = {
		"command": "status_response",
		"connected_controllers": connected_controllers.size(),
		"controllers": []
	}
	
	for joy_id in connected_controllers.keys():
		var controller_info = connected_controllers[joy_id]
		status.controllers.append({
			"id": controller_info.id,
			"name": controller_info.name,
			"last_update": controller_info.last_update
		})
	
	var json_string = JSON.stringify(status)
	ps5_client_socket.put_data(json_string.to_utf8_buffer())

func _send_ps5_service_button_event(controller_id: int, button: String, pressed: bool) -> void:
	if not is_ps5_service_connected:
		return
	
	var event = {
		"command": "button_event",
		"controller_id": controller_id,
		"button": button,
		"pressed": pressed,
		"timestamp": Time.get_unix_time_from_system()
	}
	
	var json_string = JSON.stringify(event)
	ps5_client_socket.put_data(json_string.to_utf8_buffer())

func _send_ps5_service_axis_event(controller_id: int, axis: String, value: float) -> void:
	if not is_ps5_service_connected:
		return
	
	var event = {
		"command": "axis_event",
		"controller_id": controller_id,
		"axis": axis,
		"value": value,
		"timestamp": Time.get_unix_time_from_system()
	}
	
	var json_string = JSON.stringify(event)
	ps5_client_socket.put_data(json_string.to_utf8_buffer())

func vibrate_controller(controller_id: int, left_motor: float, right_motor: float, duration: float = 0.1) -> void:
	if not connected_controllers.has(controller_id):
		return
	
	Input.start_joy_vibration(controller_id, left_motor, right_motor, duration)

func set_controller_led_color(controller_id: int, color: Color) -> void:
	# Platform-specific implementation needed for LED control
	print("[PS5Bridge] LED color setting not yet implemented for controller ", controller_id)

func get_controller_count() -> int:
	return connected_controllers.size()

func get_connected_controllers() -> Array[int]:
	return connected_controllers.keys()

func is_controller_connected(controller_id: int) -> bool:
	return connected_controllers.has(controller_id)

func get_controller_name(controller_id: int) -> String:
	if connected_controllers.has(controller_id):
		return connected_controllers[controller_id].name
	return ""

func get_controller_battery_level(controller_id: int) -> float:
	# Battery level detection would require platform-specific implementation
	return -1.0  # Unknown

func enable_ps5_service(port: int = 9090) -> void:
	ps5_service_port = port
	enable_remote_play = true
	_setup_ps5_service()

func disable_ps5_service() -> void:
	enable_remote_play = false
	if ps5_service_socket:
		ps5_service_socket.stop()
	if ps5_client_socket:
		ps5_client_socket.disconnect_from_host()
	is_ps5_service_connected = false

func _on_ps5_service_client_connected() -> void:
	ps5_client_socket = ps5_service_socket.take_connection()
	is_ps5_service_connected = true
	print("[PS5Bridge] PS5 service client connected")
	ps5_service_connected.emit()

func cleanup() -> void:
	disable_ps5_service()
	
	for joy_id in connected_controllers.keys():
		Input.stop_joy_vibration(joy_id)
	
	connected_controllers.clear()
