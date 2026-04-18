extends Node
## PhoenixBridge — Canonical Bridge to Victoria API and Smart Home
##
## This bridge handles all event publishing from Godot to the backend.
## It uses the Victoria API endpoint for MQTT publishing.

signal bridge_connected()
signal bridge_disconnected()
signal bridge_error(error: String)

const VICTORIA_API_URL := "http://127.0.0.1:3001"
const PUBLISH_ENDPOINT := "/api/mqtt/publish"

var _is_connected: bool = true # Assume local connectivity for now

func connect_bridge() -> void:
	print("PhoenixBridge: Connecting...")
	_is_connected = true
	bridge_connected.emit()
	print("PhoenixBridge: Connected.")

func disconnect_bridge() -> void:
	print("PhoenixBridge: Disconnecting...")
	_is_connected = false
	bridge_disconnected.emit()
	print("PhoenixBridge: Disconnected.")

func is_bridge_connected() -> bool:
	return _is_connected

func publish_quest_start(quest_id: String, realm: String) -> void:
	var payload = JSON.stringify({'quest_id': quest_id, 'realm': realm, 'timestamp': Time.get_unix_time_from_system()})
	_publish('questaria/events/quest_start', payload)

func publish_regulation_change(state: String) -> void:
	var payload = JSON.stringify({'state': state, 'timestamp': Time.get_unix_time_from_system()})
	var topic = 'questaria/events/regulation_stormy' if state == 'stormy' else 'questaria/events/regulation_change'
	_publish(topic, payload)

func publish_quest_complete(quest_id: String, xp: int, realm: String) -> void:
	var payload = JSON.stringify({'quest_id': quest_id, 'xp': xp, 'realm': realm, 'timestamp': Time.get_unix_time_from_system()})
	_publish('questaria/events/quest_complete', payload)

func publish_movement_break(suggestion: String) -> void:
	var payload = JSON.stringify({'suggestion': suggestion, 'timestamp': Time.get_unix_time_from_system()})
	_publish('questaria/events/movement_break_needed', payload)

func publish_tier_up(tier_name: String) -> void:
	var payload = JSON.stringify({'tier_name': tier_name, 'timestamp': Time.get_unix_time_from_system()})
	_publish('questaria/events/tier_up', payload)

func _publish(topic: String, payload: String) -> void:
	var http := HTTPRequest.new()
	if get_tree() and get_tree().root:
		get_tree().root.add_child(http)
		http.timeout = 3.0
		http.request_completed.connect(func(_r, _c, _h, _b): http.queue_free())
		
		# Ensure payload is parsed as a dictionary if it's already a JSON string
		var json = JSON.new()
		var p_data = {}
		if json.parse(payload) == OK:
			p_data = json.data
			
		var body := JSON.stringify({
			"topic": topic,
			"payload": p_data
		})
		
		var err := http.request(
			VICTORIA_API_URL + PUBLISH_ENDPOINT,
			["Content-Type: application/json"],
			HTTPClient.METHOD_POST,
			body
		)
		
		if err != OK:
			push_warning("PhoenixBridge: Failed to publish to %s: %d" % [topic, err])
