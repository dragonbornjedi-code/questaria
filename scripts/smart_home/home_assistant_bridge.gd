Qextends Node
## Home Assistant bridge for Questaria smart home integration

signal device_state_changed(device_id: String, state: Dictionary)
signal automation_triggered(automation_id: String, data: Dictionary)
signal ha_connected()
signal ha_disconnected()
signal ha_error(error: String)

@export var ha_url: String = ""
@export var access_token: String = ""
@export var auto_reconnect: bool = true
@export var reconnect_interval: float = 5.0

var http_client: HTTPRequest
var websocket_client: WebSocketPeer
var is_connected: bool = false
var reconnect_timer: Timer
var ha_devices: Dictionary = {}
var ha_automations: Dictionary = {}
var _service_response: Dictionary = {}

const HA_API_BASE = "/api"
const WEBSOCKET_PATH = "/api/websocket"

func _ready() -> void:
	http_client = HTTPRequest.new()
	add_child(http_client)
	http_client.request_completed.connect(_on_http_request_completed)
	
	websocket_client = WebSocketPeer.new()
	
	reconnect_timer = Timer.new()
	reconnect_timer.wait_time = reconnect_interval
	reconnect_timer.timeout.connect(_attempt_reconnect)
	add_child(reconnect_timer)
	
	# Load HA Green credentials from secret-tool
	_load_ha_credentials()

func _load_ha_credentials() -> void:
	print("[HomeAssistant] Loading HA Green credentials from secret-tool")
	
	# Use OS.execute to call secret-tool for HA Green URL
	var output = []
	var exit_code = OS.execute("secret-tool", ["lookup", "Title", "ha_green_tailscale"], output, true, true)
	if exit_code == 0 and output.size() > 0:
		ha_url = output[0].strip_edges()
		print("[HomeAssistant] Loaded HA URL: ", ha_url)
	else:
		push_error("[HomeAssistant] Failed to load HA URL from secret-tool")
		ha_error.emit("Failed to load HA URL from secret-tool")
		return
	
	# Use OS.execute to call secret-tool for HA Green token
	output.clear()
	exit_code = OS.execute("secret-tool", ["lookup", "Title", "ha_green_token"], output, true, true)
	if exit_code == 0 and output.size() > 0:
		access_token = output[0].strip_edges()
		print("[HomeAssistant] Loaded HA token successfully")
	else:
		push_error("[HomeAssistant] Failed to load HA token from secret-tool")
		ha_error.emit("Failed to load HA token from secret-tool")
		return

func connect_to_home_assistant() -> void:
	print("[HomeAssistant] Connecting to Home Assistant at: ", ha_url)
	
	# Test connection with API call
	if ha_url.is_empty():
		push_error("[HomeAssistant] HA URL is empty")
		ha_error.emit("HA URL not loaded")
		_schedule_reconnect()
		return
		
	var url = ha_url + HA_API_BASE + "/config"
	var headers = ["Authorization: Bearer " + access_token]
	var error = http_client.request(url, headers)
	
	if error != OK:
		push_error("[HomeAssistant] Failed to connect to Home Assistant: ", error)
		ha_error.emit("Connection failed: " + str(error))
		_schedule_reconnect()

# HA Green Service Methods for Proxies
func call_service(domain: String, service: String, data: Dictionary) -> Dictionary:
	if not is_connected:
		push_error("[HomeAssistant] Not connected to HA Green")
		return {}
	
	var url = ha_url + HA_API_BASE + "/services/" + domain + "/" + service
	var headers = ["Authorization: Bearer " + access_token, "Content-Type: application/json"]
	var json_data = JSON.stringify(data)
	
	print("[HomeAssistant] Calling HA Green service: ", domain, ".", service)
	
	# Clear previous response
	_service_response.clear()
	
	var error = http_client.request(url, headers, HTTPClient.METHOD_POST, json_data)
	if error != OK:
		push_error("[HomeAssistant] Failed to call service: ", error)
		return {}
	
	# Wait for response
	var timeout = 5.0
	var start_time = Time.get_time_dict_from_system()
	
	while _service_response.is_empty() and (Time.get_time_dict_from_system().unix_timestamp - start_time.unix_timestamp) < timeout:
		await get_tree().process_frame
	
	if _service_response.is_empty():
		push_error("[HomeAssistant] Service call timeout")
		return {}
	
	var response = _service_response.duplicate()
	_service_response.clear()
	return response

func subscribe_to_mqtt_topic(topic: String) -> void:
	if is_connected:
		call_service("mqtt", "subscribe", {"topic": topic})

