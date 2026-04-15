extends Node
class_name MobileCompanion
## Mobile companion app interface for Questaria smart home
## Provides REST API and WebSocket interface for mobile apps

signal mobile_client_connected(client_id: String)
signal mobile_client_disconnected(client_id: String)
signal mobile_command_received(client_id: String, command: Dictionary)
signal api_request_received(request: Dictionary)

@export var api_port: int = 8080
@export var websocket_port: int = 8081
@export var enable_rest_api: bool = true
@export var enable_websocket: bool = true
@export var require_authentication: bool = false

var http_server: HTTPServer
var websocket_server: WebSocketPeer
var mobile_clients: Dictionary = {}
var api_endpoints: Dictionary = {}
var authentication_tokens: Dictionary = {}

# API endpoints
const API_VERSION = "v1"
const BASE_PATH = "/api/" + API_VERSION

func _ready() -> void:
	_setup_api_endpoints()
	_start_servers()

func _setup_api_endpoints() -> void:
	api_endpoints = {
		"GET /devices": _handle_get_devices,
		"GET /devices/{id}": _handle_get_device,
		"PUT /devices/{id}": _handle_update_device,
		"GET /scenes": _handle_get_scenes,
		"POST /scenes/{name}/activate": _handle_activate_scene,
		"GET /automations": _handle_get_automations,
		"POST /automations/{id}/trigger": _handle_trigger_automation,
		"GET /energy": _handle_get_energy_data,
		"GET /voice/commands": _handle_get_voice_commands,
		"POST /voice/speak": _handle_voice_speak,
		"GET /status": _handle_get_status,
		"POST /notifications": _handle_send_notification
	}

func _start_servers() -> void:
	if enable_rest_api:
		_start_http_server()
	
	if enable_websocket:
		_start_websocket_server()

func _start_http_server() -> void:
	http_server = HTTPServer.new()
	var error = http_server.listen(api_port, "0.0.0.0")
	
	if error != OK:
		push_error("[MobileCompanion] Failed to start HTTP server: ", error)
		return
	
	print("[MobileCompanion] REST API listening on port ", api_port)

func _start_websocket_server() -> void:
	websocket_server = WebSocketPeer.new()
	# Note: WebSocket server implementation would need a proper TCP server setup
	print("[MobileCompanion] WebSocket server configured for port ", websocket_port)

func _process(_delta: float) -> void:
	if http_server:
		_process_http_requests()
	
	if websocket_server:
		_process_websocket_connections()

func _process_http_requests() -> void:
	while http_server.is_connection_available():
		var connection = http_server.take_connection()
		_handle_http_connection(connection)

func _handle_http_connection(connection: StreamPeerTCP) -> void:
	var request = _parse_http_request(connection)
	
	if request.is_empty():
		_send_http_response(connection, 400, {"error": "Bad Request"})
		return
	
	# Check authentication if required
	if require_authentication and not _authenticate_request(request):
		_send_http_response(connection, 401, {"error": "Unauthorized"})
		return
	
	# Route request
	var response = _route_api_request(request)
	var status_code = 200 if response.has("error") == false else 400
	
	_send_http_response(connection, status_code, response)
	connection.disconnect_from_host()

