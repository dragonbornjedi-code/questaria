extends Node
## AIProvider - Free AI Integration for Ezra's Quest
## NOTE: This is an autoload singleton - access via AIProvider global
## Supports: Groq (free), Gemini (free), Ollama (local)
## Handles NPC dialogue, greetings, and emotion-aware responses

signal response_received(response: String, context: Dictionary)
signal ai_error(error: String)

enum Provider { GROQ, GEMINI, OLLAMA, OFFLINE }

const GROQ_URL := "https://api.groq.com/openai/v1/chat/completions"
const GEMINI_URL := "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent"
const OLLAMA_URL := "http://100.119.15.12:11434/api/generate"  # Crucible via Tailscale

var current_provider: Provider = Provider.GROQ
var http_request: HTTPRequest
var groq_api_key := ""
var gemini_api_key := ""
var fallback_responses: Dictionary = {}
var request_queue: Array = []
var is_requesting := false


func _ready() -> void:
	http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.request_completed.connect(_on_request_completed)

	_load_api_keys()
	_load_fallback_responses()


func _load_api_keys() -> void:
	# Load from environment or config
	var config_path := "user://ai_config.cfg"
	if FileAccess.file_exists(config_path):
		var config := ConfigFile.new()
		if config.load(config_path) == OK:
			groq_api_key = config.get_value("api_keys", "groq", "")
			gemini_api_key = config.get_value("api_keys", "gemini", "")

	# Fallback to environment
	if groq_api_key == "":
		groq_api_key = OS.get_environment("GROQ_API_KEY")
	if gemini_api_key == "":
		gemini_api_key = OS.get_environment("GEMINI_API_KEY")

	# Set provider based on availability
	if groq_api_key != "":
		current_provider = Provider.GROQ
		print("[AIProvider] Using Groq (free tier)")
	elif gemini_api_key != "":
		current_provider = Provider.GEMINI
		print("[AIProvider] Using Gemini (free tier)")
	else:
		current_provider = Provider.OLLAMA
		print("[AIProvider] Using Ollama (local)")


func _load_fallback_responses() -> void:
	# Offline fallback responses for when AI is unavailable
	fallback_responses = {
		"greeting_happy": [
			"The realm rejoices at your return, young hero!",
			"What adventures await us today?",
			"Your smile brightens the whole kingdom!"
		],
		"greeting_calm": [
			"Welcome back, brave one. Ready for today's quests?",
			"The winds favor our journey today.",
			"Peace and wisdom guide your path."
		],
		"greeting_frustrated": [
			"I sense a storm within you. Let's take it slow.",
			"Even dragons have rough days. I'm here for you.",
			"Remember, every challenge makes us stronger."
		],
		"greeting_anxious": [
			"You're safe here. We'll face everything together.",
			"Take a deep breath. One quest at a time.",
			"The bravest heroes still feel fear. That's okay."
		],
		"quest_encourage": [
			"You've got this! I believe in you!",
			"One step at a time, hero!",
			"Your power grows with each try!"
		],
		"quest_complete": [
			"VICTORY! The realm celebrates your triumph!",
			"Magnificent! Your legend grows!",
			"Quest conquered! XP flowing to you!"
		],
		"quest_fail": [
			"Not yet mastered, but you learned something new!",
			"Even legendary heroes practice. Try again?",
			"Failure is just training in disguise!"
		]
	}


## Generate NPC greeting based on emotion state
func generate_greeting(npc_name: String, emotion: String, time_of_day: String) -> void:
	var prompt := _build_greeting_prompt(npc_name, emotion, time_of_day)
	var context := {
		"type": "greeting",
		"npc": npc_name,
		"emotion": emotion,
		"time": time_of_day
	}
	_queue_request(prompt, context)


## Generate quest dialogue
func generate_quest_dialogue(npc_name: String, quest_title: String, category: String) -> void:
	var prompt := """You are %s, a magical mentor NPC in a learning adventure game for a 6-year-old named Ezra.
Generate a brief, encouraging quest dialogue (2-3 sentences max) for this quest:
Quest: %s
Category: %s

Be warm, encouraging, and use simple words. Add one emoji at the end.""" % [npc_name, quest_title, category]

	var context := {
		"type": "quest_dialogue",
		"npc": npc_name,
		"quest": quest_title
	}
	_queue_request(prompt, context)


## Generate response to quest completion
func generate_completion_response(success: bool, xp: int, category: String) -> void:
	var result_type := "success" if success else "attempt"
	var prompt := """Generate a brief celebration message (1-2 sentences) for a 6-year-old who just %s a %s quest.
%s
Be encouraging and use simple words. Add appropriate emoji.""" % [
		"completed" if success else "attempted",
		category,
		"They earned %d XP!" % xp if success else "Encourage them to try again!"
	]

	var context := {
		"type": "completion",
		"success": success,
		"xp": xp
	}
	_queue_request(prompt, context)


## Generate emotion-aware response
func generate_emotion_response(current_emotion: String, previous_emotion: String) -> void:
	var prompt := """You are Ignavarr, a wise and caring dragon mentor for a 6-year-old.
Their emotional state changed from %s to %s.
Generate a brief, supportive message (1-2 sentences) acknowledging this change.
Be gentle, understanding, and use simple words. Add one emoji.""" % [previous_emotion, current_emotion]

	var context := {
		"type": "emotion_response",
		"current": current_emotion,
		"previous": previous_emotion
	}
	_queue_request(prompt, context)


