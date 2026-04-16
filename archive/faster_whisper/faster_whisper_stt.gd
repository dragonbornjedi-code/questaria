@tool
extends Node
## Faster Whisper Speech-to-Text integration for Questaria
## Provides fast, accurate speech recognition using Faster Whisper

signal transcription_started(audio_file: String)
signal transcription_completed(text: String, confidence: float)
signal transcription_error(error: String)
signal real_time_transcription(text: String, confidence: float)

@export var whisper_binary_path: String = "whisper"
@export var model_path: String = "res://data/whisper_models/"
@export var default_model: String = "base"
@export var language: String = "auto"
@export var task: String = "transcribe"  # transcribe or translate
@export var temperature: float = 0.0
@export var best_of: int = 5
@export var beam_size: int = 5
@export var word_timestamps: bool = true

var process_id: int
var is_transcribing: bool = false
var current_transcription_id: String = ""
var audio_buffer: PackedByteArray = []

func _ready() -> void:
	# Create model directory if it doesn't exist
	if not DirAccess.dir_exists_absolute(model_path):
		DirAccess.open("res://data").make_dir("whisper_models")

func transcribe_file(audio_file: String, model: String = default_model) -> Dictionary:
	if is_transcribing:
		push_error("[FasterWhisperSTT] Already transcribing audio")
		return {"text": "", "confidence": 0.0, "error": "Already transcribing"}
	
	if not FileAccess.file_exists(audio_file):
		var error_msg = "[FasterWhisperSTT] Audio file not found: " + audio_file
		push_error(error_msg)
		transcription_error.emit(error_msg)
		return {"text": "", "confidence": 0.0, "error": "File not found"}
	
	var model_file = model_path.path_join(model + ".bin")
	if not FileAccess.file_exists(model_file):
		var error_msg = "[FasterWhisperSTT] Model file not found: " + model
		push_error(error_msg)
		transcription_error.emit(error_msg)
		return {"text": "", "confidence": 0.0, "error": "Model not found"}
	
	is_transcribing = true
	current_transcription_id = str(Time.get_unix_time_from_system())
	transcription_started.emit(audio_file)
	
	# Build Faster Whisper command arguments
	var args = PackedStringArray([
		audio_file,
		"--model", model_file,
		"--task", task,
		"--language", language if language != "auto" else "",
		"--temperature", str(temperature),
		"--best_of", str(best_of),
		"--beam_size", str(beam_size)
	])
	
	if word_timestamps:
		args.append("--word_timestamps")
	
	# Add output format
	args.append_array(["--output_format", "json"])
	
	print("[FasterWhisperSTT] Starting transcription: ", audio_file)
	
	# Execute Faster Whisper process
	var output = []
	var exit_code = OS.execute(whisper_binary_path, args, output, true, true)
	
	var result = {"text": "", "confidence": 0.0, "error": ""}
	if exit_code == 0 and output.size() > 0:
		var json_text = output[0]
		var json = JSON.new()
		var parse_result = json.parse(json_text)
		
		if parse_result == OK:
			var data = json.data
			if data.has("text") and data.has("segments"):
				var full_text = ""
				var total_confidence = 0.0
				var segment_count = 0
				
				for segment in data.segments:
					if segment.has("text") and segment.has("avg_logprob"):
						full_text += segment.text + " "
						total_confidence += segment.avg_logprob
						segment_count += 1
				
				full_text = full_text.strip_edges()
				var avg_confidence = (total_confidence / segment_count) if segment_count > 0 else 0.0
				# Convert log probability to confidence score (0-1)
				avg_confidence = max(0.0, min(1.0, (avg_confidence + 10.0) / 10.0))
				
				result = {"text": full_text, "confidence": avg_confidence, "error": ""}
				transcription_completed.emit(full_text, avg_confidence)
				print("[FasterWhisperSTT] Transcription completed successfully")
			else:
				result.error = "Invalid response format from Faster Whisper"
				transcription_error.emit(result.error)
		else:
			result.error = "Failed to parse JSON response from Faster Whisper"
			transcription_error.emit(result.error)
	else:
		result.error = "Faster Whisper failed with exit code: " + str(exit_code)
		transcription_error.emit(result.error)
	
	is_transcribing = false
	current_transcription_id = ""
	return result

func transcribe_audio_buffer(audio_data: PackedByteArray, sample_rate: int = 16000, model: String = default_model) -> Dictionary:
	if is_transcribing:
		push_error("[FasterWhisperSTT] Already transcribing audio")
		return {"text": "", "confidence": 0.0, "error": "Already transcribing"}
	
	if audio_data.is_empty():
		var error_msg = "[FasterWhisperSTT] Cannot transcribe empty audio buffer"
		push_error(error_msg)
		transcription_error.emit(error_msg)
		return {"text": "", "confidence": 0.0, "error": "Empty buffer"}
	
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
		var error_msg = "[FasterWhisperSTT] Failed to create temporary audio file"
		push_error(error_msg)
		transcription_error.emit(error_msg)
		return {"text": "", "confidence": 0.0, "error": "Failed to create temp file"}

func start_real_time_transcription() -> void:
	print("[FasterWhisperSTT] Starting real-time transcription mode")
	audio_buffer.clear()

func process_audio_chunk(audio_data: PackedByteArray) -> void:
	audio_buffer.append_array(audio_data)
	
	# Process in chunks of ~1 second (16KB at 16kHz)
	if audio_buffer.size() >= 16384:
		var result = transcribe_audio_buffer(audio_buffer.slice(0, 16384))
		if not result.text.is_empty():
			real_time_transcription.emit(result.text, result.confidence)
		
		# Keep some overlap for continuity
		audio_buffer = audio_buffer.slice(8192)

func stop_real_time_transcription() -> void:
	if not audio_buffer.is_empty():
		var result = transcribe_audio_buffer(audio_buffer)
		if not result.text.is_empty():
			real_time_transcription.emit(result.text, result.confidence)
	
	audio_buffer.clear()
	print("[FasterWhisperSTT] Stopped real-time transcription")

func get_available_models() -> Array[String]:
	var models: Array[String] = ["tiny", "base", "small", "medium", "large", "large-v2", "large-v3"]
	var available_models: Array[String] = []
	
	for model in models:
		var model_file = model_path.path_join(model + ".bin")
		if FileAccess.file_exists(model_file):
			available_models.append(model)
	
	return available_models

func is_model_available(model: String) -> bool:
	var model_file = model_path.path_join(model + ".bin")
	return FileAccess.file_exists(model_file)

func download_model(model: String) -> void:
	print("[FasterWhisperSTT] Starting download for model: ", model)
	# This would integrate with Faster Whisper's model download system
	# For now, just log the request
	push_warning("[FasterWhisperSTT] Model downloading not yet implemented: " + model)

func stop_transcription() -> void:
	if is_transcribing and process:
		process.kill()
		is_transcribing = false
		current_transcription_id = ""
		print("[FasterWhisperSTT] Transcription stopped")

func is_busy() -> bool:
	return is_transcribing

func get_transcription_id() -> String:
	return current_transcription_id

func set_language(lang_code: String) -> void:
	language = lang_code
	print("[FasterWhisperSTT] Language set to: ", lang_code)

func enable_translation(target_language: String = "en") -> void:
	task = "translate"
	language = target_language
	print("[FasterWhisperSTT] Translation enabled to: ", target_language)

func disable_translation() -> void:
	task = "transcribe"
	language = "auto"
	print("[FasterWhisperSTT] Translation disabled")