func unsubscribe_from_mqtt_topic(topic: String) -> void:
	if is_connected:
		call_service("mqtt", "unsubscribe", {"topic": topic})

func publish_mqtt_message(topic: String, message: String) -> void:
	if is_connected:
		call_service("mqtt", "publish", {"topic": topic, "message": message})

func subscribe_to_node_red_events() -> void:
	if is_connected:
		call_service("node_red", "subscribe_events", {})

func trigger_node_red_flow(flow_id: String, data: Dictionary) -> void:
	if is_connected:
		call_service("node_red", "trigger_flow", {"flow_id": flow_id, "data": data})

func send_node_red_game_event(event_type: String, data: Dictionary) -> void:
	if is_connected:
		call_service("node_red", "game_event", {"event_type": event_type, "data": data})

func connect_to_wyoming_service() -> void:
	if is_connected:
		call_service("wyoming", "connect", {})

func start_wyoming_transcription() -> void:
	if is_connected:
		call_service("wyoming", "start_transcription", {})

func wyoming_speak(text: String) -> void:
	if is_connected:
		call_service("wyoming", "speak", {"text": text})

func wyoming_voice_command(text: String) -> void:
	if is_connected:
		call_service("wyoming", "voice_command", {"text": text})

func get_tts_voices() -> Array[String]:
	if is_connected:
		var result = await call_service("tts", "get_voices", {})
		if result.has("voices"):
			return result.voices
	return ["en_US-lessac-medium"]

func get_whisper_models() -> Array[String]:
	if is_connected:
		var result = await call_service("whisper", "get_models", {})
		if result.has("models"):
			return result.models
	return ["tiny", "base", "small", "medium"]

func send_whisper_audio_chunk(audio_data: PackedByteArray) -> void:
	if is_connected:
		call_service("whisper", "process_audio_chunk", {"audio": audio_data})

func _on_http_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		var error_msg = "[HomeAssistant] HTTP request failed: " + str(response_code)
		push_error(error_msg)
		ha_error.emit(error_msg)
		_schedule_reconnect()
		return
	
	var json_string = body.get_string_from_utf8()
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	# Check if this is a service response
	if not _service_response.is_empty():
		_service_response = json.data if parse_result == OK else {}
		return
	
	if parse_result != OK:
		push_error("[HomeAssistant] Failed to parse Home Assistant response")
		ha_error.emit("Invalid response format")
		return
	
	var data = json.data
	if data is Dictionary:
		print("[HomeAssistant] Connected to Home Assistant: ", data.get("version", "unknown"))
		ha_connected.emit()
		_connect_websocket()
		_discover_devices()
		_discover_automations()

func _connect_websocket() -> void:
	var ws_url = ha_url.replace("http://", "ws://").replace("https://", "wss://") + WEBSOCKET_PATH
	var error = websocket_client.connect_to_url(ws_url)
	
	if error != OK:
		push_error("[HomeAssistant] Failed to connect WebSocket: ", error)
		ha_error.emit("WebSocket connection failed")
		return
	
	print("[HomeAssistant] Connecting WebSocket to: ", ws_url)

func _process(_delta: float) -> void:
	if websocket_client.get_ready_state() == WebSocketPeer.STATE_OPEN:
		websocket_client.poll()
		
		while websocket_client.get_available_packet_count() > 0:
			var packet = websocket_client.get_packet()
			var message = packet.get_string_from_utf8()
			_handle_websocket_message(message)

func _handle_websocket_message(message: String) -> void:
	var json = JSON.new()
	var parse_result = json.parse(message)
	
	if parse_result != OK:
		print("[HomeAssistant] Invalid WebSocket message: ", message)
		return
	
	var data = json.data
	if not data is Dictionary:
		return
	
	var message_type = data.get("type", "")
	
	match message_type:
		"auth_required":
			_send_websocket_auth()
		"auth_ok":
			print("[HomeAssistant] WebSocket authenticated")
			is_connected = true
			_subscribe_to_events()
		"auth_invalid":
			push_error("[HomeAssistant] WebSocket authentication failed")
			ha_error.emit("Authentication failed")
		"event":
			_handle_ha_event(data)
		"result":
			_handle_command_result(data)
		_:
			print("[HomeAssistant] Unknown WebSocket message type: ", message_type)

func _send_websocket_auth() -> void:
	var auth_message = {
		"type": "auth",
		"access_token": access_token
	}
	var json_string = JSON.stringify(auth_message)
	websocket_client.send_text(json_string)

