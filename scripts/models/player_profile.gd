class_name PlayerProfile
extends Resource

## PlayerProfile — persistent player state for Questaria.
## Saved to disk via SaveManager (not yet implemented — Phase 6).
## NEVER hard-code player name as "Ezra" — always read from this resource.

@export var profile_id: String = ""
@export var player_name: String = "Hero"
@export var avatar_config: Dictionary = {}

## realm_progress: { "thinking_tower": 3, "heart_garden": 1, ... }
## Value = number of quests completed in that realm
@export var realm_progress: Dictionary = {}

## quest_history: Array of { quest_id, completed_at, steps_taken, regulation_state, xp_earned }
@export var quest_history: Array[Dictionary] = []

## regulation_history: Array of { timestamp, state, realm }
## Used by parent dashboard and IGNAVAR AI context
@export var regulation_history: Array[Dictionary] = []

## interest_mode: special interest theme for quest variants.
## e.g. "dragons", "trains", "dinosaurs", "space", "none"
@export var interest_mode: String = "none"

## current_regulation: current body weather state.
## Values: "sunny", "partly_cloudy", "cloudy", "rainy", "stormy"
@export var current_regulation: String = "sunny"

## whisp_state: crystal companion progression
@export var whisp_state: Dictionary = {
	"has_crystal": false,
	"crystal_type": "",
	"evolved": false,
	"whisp_id": "",
	"evolution_points": 0,
	"accessories": []
}

## tutorial_completed: tracks which tutorial phases are done
@export var tutorial_completed: Dictionary = {
	"phase_1_movement": false,
	"phase_2_advanced": false,
	"phase_3_realm_tour": false,
	"all_realms_visited": false,
	"crystal_received": false
}

## tutorial_stats: collected during tutorial for crystal evaluation
@export var tutorial_stats: Dictionary = {
	"moves_used": {},
	"realm_time": {},
	"regulation_checks": [],
	"quest_approach": "unknown"
}

## total_xp: lifetime experience points
@export var total_xp: int = 0

## level: player level (1-10)
@export var level: int = 1

## created_at: ISO timestamp string
@export var created_at: String = ""

## last_played: ISO timestamp string
@export var last_played: String = ""


func get_realm_level(realm: String) -> int:
	return realm_progress.get(realm, 0)


func add_quest_complete(quest_id: String, xp: int, regulation_state: String) -> void:
	quest_history.append({
		"quest_id": quest_id,
		"completed_at": Time.get_datetime_string_from_system(),
		"regulation_state": regulation_state,
		"xp_earned": xp
	})
	total_xp += xp


func record_regulation(state: String, realm: String) -> void:
	regulation_history.append({
		"timestamp": Time.get_datetime_string_from_system(),
		"state": state,
		"realm": realm
	})
	current_regulation = state


func get_recent_quest_ids(count: int = 10) -> Array[String]:
	var ids: Array[String] = []
	var start = max(0, quest_history.size() - count)
	for i in range(start, quest_history.size()):
		ids.append(quest_history[i].get("quest_id", ""))
	return ids


func is_new_player() -> bool:
	return quest_history.is_empty() and not tutorial_completed.get("phase_1_movement", false)
