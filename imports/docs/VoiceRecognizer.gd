extends Node
class_name VoiceRecognizer
## Stub for voice-based literacy quest verification
## TODO: Integrate speech-to-text (Whisper, Vosk, or platform STT)

signal word_recognized(word: String, confidence: float)
signal recognition_failed(expected_word: String, reason: String)
signal listening_started
signal listening_stopped
signal audio_level_changed(level: float)

var is_listening := false
var current_expected_word := ""
var recognition_timeout := 10.0
var confidence_threshold := 0.7
var _recognition_timer: Timer

# Microphone reference (TODO: actual mic integration)
var microphone_available := false

# Word difficulty levels for age-appropriate content
enum Difficulty {
	EASY,      # 3-4 letter words: cat, dog, run
	MEDIUM,    # 5-6 letter words: happy, green, water
	HARD,      # 7+ letter words: elephant, dinosaur
	SENTENCES  # Full sentences
}


func _ready() -> void:
	_recognition_timer = Timer.new()
	_recognition_timer.one_shot = true
	_recognition_timer.timeout.connect(_on_recognition_timeout)
	add_child(_recognition_timer)

	_check_microphone()


func _check_microphone() -> void:
	# TODO: Implement actual microphone detection
	# Check AudioServer for available input devices
	microphone_available = false
	print("[VoiceRecognizer] Microphone check - stub mode (no mic)")


func start_listening(expected_word: String = "") -> bool:
	"""Start listening for speech. Returns false if mic unavailable."""
	if not microphone_available:
		push_warning("[VoiceRecognizer] Cannot start - no microphone available")
		recognition_failed.emit(expected_word, "no_microphone")
		return false

	if is_listening:
		stop_listening()

	is_listening = true
	current_expected_word = expected_word.to_lower().strip_edges()
	_recognition_timer.start(recognition_timeout)
	listening_started.emit()

	print("[VoiceRecognizer] Listening for: '%s'" % expected_word)
	return true


func stop_listening() -> void:
	"""Stop listening for speech."""
	if not is_listening:
		return

	is_listening = false
	current_expected_word = ""
	_recognition_timer.stop()
	listening_stopped.emit()

	print("[VoiceRecognizer] Stopped listening")


func check_word(expected_word: String) -> bool:
	"""
	Check if the recognized speech matches the expected word.
	TODO: Implement actual speech-to-text.
	Returns true if words match (stub always returns false).
	"""
	if not is_listening:
		push_warning("[VoiceRecognizer] Not currently listening")
		return false

	# TODO: Actual speech recognition logic
	# This would use Whisper, Vosk, Android STT, or similar

	print("[VoiceRecognizer] Checking word: %s (stub - not implemented)" % expected_word)
	return false


func get_sample_words(difficulty: Difficulty) -> Array[String]:
	"""Get sample words for the given difficulty level."""
	match difficulty:
		Difficulty.EASY:
			return ["cat", "dog", "run", "jump", "red", "big", "one", "two", "sun", "mom"]
		Difficulty.MEDIUM:
			return ["happy", "green", "water", "apple", "house", "seven", "orange", "purple"]
		Difficulty.HARD:
			return ["elephant", "dinosaur", "butterfly", "adventure", "wonderful", "excellent"]
		Difficulty.SENTENCES:
			return ["I am happy", "The cat is big", "I love you", "Good morning"]
	return []


func set_confidence_threshold(threshold: float) -> void:
	"""Set minimum confidence for word recognition (0.0 to 1.0)."""
	confidence_threshold = clamp(threshold, 0.0, 1.0)


func set_recognition_timeout(seconds: float) -> void:
	"""Set timeout for recognition attempts."""
	recognition_timeout = max(3.0, seconds)


func _on_recognition_timeout() -> void:
	"""Handle recognition timeout."""
	if is_listening:
		recognition_failed.emit(current_expected_word, "timeout")
		stop_listening()


# Stub method for simulating word recognition (for testing)
func _simulate_word_recognized(word: String, confidence: float = 0.85) -> void:
	"""Debug method to simulate a word being recognized."""
	if is_listening and confidence >= confidence_threshold:
		word_recognized.emit(word, confidence)
		if word.to_lower() == current_expected_word:
			stop_listening()


# Phonetic similarity check for partial credit
func check_phonetic_similarity(spoken: String, expected: String) -> float:
	"""
	Check how phonetically similar two words are.
	Returns 0.0 to 1.0 similarity score.
	TODO: Implement actual phonetic comparison (Soundex, Metaphone).
	"""
	# Simple stub: exact match or nothing
	if spoken.to_lower() == expected.to_lower():
		return 1.0
	return 0.0