func _parse_http_request(connection: StreamPeerTCP) -> Dictionary:
	var request_data = {}
	var bytes = connection.get_available_bytes()
	
	if bytes == 0:
		return request_data
	
	var data = connection.get_data(bytes)
	if data[0] != OK:
		return request_data
	
	var request_text = data[1].get_string_from_utf8()
	var lines = request_text.split("\n")
	
	if lines.is_empty():
		return request_data
	
	# Parse request line
	var request_line = lines[0].split(" ")
	if request_line.size() < 3:
		return request_data
	
	request_data["method"] = request_line[0]
	request_data["path"] = request_line[1]
	request_data["protocol"] = request_line[2]
	
	# Parse headers
	var headers = {}
	var body_start = -1
	
	for i in range(1, lines.size()):
		var line = lines[i].strip_edges()
		if line.is_empty():
			body_start = i + 1
			break
		
		var colon_pos = line.find(":")
		if colon_pos > 0:
			var key = line.substr(0, colon_pos).strip_edges()
			var value = line.substr(colon_pos + 1).strip_edges()
			headers[key] = value
	
	request_data["headers"] = headers
	
	# Parse body if present
	if body_start > 0 and body_start < lines.size():
		var body_lines = lines.slice(body_start)
		request_data["body"] = "\n".join(body_lines)
		
		# Parse JSON body
		if headers.get("Content-Type", "").begins_with("application/json"):
			var json = JSON.new()
			if json.parse(request_data.body) == OK:
				request_data["json"] = json.data
	
	return request_data

func _authenticate_request(request: Dictionary) -> bool:
	var headers = request.get("headers", {})
	var auth_header = headers.get("Authorization", "")
	
	if auth_header.begins_with("Bearer "):
		var token = auth_header.substr(7)
		return authentication_tokens.has(token)
	
	return false

func _route_api_request(request: Dictionary) -> Dictionary:
	var method = request.get("method", "")
	var path = request.get("path", "")
	var json_body = request.get("json", {})
	
	# Remove base path
	if path.begins_with(BASE_PATH):
		path = path.substr(BASE_PATH.length())
	
	var route_key = method + " " + path
	
	# Check for exact match
	if api_endpoints.has(route_key):
		return api_endpoints[route_key].call(request)
	
	# Check for parameterized routes
	for endpoint in api_endpoints:
		var endpoint_parts = endpoint.split(" ")
		var endpoint_method = endpoint_parts[0]
		var endpoint_path = endpoint_parts[1]
		
		if endpoint_method != method:
			continue
		
		if _matches_path(endpoint_path, path):
			var params = _extract_path_params(endpoint_path, path)
			return api_endpoints[endpoint].call(request, params)
	
	return {"error": "Endpoint not found"}

func _matches_path(endpoint_path: String, request_path: String) -> bool:
	var endpoint_parts = endpoint_path.split("/")
	var request_parts = request_path.split("/")
	
	if endpoint_parts.size() != request_parts.size():
		return false
	
	for i in range(endpoint_parts.size()):
		var endpoint_part = endpoint_parts[i]
		var request_part = request_parts[i]
		
		# Skip parameterized parts
		if endpoint_part.begins_with("{") and endpoint_part.ends_with("}"):
			continue
		
		if endpoint_part != request_part:
			return false
	
	return true

func _extract_path_params(endpoint_path: String, request_path: String) -> Dictionary:
	var params = {}
	var endpoint_parts = endpoint_path.split("/")
	var request_parts = request_path.split("/")
	
	for i in range(endpoint_parts.size()):
		var endpoint_part = endpoint_parts[i]
		var request_part = request_parts[i]
		
		if endpoint_part.begins_with("{") and endpoint_part.ends_with("}"):
			var param_name = endpoint_part.substr(1, endpoint_part.length() - 2)
			params[param_name] = request_part
	
	return params

func _send_http_response(connection: StreamPeerTCP, status_code: int, data: Dictionary) -> void:
	var json_string = JSON.stringify(data)
	var response = "HTTP/1.1 " + str(status_code) + " OK\r\n"
	response += "Content-Type: application/json\r\n"
	response += "Content-Length: " + str(json_string.length()) + "\r\n"
	response += "Access-Control-Allow-Origin: *\r\n"
	response += "Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS\r\n"
	response += "Access-Control-Allow-Headers: Content-Type, Authorization\r\n"
	response += "\r\n"
	response += json_string
	
	connection.put_data(response.to_utf8_buffer())

func _process_websocket_connections() -> void:
	# This would handle WebSocket connections for real-time updates
	# Implementation would require proper TCP server management
	pass

