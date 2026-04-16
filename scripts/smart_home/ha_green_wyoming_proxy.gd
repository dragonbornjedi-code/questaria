extends Node
## HA Green Wyoming Protocol Proxy
## Maintains API compatibility while routing to HA Green's Wyoming integration

signal connection_established()
signal connection_lost()
signal voice_activity_detected()
signal transcription_received(text: String)
signal synthesis_started(text: String)
signal synthesis_completed(audio_data: PackedByteArray)
signal error_occurred(error: String)

@export var server_host: String = "ha_green_wyoming"
@export var server_port: int = 10300
@export var reconnect_interval: float = 5.0

var is_connected: bool = false
var ha_bridge: Node

func _ready() -> void:
	ha_bridge = get_parent().get_parent().home_assistant

func connect_to_server() -> void:
	print("[HAGreenWyoming] Connecting via HA Green Wyoming integration")
	
	# Route through HA Green's Wyoming service
	if ha_bridge:
		ha_bridge.connect_to_wyoming_service()
		is_connected = true
		connection_established.emit()
		print("[HAGreenWyoming] Connected via HA Green")
	else:
		error_occurred.emit("HA Green bridge not available")

func start_transcription() -> void:
	if not is_connected:
		push_error("[HAGreenWyoming] Not connected to Wyoming service")
		return
	
	print("[HAGreenWyoming] Starting transcription via HA Green")
	
	# Route transcription through HA Green
	if ha_bridge:
		ha_bridge.start_wyoming_transcription()

func synthesize(text: String) -> void:
	if not is_connected:
		push_error("[HAGreenWyoming] Not connected to Wyoming service")
		return
	
	synthesis_started.emit(text)
	print("[HAGreenWyoming] Synthesis via HA Green: ", text.substr(0, 50), "...")
	
	# Route synthesis through HA Green
	if ha_bridge:
		ha_bridge.wyoming_speak(text)
		synthesis_completed.emit(PackedByteArray())

func send_voice_command(text: String) -> void:
	if ha_bridge:
		ha_bridge.wyoming_voice_command(text)

func _on_ha_wyoming_event(event_type: String, data: Dictionary) -> void:
	# Forward events from HA Green to local handlers
	match event_type:
		"voice_activity":
			voice_activity_detected.emit()
		"transcription":
			if data.has("text"):
				transcription_received.emit(data.text)
		"synthesis_completed":
			if data.has("audio_data"):
				synthesis_completed.emit(data.audio_data)
		"error":
			if data.has("error"):
				error_occurred.emit(data.error)
