class_name PlayerProfile
extends Resource

## PlayerProfile — persistent player state for Questaria.
## Saved to disk via SaveManager (not yet implemented — Phase 6).
## NEVER hard-code player name as "Ezra" — always read from this resource.

signal leveled_up(new_level: int)
signal tier_up(new_tier: int)

enum Tier { APPRENTICE, BRONZE, SILVER, GOLD, PLATINUM, DIAMOND }

# Mapping Tiers to specific Level Milestones
const TIER_LEVEL_REQUIREMENTS = {
	Tier.APPRENTICE: 1,
	Tier.BRONZE: 10,     # Reach Level 10 for Bronze
	Tier.SILVER: 25,     # Reach Level 25 for Silver
	Tier.GOLD: 50,       # Reach Level 50 for Gold
	Tier.PLATINUM: 75,   # Reach Level 75 for Platinum
	Tier.DIAMOND: 100    # Reach Level 100 for Diamond
}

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
@export var total_xp: int = 0:
	set(value):
		total_xp = value
		_process_progression()

## level: player level (1-100)
@export var level: int = 1

## current_tier: player tier (Apprentice -> Diamond)
@export var current_tier: Tier = Tier.APPRENTICE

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
	# Setting total_xp triggers _process_progression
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


# ── Progression Logic ────────────────────────────────────────────────────────

# Basic RPG Geometric Scaling: XP needed for next level
func get_xp_for_level(lvl: int) -> int:
	if lvl <= 1: return 0
	return int(100 * pow(1.1, lvl - 1) + (lvl - 1) * 50)


func _process_progression() -> void:
	# 1. Check for Level Up
	var next_level_xp := get_xp_for_level(level + 1)
	while total_xp >= next_level_xp:
		level += 1
		leveled_up.emit(level)
		next_level_xp = get_xp_for_level(level + 1)
		_check_tier_update()


# 2. Check for Tier Up based on the new level
func _check_tier_update() -> void:
	var target_tier := current_tier
	
	# Check all tiers to find the highest one the current level satisfies
	for tier_key in TIER_LEVEL_REQUIREMENTS:
		if level >= TIER_LEVEL_REQUIREMENTS[tier_key]:
			if tier_key > target_tier:
				target_tier = tier_key as Tier
	
	if target_tier > current_tier:
		current_tier = target_tier
		tier_up.emit(current_tier)
		_trigger_hardware_celebration()


func _trigger_hardware_celebration() -> void:
	# Access PhoenixBridge autoload
	var bridge = _get_phoenix_bridge()
	if bridge and bridge.has_method("publish_tier_up"):
		var tier_name = Tier.keys()[current_tier].capitalize()
		bridge.publish_tier_up(tier_name)


func _get_phoenix_bridge() -> Node:
	# Safely resolve PhoenixBridge autoload
	var root = _get_root()
	if root and root.has_node("PhoenixBridge"):
		return root.get_node("PhoenixBridge")
	return null


func _get_root() -> Node:
	# Engine.get_main_loop() is the SceneTree in running game
	var main_loop = Engine.get_main_loop()
	if main_loop is SceneTree:
		return main_loop.root
	return null