func _subscribe_to_events() -> void:
	var subscribe_message = {
		"type": "subscribe_events",
		"event_type": "state_changed"
	}
	var json_string = JSON.stringify(subscribe_message)
	websocket_client.send_text(json_string)

func _handle_ha_event(data: Dictionary) -> void:
	var event = data.get("event", {})
	var event_type = event.get("event_type", "")
	
	if event_type == "state_changed":
		var event_data = event.get("data", {})
		var entity_id = event_data.get("entity_id", "")
		var new_state = event_data.get("new_state", {})
		
		if not entity_id.is_empty() and new_state is Dictionary:
			var state_info = {
				"state": new_state.get("state"),
				"attributes": new_state.get("attributes", {}),
				"last_changed": new_state.get("last_changed"),
				"last_updated": new_state.get("last_updated")
			}
			
			device_state_changed.emit(entity_id, state_info)
			print("[HomeAssistant] State changed: ", entity_id, " -> ", state_info.state)

func _handle_command_result(data: Dictionary) -> void:
	var success = data.get("success", false)
	if not success:
		var error = data.get("error", "Unknown error")
		print("[HomeAssistant] Command failed: ", error)

func discover_devices() -> void:
	var url = ha_url + HA_API_BASE + "/states"
	var headers = ["Authorization: Bearer " + access_token]
	var error = http_client.request(url, headers)
	
	if error != OK:
		push_error("[HomeAssistant] Failed to discover devices: ", error)
		return
	
	print("[HomeAssistant] Discovering devices...")

func _discover_devices() -> void:
	discover_devices()

func discover_automations() -> void:
	var url = ha_url + HA_API_BASE + "/config/automation/config"
	var headers = ["Authorization: Bearer " + access_token]
	var error = http_client.request(url, headers)
	
	if error != OK:
		push_error("[HomeAssistant] Failed to discover automations: ", error)
		return
	
	print("[HomeAssistant] Discovering automations...")

func _discover_automations() -> void:
	discover_automations()

func set_device_state(entity_id: String, state: Dictionary) -> void:
	var service_data = {
		"entity_id": entity_id
	}
	
	# Merge state data into service data
	for key in state:
		service_data[key] = state[key]
	
	var service_call = {
		"type": "call_service",
		"domain": entity_id.split(".")[0],
		"service": "turn_on" if state.get("on", false) else "turn_off",
		"service_data": service_data
	}
	
	var json_string = JSON.stringify(service_call)
	websocket_client.send_text(json_string)
	
	print("[HomeAssistant] Setting state for ", entity_id, ": ", state)

func trigger_automation(automation_id: String, variables: Dictionary = {}) -> void:
	var service_call = {
		"type": "call_service",
		"domain": "automation",
		"service": "trigger",
		"service_data": {
			"entity_id": automation_id,
			"variables": variables
		}
	}
	
	var json_string = JSON.stringify(service_call)
	websocket_client.send_text(json_string)
	
	print("[HomeAssistant] Triggering automation: ", automation_id)

func get_device_states() -> Dictionary:
	return ha_devices

func get_automation_list() -> Dictionary:
	return ha_automations

func _schedule_reconnect() -> void:
	if not auto_reconnect:
		return
	
	print("[HomeAssistant] Scheduling reconnect in ", reconnect_interval, " seconds")
	reconnect_timer.start()

func _attempt_reconnect() -> void:
	print("[HomeAssistant] Attempting to reconnect to Home Assistant")
	connect_to_home_assistant()

func disconnect_from_home_assistant() -> void:
	is_connected = false
	reconnect_timer.stop()
	
	if websocket_client.get_ready_state() == WebSocketPeer.STATE_OPEN:
		websocket_client.close()
	
	ha_disconnected.emit()
	print("[HomeAssistant] Disconnected from Home Assistant")

func is_ha_connected() -> bool:
	return is_connected

func get_connection_status() -> String:
	if not is_connected:
		return "Disconnected"
	
	match websocket_client.get_ready_state():
		WebSocketPeer.STATE_CONNECTING:
			return "Connecting"
		WebSocketPeer.STATE_OPEN:
			return "Connected"
		WebSocketPeer.STATE_CLOSING:
			return "Closing"
		WebSocketPeer.STATE_CLOSED:
			return "Closed"
		_:
			return "Unknown"

func set_home_assistant_settings(url: String, token: String) -> void:
	ha_url = url
	access_token = token
	
	if is_connected:
		disconnect_from_home_assistant()
		connect_to_home_assistant()
