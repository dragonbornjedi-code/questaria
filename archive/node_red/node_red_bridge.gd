@tool
extends Node
## Node-RED bridge integration for Questaria
## Provides bidirectional communication with Node-RED flows

signal node_red_connected()
signal node_red_disconnected()
signal message_received(topic: String, payload: Dictionary)
signal flow_triggered(flow_id: String, data: Dictionary)
signal node_red_error(error: String)

@export var node_red_url: String = "http://localhost:1880"
@export var mqtt_broker: String = "localhost"
@export var mqtt_port: int = 1883
@export var auto_reconnect: bool = true
@export var reconnect_interval: float = 5.0

var http_client: HTTPRequest
var mqtt_client: Node
var is_connected: bool = false
var reconnect_timer: Timer
var node_red_flows: Dictionary = {}
var message_queue: Array[Dictionary] = []

# Node-RED API endpoints
const NODE_RED_API_BASE = "/api"
const FLOWS_ENDPOINT = "/flows"
const INJECT_ENDPOINT = "/inject"
const NODES_ENDPOINT = "/nodes"

func _ready() -> void:
	http_client = HTTPRequest.new()
	add_child(http_client)
	http_client.request_completed.connect(_on_http_request_completed)
	
	mqtt_client = preload("res://addons/mqtt/mqtt.gd").new()
	add_child(mqtt_client)
	mqtt_client.received_message.connect(_on_mqtt_message_received)
	mqtt_client.broker_connected.connect(_on_mqtt_connected)
	mqtt_client.broker_disconnected.connect(_on_mqtt_disconnected)
	
	reconnect_timer = Timer.new()
	reconnect_timer.wait_time = reconnect_interval
	reconnect_timer.timeout.connect(_attempt_reconnect)
	add_child(reconnect_timer)
	
	_connect_to_node_red()

func _process(_delta: float) -> void:
	if not message_queue.is_empty() and is_connected:
		var message = message_queue.pop_front()
		_send_mqtt_message(message.topic, message.payload)

func _connect_to_node_red() -> void:
	print("[NodeRED] Connecting to Node-RED at: ", node_red_url)
	
	# Test Node-RED connection by getting flows
	var url = node_red_url + NODE_RED_API_BASE + FLOWS_ENDPOINT
	var error = http_client.request(url)
	
	if error != OK:
		push_error("[NodeRED] Failed to connect to Node-RED: ", error)
		node_red_error.emit("Connection failed: " + str(error))
		_schedule_reconnect()

func _on_http_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		var error_msg = "[NodeRED] HTTP request failed: " + str(response_code)
		push_error(error_msg)
		node_red_error.emit(error_msg)
		_schedule_reconnect()
		return
	
	var json_string = body.get_string_from_utf8()
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		push_error("[NodeRED] Failed to parse Node-RED response")
		node_red_error.emit("Invalid response format")
		return
	
	var data = json.data
	if data is Array:
		_parse_flows(data)
		_connect_mqtt()
	else:
		push_error("[NodeRED] Unexpected response format from Node-RED")
		node_red_error.emit("Unexpected response format")

func _parse_flows(flows: Array) -> void:
	node_red_flows.clear()
	
	for flow in flows:
		if flow.has("id") and flow.has("name"):
			node_red_flows[flow.id] = {
				"name": flow.name,
				"type": flow.get("type", "flow"),
				"nodes": flow.get("nodes", []),
				"disabled": flow.get("disabled", false)
			}
	
	print("[NodeRED] Loaded ", node_red_flows.size(), " flows")

func _connect_mqtt() -> void:
	var mqtt_url = "tcp://" + mqtt_broker + ":" + str(mqtt_port)
	mqtt_client.connect_to_broker(mqtt_url)
	
	# Subscribe to Node-RED topics
	mqtt_client.subscribe("questaria/input/#")
	mqtt_client.subscribe("questaria/flow/#")

func _on_mqtt_connected() -> void:
	print("[NodeRED] MQTT connected to broker")
	is_connected = true
	node_red_connected.emit()
	
	# Send queued messages
	while not message_queue.is_empty():
		var message = message_queue.pop_front()
		_send_mqtt_message(message.topic, message.payload)

func _on_mqtt_disconnected() -> void:
	print("[NodeRED] MQTT disconnected from broker")
	is_connected = false
	node_red_disconnected.emit()
	
	if auto_reconnect:
		_schedule_reconnect()

func _on_mqtt_message_received(topic: String, message: String) -> void:
	var json = JSON.new()
	var parse_result = json.parse(message)
	
	if parse_result != OK:
		print("[NodeRED] Received non-JSON message on topic: ", topic)
		return
	
	var payload = json.data
	if not payload is Dictionary:
		return
	
	# Handle different message types
	if topic.begins_with("questaria/flow/"):
		var flow_id = topic.split("/")[-1]
		flow_triggered.emit(flow_id, payload)
	
	message_received.emit(topic, payload)

func _send_mqtt_message(topic: String, payload: Dictionary) -> void:
	if not is_connected:
		message_queue.append({"topic": topic, "payload": payload})
		return
	
	var json_string = JSON.stringify(payload)
	mqtt_client.publish(topic, json_string)