# API endpoint handlers
func _handle_get_devices(request: Dictionary) -> Dictionary:
	var devices = SmartHome.smart_home_manager.devices
	var device_list = []
	
	for device_id in devices:
		var device = devices[device_id]
		device_list.append({
			"id": device_id,
			"name": device.get("name", ""),
			"type": device.get("type", ""),
			"state": device.get("state", {}),
			"capabilities": device.get("capabilities", [])
		})
	
	return {"devices": device_list}

func _handle_get_device(request: Dictionary, params: Dictionary) -> Dictionary:
	var device_id = params.get("id", "")
	var devices = SmartHome.smart_home_manager.devices
	
	if devices.has(device_id):
		var device = devices[device_id]
		return {
			"id": device_id,
			"name": device.get("name", ""),
			"type": device.get("type", ""),
			"state": device.get("state", {}),
			"capabilities": device.get("capabilities", [])
		}
	else:
		return {"error": "Device not found"}

func _handle_update_device(request: Dictionary, params: Dictionary) -> Dictionary:
	var device_id = params.get("id", "")
	var json_body = request.get("json", {})
	var state = json_body.get("state", {})
	
	SmartHome.set_device_state(device_id, state)
	
	return {"success": true, "device_id": device_id, "new_state": state}

func _handle_get_scenes(request: Dictionary) -> Dictionary:
	var scenes = SmartHome.smart_home_manager.scenes
	var scene_list = []
	
	for scene_name in scenes:
		var scene = scenes[scene_name]
		scene_list.append({
			"name": scene_name,
			"display_name": scene.get("name", scene_name),
			"enabled": scene.get("enabled", true),
			"description": scene.get("description", "")
		})
	
	return {"scenes": scene_list}

func _handle_activate_scene(request: Dictionary, params: Dictionary) -> Dictionary:
	var scene_name = params.get("name", "")
	var success = SmartHome.activate_scene(scene_name)
	
	if success:
		return {"success": true, "scene": scene_name}
	else:
		return {"error": "Scene not found or activation failed"}

func _handle_get_automations(request: Dictionary) -> Dictionary:
	var automations = SmartHome.smart_home_manager.automations
	var automation_list = []
	
	for automation_id in automations:
		var automation = automations[automation_id]
		automation_list.append({
			"id": automation_id,
			"name": automation.get("name", ""),
			"enabled": automation.get("enabled", true),
			"triggers": automation.get("triggers", []),
			"actions": automation.get("actions", [])
		})
	
	return {"automations": automation_list}

func _handle_trigger_automation(request: Dictionary, params: Dictionary) -> Dictionary:
	var automation_id = params.get("id", "")
	var json_body = request.get("json", {})
	var trigger_data = json_body.get("data", {})
	
	var success = SmartHome.trigger_automation(automation_id, trigger_data)
	
	if success:
		return {"success": true, "automation_id": automation_id}
	else:
		return {"error": "Automation not found or trigger failed"}

func _handle_get_energy_data(request: Dictionary) -> Dictionary:
	if not SmartHome.smart_home_manager:
		return {"error": "Smart home manager not available"}
	
	# This would integrate with the energy monitor
	return {
		"current_consumption": 0.0,
		"device_breakdown": {},
		"consumption_history": [],
		"optimization_suggestions": []
	}

func _handle_get_voice_commands(request: Dictionary) -> Dictionary:
	var commands_file = FileAccess.open("res://data/voice_commands.json", FileAccess.READ)
	if commands_file:
		var json_string = commands_file.get_as_text()
		commands_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			return {"commands": json.data}
	
	return {"commands": {}}

func _handle_voice_speak(request: Dictionary) -> Dictionary:
	var json_body = request.get("json", {})
	var text = json_body.get("text", "")
	
	if not text.is_empty():
		SmartHome.speak_text(text)
		return {"success": true, "text": text}
	else:
		return {"error": "No text provided"}

