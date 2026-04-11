class_name HaBridge
extends Node

signal publish_succeeded(event_name: String, topic: String)
signal publish_fallback_used(event_name: String, topic: String, reason: String)

const BACKEND_URL := "http://127.0.0.1:3001"
const MQTT_PUBLISH_ENDPOINT := "/api/mqtt/publish"
const TIMEOUT_SECONDS := 4.0

const TOPIC_QUEST_COMPLETE := "questaria/events/quest_complete"
const TOPIC_REGULATION_STORMY := "questaria/events/regulation_stormy"

var _fallback_queue: Array[Dictionary] = []


func quest_complete(payload: Dictionary = {}) -> void:
	_publish_event("quest_complete", TOPIC_QUEST_COMPLETE, payload)


func regulation_change(payload: Dictionary = {}) -> void:
	_publish_event("regulation_change", TOPIC_REGULATION_STORMY, payload)


func get_fallback_queue() -> Array[Dictionary]:
	return _fallback_queue.duplicate(true)


func clear_fallback_queue() -> void:
	_fallback_queue.clear()


func _publish_event(event_name: String, topic: String, payload: Dictionary) -> void:
	if topic.is_empty():
		_use_fallback(event_name, topic, payload, "empty_topic")
		return

	var tree := get_tree()
	if tree == null:
		_use_fallback(event_name, topic, payload, "tree_unavailable")
		return

	var http := HTTPRequest.new()
	http.timeout = TIMEOUT_SECONDS
	add_child(http)

	var timeout_timer := tree.create_timer(TIMEOUT_SECONDS)
	var completed := false
	var body := JSON.stringify({
		"topic": topic,
		"payload": payload
	})

	timeout_timer.timeout.connect(func() -> void:
		if completed:
			return
		completed = true
		if is_instance_valid(http):
			http.queue_free()
		_use_fallback(event_name, topic, payload, "timeout")
	)

	http.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
		if completed:
			return
		completed = true
		if is_instance_valid(http):
			http.queue_free()

		if result != HTTPRequest.RESULT_SUCCESS or code < 200 or code >= 300:
			_use_fallback(event_name, topic, payload, "http_error_" + str(code))
			return

		publish_succeeded.emit(event_name, topic)
	)

	var err := http.request(
		BACKEND_URL + MQTT_PUBLISH_ENDPOINT,
		["Content-Type: application/json"],
		HTTPClient.METHOD_POST,
		body
	)

	if err != OK:
		completed = true
		if is_instance_valid(http):
			http.queue_free()
		_use_fallback(event_name, topic, payload, "request_start_failed_" + str(err))


func _use_fallback(event_name: String, topic: String, payload: Dictionary, reason: String) -> void:
	var fallback_entry: Dictionary = {
		"event_name": event_name,
		"topic": topic,
		"payload": payload.duplicate(true),
		"reason": reason,
		"timestamp_unix": Time.get_unix_time_from_system()
	}
	_fallback_queue.append(fallback_entry)
	push_warning("HaBridge fallback used: " + event_name + " (" + reason + ")")
	publish_fallback_used.emit(event_name, topic, reason)
