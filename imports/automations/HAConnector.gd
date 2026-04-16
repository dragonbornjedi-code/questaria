extends Node
## Home Assistant Connector - Bridges Godot with HA smart home
## NOTE: This is an autoload singleton - access via HAConnector global
## Handles quest verification, notifications, and device control

signal ha_connected()
signal ha_disconnected()
signal quest_triggered(quest_id: String)
signal motion_detected(sensor_id: String)
signal verification_received(quest_id: String, success: bool)
signal lockout_triggered()
signal lockout_cleared()
signal scheduled_quest_received(quest_id: String, source: String, urgent: bool)

const DEFAULT_HA_URL := "http://homeassistant.local:8123"
const WEBHOOK_PATH := "/api/webhook"
const WS_PATH := "/api/websocket"

var ha_url := ""
var ha_token := ""
var is_connected := false

var http_request: HTTPRequest
var websocket: WebSocketPeer
var pending_verifications: Dictionary = {}  # quest_id -> timer


func _ready() -> void:
	# Load HA config from environment or settings
	_load_config()

	# Create HTTP request node for webhooks
	http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.request_completed.connect(_on_http_completed)

	# Initialize websocket for real-time communication
	websocket = WebSocketPeer.new()

	# Try to connect
	if ha_url != "":
		connect_to_ha()


func _load_config() -> void:
	# Try to load from config file
	var config_path := "user://ha_config.cfg"
	if FileAccess.file_exists(config_path):
		var config := ConfigFile.new()
		if config.load(config_path) == OK:
			ha_url = config.get_value("homeassistant", "url", DEFAULT_HA_URL)
			ha_token = config.get_value("homeassistant", "token", "")
	else:
		ha_url = DEFAULT_HA_URL
		print("[HAConnector] No config found, using defaults")


func _process(_delta: float) -> void:
	if websocket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		websocket.poll()
		while websocket.get_available_packet_count() > 0:
			var packet := websocket.get_packet()
			_handle_ws_message(packet.get_string_from_utf8())


## Connect to Home Assistant
func connect_to_ha() -> void:
	if ha_url == "":
		push_warning("[HAConnector] No HA URL configured")
		return

	var ws_url := ha_url.replace("http://", "ws://").replace("https://", "wss://") + WS_PATH
	var err := websocket.connect_to_url(ws_url)
	if err != OK:
		push_error("[HAConnector] Failed to connect to HA WebSocket: %d" % err)
		return

	print("[HAConnector] Connecting to Home Assistant at %s" % ha_url)


func _handle_ws_message(message: String) -> void:
	var json := JSON.new()
	if json.parse(message) != OK:
		return

	var data: Dictionary = json.data
	var msg_type: String = data.get("type", "")

	match msg_type:
		"auth_required":
			_send_auth()
		"auth_ok":
			is_connected = true
			ha_connected.emit()
			print("[HAConnector] Connected to Home Assistant")
			_subscribe_to_events()
		"auth_invalid":
			push_error("[HAConnector] HA authentication failed")
			ha_disconnected.emit()
		"event":
			_handle_event(data.get("event", {}))
		"result":
			pass  # Handle command results


func _send_auth() -> void:
	if ha_token == "":
		push_warning("[HAConnector] No HA token configured")
		return

	var auth_msg := {
		"type": "auth",
		"access_token": ha_token
	}
	websocket.send_text(JSON.stringify(auth_msg))


func _subscribe_to_events() -> void:
	# Subscribe to relevant events
	var subscribe := {
		"id": 1,
		"type": "subscribe_events",
		"event_type": "ezra_quest"
	}
	websocket.send_text(JSON.stringify(subscribe))


func _handle_event(event: Dictionary) -> void:
	var event_type: String = event.get("event_type", "")
	var event_data: Dictionary = event.get("data", {})

	match event_type:
		"ezra_quest_trigger":
			var quest_id: String = event_data.get("quest_id", "")
			if quest_id != "":
				quest_triggered.emit(quest_id)
				print("[HAConnector] Quest triggered by HA: %s" % quest_id)

		"ezra_scheduled_quest":
			# Scheduled quest from HA automation (e.g., morning routine, bedtime)
			var quest_id: String = event_data.get("quest_id", "")
			var source: String = event_data.get("source", "Home Assistant Schedule")
			var urgent: bool = event_data.get("urgent", false)
			if quest_id != "":
				scheduled_quest_received.emit(quest_id, source, urgent)
				quest_triggered.emit(quest_id)  # Also emit regular trigger
				print("[HAConnector] Scheduled quest from HA: %s (source: %s, urgent: %s)" % [quest_id, source, urgent])

		"ezra_motion":
			var sensor_id: String = event_data.get("sensor", "")
			motion_detected.emit(sensor_id)
			_check_motion_verification(sensor_id)

		"ezra_lockout":
			var action: String = event_data.get("action", "")
			if action == "activate":
				lockout_triggered.emit()
			elif action == "clear":
				lockout_cleared.emit()