func _build_greeting_prompt(npc_name: String, emotion: String, time_of_day: String) -> String:
	return """You are %s, a magical mentor NPC greeting a 6-year-old named Ezra.
Current emotion: %s
Time: %s

Generate a brief, warm greeting (1-2 sentences max) that acknowledges their mood.
Use simple words appropriate for a 6-year-old. Add one emoji at the end.
Do not use quotation marks around the response.""" % [npc_name, emotion, time_of_day]


func _queue_request(prompt: String, context: Dictionary) -> void:
	request_queue.append({"prompt": prompt, "context": context})
	_process_queue()


func _process_queue() -> void:
	if is_requesting or request_queue.is_empty():
		return

	var request = request_queue.pop_front()
	is_requesting = true

	match current_provider:
		Provider.GROQ:
			_request_groq(request.prompt, request.context)
		Provider.GEMINI:
			_request_gemini(request.prompt, request.context)
		Provider.OLLAMA:
			_request_ollama(request.prompt, request.context)
		Provider.OFFLINE:
			_use_fallback(request.context)


func _request_groq(prompt: String, context: Dictionary) -> void:
	var headers := [
		"Content-Type: application/json",
		"Authorization: Bearer %s" % groq_api_key
	]

	var body := {
		"model": "llama-3.3-70b-versatile",
		"messages": [
			{"role": "system", "content": "You are a friendly NPC in a children's educational game. Keep responses brief, warm, and age-appropriate for a 6-year-old."},
			{"role": "user", "content": prompt}
		],
		"max_tokens": 150,
		"temperature": 0.7
	}

	http_request.set_meta("context", context)
	http_request.set_meta("provider", "groq")
	http_request.request(GROQ_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(body))


func _request_gemini(prompt: String, context: Dictionary) -> void:
	var url := "%s?key=%s" % [GEMINI_URL, gemini_api_key]
	var headers := ["Content-Type: application/json"]

	var body := {
		"contents": [{"parts": [{"text": prompt}]}],
		"generationConfig": {
			"maxOutputTokens": 150,
			"temperature": 0.7
		}
	}

	http_request.set_meta("context", context)
	http_request.set_meta("provider", "gemini")
	http_request.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(body))


func _request_ollama(prompt: String, context: Dictionary) -> void:
	var headers := ["Content-Type: application/json"]

	var body := {
		"model": "qwen2.5-coder:7b",
		"prompt": prompt,
		"stream": false,
		"options": {
			"num_predict": 100,
			"temperature": 0.7
		}
	}

	http_request.set_meta("context", context)
	http_request.set_meta("provider", "ollama")
	http_request.request(OLLAMA_URL, headers, HTTPClient.METHOD_POST, JSON.stringify(body))


func _use_fallback(context: Dictionary) -> void:
	var fallback_key := ""
	match context.get("type", ""):
		"greeting":
			fallback_key = "greeting_" + context.get("emotion", "calm")
		"completion":
			fallback_key = "quest_complete" if context.get("success", false) else "quest_fail"
		_:
			fallback_key = "quest_encourage"

	var responses: Array = fallback_responses.get(fallback_key, fallback_responses.greeting_calm)
	var response: String = responses[randi() % responses.size()]

	is_requesting = false
	response_received.emit(response, context)
	_process_queue()


func _on_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	is_requesting = false
	var context: Dictionary = http_request.get_meta("context", {})
	var provider: String = http_request.get_meta("provider", "")

	if response_code != 200:
		push_warning("[AIProvider] Request failed: %d, falling back" % response_code)
		_try_fallback_provider(context)
		return

	var json := JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		_use_fallback(context)
		return

	var data: Dictionary = json.data
	var response := ""

	match provider:
		"groq":
			response = data.get("choices", [{}])[0].get("message", {}).get("content", "")
		"gemini":
			response = data.get("candidates", [{}])[0].get("content", {}).get("parts", [{}])[0].get("text", "")
		"ollama":
			response = data.get("response", "")

	if response == "":
		_use_fallback(context)
		return

	response_received.emit(response.strip_edges(), context)
	_process_queue()


func _try_fallback_provider(context: Dictionary) -> void:
	# Try next provider in chain: Groq -> Gemini -> Ollama -> Offline
	match current_provider:
		Provider.GROQ:
			if gemini_api_key != "":
				current_provider = Provider.GEMINI
				print("[AIProvider] Falling back to Gemini")
				return
			current_provider = Provider.OLLAMA
		Provider.GEMINI:
			current_provider = Provider.OLLAMA
			print("[AIProvider] Falling back to Ollama")
		Provider.OLLAMA:
			current_provider = Provider.OFFLINE
			print("[AIProvider] Falling back to offline responses")

	_use_fallback(context)


## Save API configuration
func save_config(groq_key: String, gemini_key: String) -> void:
	groq_api_key = groq_key
	gemini_api_key = gemini_key

	var config := ConfigFile.new()
	config.set_value("api_keys", "groq", groq_key)
	config.set_value("api_keys", "gemini", gemini_key)
	config.save("user://ai_config.cfg")

	_load_api_keys()  # Re-detect best provider
