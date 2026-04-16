extends Node
## HA Green Piper TTS Proxy
## Maintains API compatibility while routing to HA Green's Piper integration

signal synthesis_started(text: String)
signal synthesis_completed(audio_data: PackedByteArray)
signal synthesis_error(error: String)

@export var model_path: String = "res://data/piper_models/"
@export var default_voice: String = "en_US-lessac-medium"
@export var sample_rate: int = 22050

func synthesize(text: String, voice: String = default_voice) -> PackedByteArray:
	if text.is_empty():
		push_error("[HAGreenPiper] Cannot synthesize empty text")
		synthesis_error.emit("Empty text")
		return PackedByteArray()
	
	synthesis_started.emit(text)
	print("[HAGreenPiper] TTS via HA Green: ", text.substr(0, 50), "...")
	
	# Route to HA Green's Piper service
	var ha_bridge = get_parent().home_assistant
	if ha_bridge:
		var result = ha_bridge.call_service("tts", "speak", {
			"entity_id": "tts.piper",
			"message": text,
			"voice": voice
		})
		
		if result:
			synthesis_completed.emit(PackedByteArray())
			print("[HAGreenPiper] TTS sent via HA Green")
		else:
			synthesis_error.emit("HA Green TTS service call failed")
	
	return PackedByteArray()

func synthesize_to_file(text: String, output_path: String, voice: String = default_voice) -> bool:
	var audio_data = synthesize(text, voice)
	if not audio_data.is_empty():
		var file = FileAccess.open(output_path, FileAccess.WRITE)
		if file:
			file.store_buffer(audio_data)
			file.close()
			return true
	return false

func get_available_voices() -> Array[String]:
	# Query HA Green for available Piper voices
	var ha_bridge = get_parent().home_assistant
	if ha_bridge:
		return ha_bridge.get_tts_voices()
	return ["en_US-lessac-medium"]

func is_voice_available(voice: String) -> bool:
	var voices = get_available_voices()
	return voice in voices
