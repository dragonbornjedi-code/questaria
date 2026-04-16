@tool
extends Node
## Piper Text-to-Speech integration for Questaria
## Provides local neural TTS capabilities using Piper

signal synthesis_started(text: String)
signal synthesis_completed(audio_data: PackedByteArray)
signal synthesis_error(error: String)

@export var piper_binary_path: String = "piper"
@export var model_path: String = "res://data/piper_models/"
@export var default_voice: String = "en_US-lessac-medium"
@export var sample_rate: int = 22050
@export var noise_scale: float = 0.667
@export var length_scale: float = 1.0

var process_id: int
var is_synthesizing: bool = false
var current_synthesis_id: String = ""

func _ready() -> void:
	# Create model directory if it doesn't exist
	if not DirAccess.dir_exists_absolute(model_path):
		DirAccess.open("res://data").make_dir("piper_models")

func synthesize(text: String, voice: String = default_voice) -> PackedByteArray:
	if is_synthesizing:
		push_error("[PiperTTS] Already synthesizing speech")
		return PackedByteArray()
	
	if text.is_empty():
		push_error("[PiperTTS] Cannot synthesize empty text")
		return PackedByteArray()
	
	var model_file = model_path.path_join(voice + ".onnx")
	var config_file = model_path.path_join(voice + ".json")
	
	if not FileAccess.file_exists(model_file) or not FileAccess.file_exists(config_file):
		var error_msg = "[PiperTTS] Model files not found for voice: " + voice
		push_error(error_msg)
		synthesis_error.emit(error_msg)
		return PackedByteArray()
	
	is_synthesizing = true
	current_synthesis_id = str(Time.get_unix_time_from_system())
	synthesis_started.emit(text)
	
	# Build Piper command arguments
	var args = PackedStringArray([
		"--model", model_file,
		"--config", config_file,
		"--output_file", "-",  # Output to stdout
		"--noise_scale", str(noise_scale),
		"--length_scale", str(length_scale)
	])
	
	if sample_rate != 22050:
		args.append_array(["--sample_rate", str(sample_rate)])
	
	# Add text input
	args.append_array(["--text", text])
	
	print("[PiperTTS] Starting synthesis: ", text.substr(0, 50), "...")
	
	# Execute Piper process
	var output = []
	var exit_code = OS.execute(piper_binary_path, args, output, true, true)
	
	var audio_data = PackedByteArray()
	if exit_code == 0 and output.size() > 0:
		audio_data = output[0].to_utf8_buffer()
		synthesis_completed.emit(audio_data)
		print("[PiperTTS] Synthesis completed successfully")
	else:
		var error_msg = "[PiperTTS] Synthesis failed with exit code: " + str(exit_code)
		push_error(error_msg)
		synthesis_error.emit(error_msg)
	
	is_synthesizing = false
	current_synthesis_id = ""
	return audio_data

func synthesize_to_file(text: String, output_path: String, voice: String = default_voice) -> bool:
	if is_synthesizing:
		push_error("[PiperTTS] Already synthesizing speech")
		return false
	
	if text.is_empty():
		push_error("[PiperTTS] Cannot synthesize empty text")
		return false
	
	var model_file = model_path.path_join(voice + ".onnx")
	var config_file = model_path.path_join(voice + ".json")
	
	if not FileAccess.file_exists(model_file) or not FileAccess.file_exists(config_file):
		push_error("[PiperTTS] Model files not found for voice: " + voice)
		return false
	
	is_synthesizing = true
	synthesis_started.emit(text)
	
	# Build Piper command arguments for file output
	var args = PackedStringArray([
		"--model", model_file,
		"--config", config_file,
		"--output_file", output_path,
		"--noise_scale", str(noise_scale),
		"--length_scale", str(length_scale),
		"--text", text
	])
	
	if sample_rate != 22050:
		args.append_array(["--sample_rate", str(sample_rate)])
	
	print("[PiperTTS] Starting synthesis to file: ", output_path)
	
	# Execute Piper process
	var output = []
	var exit_code = OS.execute(piper_binary_path, args, output, false)
	
	var success = (exit_code == 0)
	if success:
		synthesis_completed.emit(FileAccess.get_file_as_bytes(output_path))
		print("[PiperTTS] File synthesis completed successfully")
	else:
		var error_msg = "[PiperTTS] File synthesis failed with exit code: " + str(exit_code)
		push_error(error_msg)
		synthesis_error.emit(error_msg)
	
	is_synthesizing = false
	return success

func get_available_voices() -> Array[String]:
	var voices: Array[String] = []
	var dir = DirAccess.open(model_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".onnx"):
				var voice_name = file_name.replace(".onnx", "")
				voices.append(voice_name)
			file_name = dir.get_next()
		dir.list_dir_end()
	return voices

func is_voice_available(voice: String) -> bool:
	var model_file = model_path.path_join(voice + ".onnx")
	var config_file = model_path.path_join(voice + ".json")
	return FileAccess.file_exists(model_file) and FileAccess.file_exists(config_file)

func download_voice_model(voice: String) -> void:
	print("[PiperTTS] Starting download for voice: ", voice)
	# This would integrate with Piper's voice model download system
	# For now, just log the request
	push_warning("[PiperTTS] Voice model downloading not yet implemented: " + voice)

func stop_synthesis() -> void:
	if is_synthesizing and process:
		process.kill()
		is_synthesizing = false
		current_synthesis_id = ""
		print("[PiperTTS] Synthesis stopped")

func is_busy() -> bool:
	return is_synthesizing

func get_synthesis_id() -> String:
	return current_synthesis_id
