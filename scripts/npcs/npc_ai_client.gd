class_name NpcAiClient
extends Node
## NpcAiClient — HTTP wrapper for IGNAVAR/SAGE AI responses via Victoria API
##
## Architecture:
##   Game State → POST /api/questaria/npc-response → victoria-api → AI Model → response
##   Total latency: ~1.5–3 seconds on home LAN
##
## Timeout rule (HARD — from engineering_standards.md):
##   If request exceeds 4 seconds → cancel → fire fallback from npc_fallback_responses.json
##   NEVER show spinner indefinitely.
##
## Fallback responses are loaded once at startup and keyed by scenario.
##
## Usage:
##   NpcAiClient.request_response(npc_id, game_state, on_complete)
##   # on_complete: Callable(response: String, from_ai: bool)

signal response_ready(npc_id: String, text: String, from_ai: bool)
signal request_timed_out(npc_id: String)

const VICTORIA_API_URL := "http://127.0.0.1:3001"
const RESPONSE_ENDPOINT := "/api/questaria/npc-response"
const TIMEOUT_SECONDS := 4.0
const FALLBACK_PATH := "res://data/npc_fallback_responses.json"
const PROMPT_POOLS_PATH := "res://data/npc_prompt_pools.json"

var _fallback_responses: Dictionary = {}
var _prompt_pools: Dictionary = {}
var _active_requests: Dictionary = {}  # npc_id → {http, timer}


func _ready() -> void:
	_load_fallback_responses()
	_load_prompt_pools()


## Main entry point. Call this to get an NPC response.
## game_state: Dictionary with player_name, recent_quests, regulation_state,
##             quest_context, interest_mode, realm
## on_complete: Callable(response: String, from_ai: bool)
func request_response(npc_id: String, game_state: Dictionary, on_complete: Callable) -> void:
	if npc_id.is_empty():
		push_error("NpcAiClient: npc_id cannot be empty")
		on_complete.call(_get_fallback(npc_id, "open_talk"), false)
		return

	# Cancel any existing request for this NPC
	_cancel_active(npc_id)

	var http := HTTPRequest.new()
	http.timeout = TIMEOUT_SECONDS
	add_child(http)

	var timeout_timer := get_tree().create_timer(TIMEOUT_SECONDS)

	_active_requests[npc_id] = {"http": http, "timer": timeout_timer, "callback": on_complete}

	# Build request body
	var body := JSON.stringify({
		"npc_id": npc_id,
		"game_state": game_state
	})

	var headers := ["Content-Type: application/json"]

	# Timeout: fire fallback if no response in time
	timeout_timer.timeout.connect(func():
		_cancel_active(npc_id)
		var fallback := _get_fallback(npc_id, game_state.get("scenario", "open_talk"))
		request_timed_out.emit(npc_id)
		response_ready.emit(npc_id, fallback, false)
		on_complete.call(fallback, false)
		_log_timeout(npc_id, game_state)
	)

	http.request_completed.connect(func(result, code, _headers, body_bytes):
		if not _active_requests.has(npc_id):
			return  # Already timed out or cancelled
		_active_requests.erase(npc_id)

		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			var fallback := _get_fallback(npc_id, game_state.get("scenario", "open_talk"))
			response_ready.emit(npc_id, fallback, false)
			on_complete.call(fallback, false)
			return

		var json := JSON.new()
		if json.parse(body_bytes.get_string_from_utf8()) != OK:
			var fallback := _get_fallback(npc_id, game_state.get("scenario", "open_talk"))
			response_ready.emit(npc_id, fallback, false)
			on_complete.call(fallback, false)
			return

		var data = json.get_data()
		var response_text: String = ""
		if data is Dictionary:
			response_text = data.get("response", data.get("text", ""))
		elif data is String:
			response_text = data

		if response_text.is_empty():
			response_text = _get_fallback(npc_id, game_state.get("scenario", "open_talk"))
			response_ready.emit(npc_id, response_text, false)
			on_complete.call(response_text, false)
		else:
			response_ready.emit(npc_id, response_text, true)
			on_complete.call(response_text, true)

		http.queue_free()
	)

	var err := http.request(
		VICTORIA_API_URL + RESPONSE_ENDPOINT,
		headers,
		HTTPClient.METHOD_POST,
		body
	)

	if err != OK:
		_cancel_active(npc_id)
		var fallback := _get_fallback(npc_id, game_state.get("scenario", "open_talk"))
		response_ready.emit(npc_id, fallback, false)
		on_complete.call(fallback, false)


## Build game_state dict from player profile and current context.
static func build_game_state(profile: PlayerProfile, realm: String, scenario: String, quest_context: String = "") -> Dictionary:
	if profile == null:
		return {
			"player_name": "Hero",
			"recent_quests": [],
			"regulation_state": "sunny",
			"quest_context": quest_context,
			"realm": realm,
			"scenario": scenario,
			"interest_mode": "none"
		}
	return {
		"player_name": profile.player_name,
		"recent_quests": profile.get_recent_quest_ids(5),
		"regulation_state": profile.current_regulation,
		"quest_context": quest_context,
		"realm": realm,
		"scenario": scenario,
		"interest_mode": profile.interest_mode
	}


# ── Private ──────────────────────────────────────────────────────────────────

func _cancel_active(npc_id: String) -> void:
	if _active_requests.has(npc_id):
		var req_data = _active_requests[npc_id]
		var http = req_data.get("http")
		if is_instance_valid(http):
			http.queue_free()
		_active_requests.erase(npc_id)


func _get_fallback(npc_id: String, scenario: String) -> String:
	var npc_responses: Dictionary = _fallback_responses.get(npc_id, {})
	if npc_responses.is_empty():
		# Try generic fallback
		npc_responses = _fallback_responses.get("ignavar", {})

	var scenario_responses: Array = npc_responses.get(scenario, [])
	if scenario_responses.is_empty():
		scenario_responses = npc_responses.get("open_talk", [])
	if scenario_responses.is_empty():
		return "I'm thinking... Let's continue together!"

	var idx := randi() % scenario_responses.size()
	return scenario_responses[idx]


func _load_fallback_responses() -> void:
	var file := FileAccess.open(FALLBACK_PATH, FileAccess.READ)
	if file == null:
		push_warning("NpcAiClient: fallback responses file not found at " + FALLBACK_PATH)
		return
	var json := JSON.new()
	if json.parse(file.get_as_text()) == OK:
		var data = json.get_data()
		if data is Dictionary:
			_fallback_responses = data
	file.close()


func _load_prompt_pools() -> void:
	var file := FileAccess.open(PROMPT_POOLS_PATH, FileAccess.READ)
	if file == null:
		return
	var json := JSON.new()
	if json.parse(file.get_as_text()) == OK:
		var data = json.get_data()
		if data is Dictionary:
			_prompt_pools = data
	file.close()


func _log_timeout(npc_id: String, game_state: Dictionary) -> void:
	# Log to Victoria AI Work Tracker (fire and forget)
	var http := HTTPRequest.new()
	add_child(http)
	http.timeout = 3.0
	http.request_completed.connect(func(_r, _c, _h, _b): http.queue_free())
	var body := JSON.stringify({
		"instanceId": "questaria-npc",
		"action": "npc_timeout",
		"description": "NPC AI timeout: " + npc_id + " in " + game_state.get("realm", "unknown"),
		"tags": ["questaria", "npc", "timeout"]
	})
	http.request(VICTORIA_API_URL + "/api/ai-work/log",
		["Content-Type: application/json"],
		HTTPClient.METHOD_POST, body)
