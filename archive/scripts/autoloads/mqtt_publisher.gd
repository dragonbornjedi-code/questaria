extends Node
## MqttPublisher — Event Bridge for Questaria events via Victoria API
##
## Sends HTTP POST to http://127.0.0.1:3001/api/mqtt/publish
## when game events fire.
##
## Usage:
##   MqttPublisher.quest_complete.emit("thinking-tower-01", 50, "thinking_tower")
##   MqttPublisher.regulation_change.emit("sunny")

signal quest_complete(quest_id: String, xp: int, realm: String)
signal quest_start(quest_id: String, realm: String)
signal regulation_change(state: String)
signal movement_break_needed(suggestion: String)

const VICTORIA_API_URL := "http://127.0.0.1:3001"
const MQTT_ENDPOINT := "/api/mqtt/publish"
const TIMEOUT_SECONDS := 4.0
const TOPIC_QUEST_COMPLETE := "questaria/events/quest_complete"
const TOPIC_QUEST_START := "questaria/events/quest_start"
const TOPIC_REGULATION_STORMY := "questaria/events/regulation_stormy"
const TOPIC_MOVEMENT_BREAK := "questaria/events/movement_break_needed"


func _ready() -> void:
	# Connect signals to publishing logic
	quest_complete.connect(_on_quest_complete)
	quest_start.connect(_on_quest_start)
	regulation_change.connect(_on_regulation_change)
	movement_break_needed.connect(_on_movement_break_needed)


func _on_quest_complete(quest_id: String, xp: int, realm: String) -> void:
	_publish(TOPIC_QUEST_COMPLETE, {
		"quest_id": quest_id,
		"xp": xp,
		"realm": realm,
		"timestamp": Time.get_unix_time_from_system()
	})


func _on_quest_start(quest_id: String, realm: String) -> void:
	_publish(TOPIC_QUEST_START, {
		"quest_id": quest_id,
		"realm": realm,
		"timestamp": Time.get_unix_time_from_system()
	})


func _on_regulation_change(state: String) -> void:
	if state != "stormy":
		return
	_publish(TOPIC_REGULATION_STORMY, {
		"state": state,
		"timestamp": Time.get_unix_time_from_system()
	})


func _on_movement_break_needed(suggestion: String) -> void:
	_publish(TOPIC_MOVEMENT_BREAK, {
		"needed": true,
		"suggestion": suggestion,
		"timestamp": Time.get_unix_time_from_system()
	})


func _publish(topic: String, payload: Dictionary) -> void:
	var tree := get_tree()
	if tree == null:
		push_error("MqttPublisher: tree unavailable for publishing")
		return

	var http := HTTPRequest.new()
	http.timeout = TIMEOUT_SECONDS
	add_child(http)

	var body := JSON.stringify({
		"topic": topic,
		"payload": payload
	})

	http.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, _body_bytes: PackedByteArray) -> void:
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			push_warning("MqttPublisher: failed to publish to %s (code %d)" % [topic, code])
	)

	var err := http.request(
		VICTORIA_API_URL + MQTT_ENDPOINT,
		["Content-Type: application/json"],
		HTTPClient.METHOD_POST,
		body
	)

	if err != OK:
		http.queue_free()
		push_error("MqttPublisher: could not start HTTP request for topic %s" % topic)
