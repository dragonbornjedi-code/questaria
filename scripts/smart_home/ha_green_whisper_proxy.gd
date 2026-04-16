extends Node
## HA Green Whisper STT Proxy
## Maintains API compatibility while routing to HA Green's Whisper integration

signal transcription_started(audio_file: String)
signal transcription_completed(text: String, confidence: float)
signal transcription_error(error: String)
signal real_time_transcription(text: String, confidence: float)

@export var model_path: String = "res://data/whisper_models/"
@export var default_model: String = "base"
@export var language: String = "auto"
@export var task: String = "transcribe"

var is_transcribing: bool = false

func transcribe_file(audio_file: String, model: String = default_model) -> Dictionary:
	if is_transcribing:
		push_error("[HAGreenWhisper] Already transcribing audio")
		return {"text": "", "confidence": 0.0, "error": "Already transcribing"}
	
	if not FileAccess.file_exists(audio_file):
		var error_msg = "[HAGreenWhisper] Audio file not found: " + audio_file
		push_error(error_msg)
		transcription_error.emit(error_msg)
		return {"text": "", "confidence": 0.0, "error": "File not found"}
	
	is_transcribing = true
	transcription_started.emit(audio_file)
	
	print("[HAGreenWhisper] STT via HA Green: ", audio_file)
	
	# Route to HA Green's Whisper service
	var ha_bridge = get_parent().get_parent().home_assistant
	if ha_bridge:
		var audio_data = FileAccess.get_file_as_bytes(audio_file)
		var result = ha_bridge.call_service("whisper", "transcribe", {
			"audio": audio_data,
			"model": model,
			"language": language,
			"task": task
		})
		
		is_transcribing = false
		
		if result and result.has("text"):
			var confidence = result.get("confidence", 1.0)
			transcription_completed.emit(result.text, confidence)
			print("[HAGreenWhisper] STT completed via HA Green")
			return {"text": result.text, "confidence": confidence, "error": ""}
		else:
			transcription_error.emit("HA Green Whisper service call failed")
			return {"text": "", "confidence": 0.0, "error": "Service call failed"}
	
	return {"text": "", "confidence": 0.0, "error": "HA bridge not available"}

func transcribe_audio_buffer(audio_data: PackedByteArray, sample_rate: int = 16000, model: String = default_model) -> Dictionary:
	# Create temporary audio file
	var temp_file = "user://temp_whisper_" + str(Time.get_unix_time_from_system()) + ".wav"
	var file = FileAccess.open(temp_file, FileAccess.WRITE)
	if file:
		file.store_buffer(audio_data)
		file.close()
		
		var result = transcribe_file(temp_file, model)
		
		# Clean up temporary file
		DirAccess.remove_absolute(temp_file)
		
		return result
	else:
		return {"text": "", "confidence": 0.0, "error": "Failed to create temp file"}

func start_real_time_transcription() -> void:
	print("[HAGreenWhisper] Starting real-time transcription via HA Green")
	# Real-time transcription handled through HA Green's continuous STT

func process_audio_chunk(audio_data: PackedByteArray) -> void:
	# Route audio chunks to HA Green for real-time processing
	var ha_bridge = get_parent().get_parent().home_assistant
	if ha_bridge:
		ha_bridge.send_whisper_audio_chunk(audio_data)

func get_available_models() -> Array[String]:
	# Query HA Green for available Whisper models
	var ha_bridge = get_parent().get_parent().home_assistant
	if ha_bridge:
		return ha_bridge.get_whisper_models()
	return ["tiny", "base", "small", "medium", "large"]

func is_model_available(model: String) -> bool:
	var models = get_available_models()
	return model in models
