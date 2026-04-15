@tool
extends Node
## Wyoming Protocol implementation for voice assistant integration
## Provides communication with Wyoming-compatible voice services

signal connection_established()
signal connection_lost()
signal voice_activity_detected()
signal transcription_received(text: String)
signal synthesis_started(text: String)
signal synthesis_completed(audio_data: PackedByteArray)
signal error_occurred(error: String)

@export var server_host: String = "localhost"
@export var server_port: int = 10300
@export var reconnect_interval: float = 5.0
@export var max_reconnect_attempts: int = 10

var websocket: WebSocketPeer
var is_connected: bool = false
var reconnect_timer: Timer
var reconnect_attempts: int = 0
var message_id: int = 1
var pending_requests: Dictionary = {}

func _ready() -> void:
	websocket = WebSocketPeer.new()
	
	reconnect_timer = Timer.new()
	reconnect_timer.wait_time = reconnect_interval
	reconnect_timer.timeout.connect(_attempt_reconnect)
	add_child(reconnect_timer)

func _process(_delta: float) -> void:
	if not is_connected:
		return
	
	websocket.poll()
	
	while websocket.get_available_packet_count() > 0:
		var packet = websocket.get_packet()
		var message = packet.get_string_from_utf8()
		_handle_message(message)

func connect_to_server() -> void:
	print("[Wyoming] Connecting to ", server_host, ":", server_port)
	
	var url = "ws://" + server_host + ":" + str(server_port)
	var error = websocket.connect_to_url(url)
	
	if error != OK:
		push_error("[Wyoming] Failed to connect: ", error)
		error_occurred.emit("Connection failed: " + str(error))
		return
	
	# Wait for connection
	await get_tree().create_timer(2.0).timeout
	
	if websocket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		is_connected = true
		reconnect_attempts = 0
		connection_established.emit()
		print("[Wyoming] Connected to server")
		
		# Send hello message
		_send_hello()
	else:
		error_occurred.emit("Connection timeout")
		_schedule_reconnect()

func disconnect_from_server() -> void:
	is_connected = false
	reconnect_timer.stop()
	
	if websocket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		websocket.close()
	
	connection_lost.emit()
	print("[Wyoming] Disconnected from server")

func _send_hello() -> void:
	var hello_message = {
		"type": "hello",
		"version": "1.0",
		"supported_audio_formats": ["wav", "pcm"],
		"supported_audio_codecs": ["pcm"]
	}
	_send_message(hello_message)

func start_voice_activity() -> void:
	if not is_connected:
		push_error("[Wyoming] Not connected to server")
		return
	
	var message = {
		"type": "voice_activity_start",
		"id": _get_next_message_id()
	}
	_send_message(message)
	voice_activity_detected.emit()

func stop_voice_activity() -> void:
	if not is_connected:
		push_error("[Wyoming] Not connected to server")
		return
	
	var message = {
		"type": "voice_activity_stop",
		"id": _get_next_message_id()
	}
	_send_message(message)

func send_audio_data(audio_data: PackedByteArray, format: String = "wav") -> void:
	if not is_connected:
		push_error("[Wyoming] Not connected to server")
		return
	
	var message = {
		"type": "audio_data",
		"id": _get_next_message_id(),
		"format": format,
		"data": audio_data.hex_encode()
	}
	_send_message(message)

func request_transcription(audio_data: PackedByteArray, language: String = "en") -> void:
	if not is_connected:
		push_error("[Wyoming] Not connected to server")
		return
	
	var message = {
		"type": "transcribe",
		"id": _get_next_message_id(),
		"language": language,
		"audio": audio_data.hex_encode()
	}
	_send_message(message)

func request_synthesis(text: String, voice: String = "") -> void:
	if not is_connected:
		push_error("[Wyoming] Not connected to server")
		return
	
	var message = {
		"type": "synthesize",
		"id": _get_next_message_id(),
		"text": text
	}
	
	if not voice.is_empty():
		message["voice"] = voice
	
	_send_message(message)
	synthesis_started.emit(text)

func _send_message(message: Dictionary) -> void:
	if not is_connected or websocket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	
	var json_string = JSON.stringify(message)
	websocket.send_text(json_string)
	
	# Store request if it has an ID
	if message.has("id"):
		pending_requests[message.id] = message

func _handle_message(json_string: String) -> void:
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		push_error("[Wyoming] Failed to parse message: ", json_string)
		return
	
	var message = json.data
	if not message is Dictionary:
		return
	
	var message_type = message.get("type", "")
	
	match message_type:
		"hello":
			print("[Wyoming] Received hello from server")
		
		"transcription":
			_handle_transcription(message)
		
		"synthesis":
			_handle_synthesis(message)
		
		"error":
			_handle_error(message)
		
		_:
			print("[Wyoming] Unknown message type: ", message_type)

func _handle_transcription(message: Dictionary) -> void:
	var text = message.get("text", "")
	if not text.is_empty():
		transcription_received.emit(text)
		print("[Wyoming] Transcription received: ", text)

func _handle_synthesis(message: Dictionary) -> void:
	if message.has("audio"):
		var audio_hex = message.audio
		var audio_data = PackedByteArray()
		
		# Convert hex string back to bytes
		for i in range(0, audio_hex.length(), 2):
			var byte_str = audio_hex.substr(i, 2)
			audio_data.append(byte_str.hex_to_int())
		
		synthesis_completed.emit(audio_data)
		print("[Wyoming] Synthesis completed")

func _handle_error(message: Dictionary) -> void:
	var error_text = message.get("error", "Unknown error")
	error_occurred.emit(error_text)
	push_error("[Wyoming] Server error: ", error_text)

func _get_next_message_id() -> int:
	message_id += 1
	return message_id

func _schedule_reconnect() -> void:
	if reconnect_attempts >= max_reconnect_attempts:
		print("[Wyoming] Max reconnect attempts reached")
		return
	
	reconnect_attempts += 1
	reconnect_timer.start()

func _attempt_reconnect() -> void:
	print("[Wyoming] Attempting to reconnect (", reconnect_attempts, "/", max_reconnect_attempts, ")")
	connect_to_server()

func set_server_info(host: String, port: int) -> void:
	server_host = host
	server_port = port
	
	if is_connected:
		disconnect_from_server()
		connect_to_server()

func is_server_connected() -> bool:
	return is_connected and websocket.get_ready_state() == WebSocketPeer.STATE_OPEN

func get_connection_status() -> String:
	if not is_connected:
		return "Disconnected"
	
	match websocket.get_ready_state():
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

func get_pending_requests_count() -> int:
	return pending_requests.size()

func clear_pending_requests() -> void:
	pending_requests.clear()
