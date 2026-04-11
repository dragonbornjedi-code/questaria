extends Node
## TtsClient — TTS via Victoria API (Local Piper/Whisper)
##
## Architecture:
##   NPC dialogue text → POST /api/questaria/tts → victoria-api → Local TTS (Piper) → MP3 audio
##   Local hosting on HA Green (Crucible) ensures privacy and offline capability.
##
## Usage:
##   TtsClient.speak("ignavar", "Welcome, young adventurer!")
##   TtsClient.speak("sage", "Let me find the right book.", func(): print("done"))
##
## Timeout: 4 seconds (matches NPC AI timeout rule).
## Fallback: silently skip audio if TTS fails — dialogue text always shows regardless.

signal speech_started(npc_id: String)
signal speech_finished(npc_id: String)
signal speech_failed(npc_id: String, error: String)

const VICTORIA_API_URL := "http://127.0.0.1:3001"
const TTS_ENDPOINT := "/api/questaria/tts"
const TIMEOUT_SECONDS := 4.0

var _audio_player: AudioStreamPlayer
var _active_request: HTTPRequest = null
var _current_npc: String = ""
var _on_complete: Callable = Callable()
var _is_speaking: bool = false


func _ready() -> void:
	_audio_player = AudioStreamPlayer.new()
	_audio_player.bus = "Master"
	add_child(_audio_player)
	_audio_player.finished.connect(_on_audio_finished)


## Speak text as an NPC. Optionally call on_complete when audio finishes.
func speak(npc_id: String, text: String, on_complete: Callable = Callable()) -> void:
	if text.is_empty():
		if on_complete.is_valid():
			on_complete.call()
		return

	# Stop any current speech
	stop()

	_current_npc = npc_id
	_on_complete = on_complete
	_is_speaking = true

	var http := HTTPRequest.new()
	http.timeout = TIMEOUT_SECONDS
	http.download_file = ""
	http.use_threads = true
	add_child(http)
	_active_request = http

	var timeout_timer := get_tree().create_timer(TIMEOUT_SECONDS)
	timeout_timer.timeout.connect(func():
		if _active_request == http:
			_fail("TTS timeout for " + npc_id)
	)

	http.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		if _active_request != http:
			http.queue_free()
			return

		_active_request = null
		http.queue_free()

		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			_fail("TTS HTTP error: " + str(code) + " for " + npc_id)
			return

		if body.size() < 100:
			_fail("TTS returned empty audio for " + npc_id)
			return

		var stream := AudioStreamMP3.new()
		stream.data = body
		_audio_player.stream = stream
		_audio_player.play()
		speech_started.emit(npc_id)
	)

	var body := JSON.stringify({
		"text": text,
		"npc_id": npc_id
	})

	var err := http.request(
		VICTORIA_API_URL + TTS_ENDPOINT,
		["Content-Type: application/json"],
		HTTPClient.METHOD_POST,
		body
	)

	if err != OK:
		_fail("TTS request failed to send for " + npc_id)


## Stop current speech immediately.
func stop() -> void:
	if _audio_player.playing:
		_audio_player.stop()
	if _active_request != null and is_instance_valid(_active_request):
		_active_request.queue_free()
		_active_request = null
	_is_speaking = false
	_current_npc = ""


## Returns true if currently speaking.
func is_speaking() -> bool:
	return _is_speaking


## Returns the NPC currently speaking, or empty string.
func current_speaker() -> String:
	return _current_npc


func _on_audio_finished() -> void:
	var npc := _current_npc
	_is_speaking = false
	_current_npc = ""
	speech_finished.emit(npc)
	if _on_complete.is_valid():
		_on_complete.call()
		_on_complete = Callable()


func _fail(msg: String) -> void:
	push_warning("TtsClient: " + msg)
	var npc := _current_npc
	_is_speaking = false
	_current_npc = ""
	if _active_request != null and is_instance_valid(_active_request):
		_active_request.queue_free()
		_active_request = null
	speech_failed.emit(npc, msg)
	if _on_complete.is_valid():
		_on_complete.call()
		_on_complete = Callable()