func _handle_get_status(request: Dictionary) -> Dictionary:
	return {
		"status": "online",
		"version": API_VERSION,
		"features": {
			"rest_api": enable_rest_api,
			"websocket": enable_websocket,
			"authentication": require_authentication
		},
		"device_count": SmartHome.get_device_count(),
		"automation_count": SmartHome.get_automation_count(),
		"scene_count": SmartHome.get_scene_count()
	}

func _handle_send_notification(request: Dictionary) -> Dictionary:
	var json_body = request.get("json", {})
	var message = json_body.get("message", "")
	
	if not message.is_empty():
		SmartHome.send_notification(message)
		return {"success": true, "message": message}
	else:
		return {"error": "No message provided"}

# WebSocket message handling
func _handle_websocket_message(client_id: String, message: String) -> void:
	var json = JSON.new()
	var parse_result = json.parse(message)
	
	if parse_result != OK:
		push_error("[MobileCompanion] Invalid WebSocket message from client: ", client_id)
		return
	
	var data = json.data
	if not data is Dictionary:
		return
	
	var command_type = data.get("type", "")
	
	match command_type:
		"device_control":
			_handle_device_command(client_id, data)
		"scene_activation":
			_handle_scene_command(client_id, data)
		"voice_command":
			_handle_voice_command(client_id, data)
		"subscribe":
			_handle_subscription(client_id, data)
		_:
			print("[MobileCompanion] Unknown command type: ", command_type)

func _handle_device_command(client_id: String, data: Dictionary) -> void:
	var device_id = data.get("device_id", "")
	var action = data.get("action", "")
	var parameters = data.get("parameters", {})
	
	match action:
		"turn_on":
			SmartHome.set_device_state(device_id, {"on": true})
		"turn_off":
			SmartHome.set_device_state(device_id, {"on": false})
		"set_brightness":
			SmartHome.set_device_state(device_id, {"brightness": parameters.get("brightness", 255)})
		"set_temperature":
			SmartHome.set_device_state(device_id, {"target_temperature": parameters.get("temperature", 72)})
		_:
			print("[MobileCompanion] Unknown device action: ", action)

func _handle_scene_command(client_id: String, data: Dictionary) -> void:
	var scene_name = data.get("scene_name", "")
	SmartHome.activate_scene(scene_name)

func _handle_voice_command(client_id: String, data: Dictionary) -> void:
	var text = data.get("text", "")
	var confidence = data.get("confidence", 1.0)
	
	SmartHome.process_voice_command(text, confidence)

func _handle_subscription(client_id: String, data: Dictionary) -> void:
	var subscription_type = data.get("subscription", "")
	
	# This would handle real-time subscriptions
	# Implementation would track which clients want which updates
	print("[MobileCompanion] Client ", client_id, " subscribed to: ", subscription_type)

# Public API
func generate_auth_token(client_info: Dictionary) -> String:
	var token = _generate_random_token()
	authentication_tokens[token] = {
		"client_info": client_info,
		"created": Time.get_unix_time_from_system(),
		"last_used": Time.get_unix_time_from_system()
	}
	return token

func revoke_auth_token(token: String) -> void:
	authentication_tokens.erase(token)

func get_client_count() -> int:
	return mobile_clients.size()

func get_api_status() -> Dictionary:
	return {
		"rest_api_enabled": enable_rest_api,
		"websocket_enabled": enable_websocket,
		"authentication_required": require_authentication,
		"active_clients": mobile_clients.size(),
		"api_port": api_port,
		"websocket_port": websocket_port
	}

func _generate_random_token() -> String:
	var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
	var token = ""
	
	for i in range(32):
		var random_index = randi() % chars.length()
		token += chars[random_index]
	
	return token

func cleanup() -> void:
	if http_server:
		http_server.stop()
	
	if websocket_server and websocket_server.get_ready_state() == WebSocketPeer.STATE_OPEN:
		websocket_server.close()
	
	mobile_clients.clear()
	authentication_tokens.clear()