## Send webhook to Home Assistant
func send_webhook(webhook_id: String, data: Dictionary) -> void:
	if ha_url == "":
		return

	var url := ha_url + WEBHOOK_PATH + "/" + webhook_id
	var headers := ["Content-Type: application/json"]
	var body := JSON.stringify(data)

	http_request.request(url, headers, HTTPClient.METHOD_POST, body)


## Notify HA that a quest was started
func notify_quest_start(quest_id: String, category: String, verification: String) -> void:
	send_webhook("ezra_quest_start", {
		"quest_id": quest_id,
		"category": category,
		"verification": verification,
		"timestamp": Time.get_datetime_string_from_system()
	})
	print("[HAConnector] Notified HA: Quest started %s" % quest_id)


## Notify HA that a quest was completed
func notify_quest_complete(quest_id: String, success: bool, xp: int, gold: int) -> void:
	send_webhook("ezra_quest_complete", {
		"quest_id": quest_id,
		"success": success,
		"xp": xp,
		"gold": gold,
		"timestamp": Time.get_datetime_string_from_system()
	})
	print("[HAConnector] Notified HA: Quest completed %s (success: %s)" % [quest_id, success])


## Request motion sensor verification for a quest
func request_motion_verification(quest_id: String, sensor_id: String, timeout: float) -> void:
	pending_verifications[sensor_id] = quest_id

	# Create timeout timer
	var timer := get_tree().create_timer(timeout)
	timer.timeout.connect(func():
		if sensor_id in pending_verifications:
			pending_verifications.erase(sensor_id)
			verification_received.emit(quest_id, false)
			print("[HAConnector] Motion verification timeout for %s" % quest_id)
	)

	send_webhook("ezra_verification_request", {
		"quest_id": quest_id,
		"sensor": sensor_id,
		"timeout": timeout
	})


func _check_motion_verification(sensor_id: String) -> void:
	if sensor_id in pending_verifications:
		var quest_id: String = pending_verifications[sensor_id]
		pending_verifications.erase(sensor_id)
		verification_received.emit(quest_id, true)
		print("[HAConnector] Motion verified for %s" % quest_id)


## Request device lockout
func request_lockout(reason: String) -> void:
	send_webhook("ezra_lockout", {
		"action": "activate",
		"reason": reason,
		"timestamp": Time.get_datetime_string_from_system()
	})


## Clear device lockout
func clear_lockout(code: String) -> void:
	send_webhook("ezra_lockout", {
		"action": "clear",
		"code": code,
		"timestamp": Time.get_datetime_string_from_system()
	})


## Request TTS announcement
func announce(message: String, voice: String = "dragon") -> void:
	send_webhook("ezra_announce", {
		"message": message,
		"voice": voice
	})


## Trigger celebration (lights, sounds)
func celebrate(level: String = "normal") -> void:
	send_webhook("ezra_celebrate", {
		"level": level  # "normal", "big", "epic"
	})


func _on_http_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code != 200:
		push_warning("[HAConnector] Webhook response: %d" % response_code)


## Save configuration
func save_config(url: String, token: String) -> void:
	ha_url = url
	ha_token = token

	var config := ConfigFile.new()
	config.set_value("homeassistant", "url", url)
	config.set_value("homeassistant", "token", token)
	config.save("user://ha_config.cfg")

	print("[HAConnector] Config saved")


## Check if hardware is available for a quest
func check_hardware_available(requirements: Array) -> Dictionary:
	var result := {
		"available": true,
		"missing": []
	}

	# In real implementation, check actual hardware
	# For now, return what we expect to have
	for req in requirements:
		match req:
			"motion_sensor":
				# Check if HA has motion sensors configured
				pass
			"webcam":
				# Check for camera
				if not _has_camera():
					result.available = false
					result.missing.append("webcam")
			"microphone":
				# Check for mic
				if not _has_microphone():
					result.available = false
					result.missing.append("microphone")
			"wii":
				# Check for Wii controller
				pass

	return result


func _has_camera() -> bool:
	# Check if camera available
	return true  # Placeholder


func _has_microphone() -> bool:
	# Check if microphone available
	return true  # Placeholder