func trigger_flow(flow_id: String, data: Dictionary = {}) -> bool:
	if not node_red_flows.has(flow_id):
		push_error("[NodeRED] Flow not found: ", flow_id)
		return false
	
	if node_red_flows[flow_id].disabled:
		push_warning("[NodeRED] Flow is disabled: ", flow_id)
		return false
	
	# Send trigger message via MQTT
	var trigger_topic = "questaria/trigger/" + flow_id
	var trigger_payload = {
		"flow_id": flow_id,
		"timestamp": Time.get_unix_time_from_system(),
		"data": data
	}
	
	_send_mqtt_message(trigger_topic, trigger_payload)
	print("[NodeRED] Triggered flow: ", flow_id)
	return true

func send_to_node_red(node_id: String, data: Dictionary) -> bool:
	var node_topic = "questaria/node/" + node_id
	var node_payload = {
		"node_id": node_id,
		"timestamp": Time.get_unix_time_from_system(),
		"data": data
	}
	
	_send_mqtt_message(node_topic, node_payload)
	return true

func get_flows() -> Dictionary:
	return node_red_flows

func get_flow_info(flow_id: String) -> Dictionary:
	return node_red_flows.get(flow_id, {})

func is_flow_enabled(flow_id: String) -> bool:
	var flow_info = node_red_flows.get(flow_id, {})
	return not flow_info.get("disabled", true)

func create_flow(flow_name: String, nodes: Array = []) -> String:
	var flow_data = {
		"name": flow_name,
		"type": "flow",
		"nodes": nodes,
		"disabled": false
	}
	
	var url = node_red_url + NODE_RED_API_BASE + FLOWS_ENDPOINT
	var json_body = JSON.stringify([flow_data])
	
	var error = http_client.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, json_body)
	if error != OK:
		push_error("[NodeRED] Failed to create flow: ", error)
		return ""
	
	print("[NodeRED] Creating flow: ", flow_name)
	return ""

func delete_flow(flow_id: String) -> bool:
	var url = node_red_url + NODE_RED_API_BASE + FLOWS_ENDPOINT + "/" + flow_id
	var error = http_client.request(url, [], HTTPClient.METHOD_DELETE)
	
	if error != OK:
		push_error("[NodeRED] Failed to delete flow: ", error)
		return false
	
	print("[NodeRED] Deleting flow: ", flow_id)
	return true

func deploy_flows() -> bool:
	var url = node_red_url + NODE_RED_API_BASE + FLOWS_ENDPOINT
	var error = http_client.request(url, [], HTTPClient.METHOD_POST)
	
	if error != OK:
		push_error("[NodeRED] Failed to deploy flows: ", error)
		return false
	
	print("[NodeRED] Deploying flows")
	return true

func send_game_event(event_type: String, event_data: Dictionary) -> void:
	var event_topic = "questaria/events/" + event_type
	var event_payload = {
		"event_type": event_type,
		"timestamp": Time.get_unix_time_from_system(),
		"data": event_data
	}
	
	_send_mqtt_message(event_topic, event_payload)

func send_player_data(player_data: Dictionary) -> void:
	var player_topic = "questaria/player"
	var player_payload = {
		"timestamp": Time.get_unix_time_from_system(),
		"data": player_data
	}
	
	_send_mqtt_message(player_topic, player_payload)

func send_world_state(world_data: Dictionary) -> void:
	var world_topic = "questaria/world"
	var world_payload = {
		"timestamp": Time.get_unix_time_from_system(),
		"data": world_data
	}
	
	_send_mqtt_message(world_topic, world_payload)

func send_automation_trigger(trigger_name: String, trigger_data: Dictionary) -> void:
	var trigger_topic = "questaria/automation/" + trigger_name
	var trigger_payload = {
		"trigger": trigger_name,
		"timestamp": Time.get_unix_time_from_system(),
		"data": trigger_data
	}
	
	_send_mqtt_message(trigger_topic, trigger_payload)

func _schedule_reconnect() -> void:
	if not auto_reconnect:
		return
	
	print("[NodeRED] Scheduling reconnect in ", reconnect_interval, " seconds")
	reconnect_timer.start()

func _attempt_reconnect() -> void:
	print("[NodeRED] Attempting to reconnect to Node-RED")
	_connect_to_node_red()

func set_node_red_settings(url: String, broker: String = "", port: int = 1883) -> void:
	node_red_url = url
	
	if not broker.is_empty():
		mqtt_broker = broker
		mqtt_port = port
	
	if is_connected:
		disconnect_from_node_red()
		_connect_to_node_red()

func disconnect_from_node_red() -> void:
	is_connected = false
	reconnect_timer.stop()
	
	if mqtt_client:
		mqtt_client.disconnect_from_server()
	
	node_red_disconnected.emit()
	print("[NodeRED] Disconnected from Node-RED")

func is_node_red_connected() -> bool:
	return is_connected

func get_connection_status() -> String:
	if not is_connected:
		return "Disconnected"
	
	if mqtt_client and mqtt_client.brokerconnectmode == mqtt_client.BCM_CONNECTED:
		return "Connected"
	else:
		return "Connecting"

func get_message_queue_size() -> int:
	return message_queue.size()

func clear_message_queue() -> void:
	message_queue.clear()
