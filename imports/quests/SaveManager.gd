extends Node
## SaveManager - Handles game persistence with backup and error recovery
## Autoload singleton

signal save_started()
signal save_completed(success: bool)
signal load_started()
signal load_completed(success: bool)

const SAVE_PATH := "user://save_game.json"
const BACKUP_PATH := "user://save_backup.json"
const AUTO_SAVE_INTERVAL := 300.0  # 5 minutes

var _auto_save_timer: float = 0.0
var _is_saving := false


func _ready() -> void:
	# Connect to save request events
	EventBus.save_requested.connect(_on_save_requested)

	# AUTO-SAVE ON QUEST COMPLETION - Never lose progress!
	EventBus.quest_completed.connect(_on_quest_completed)

	# Also auto-save on level up
	EventBus.level_up.connect(_on_level_up)

	# And when Dragon Ball is collected
	DragonBallSystem.dragon_ball_collected.connect(_on_dragon_ball_collected)


## Auto-save when quest is completed
func _on_quest_completed(_quest_id: String, _rewards: Dictionary) -> void:
	print("[SaveManager] Quest completed - auto-saving...")
	save_game()


## Auto-save on level up
func _on_level_up(_new_level: int) -> void:
	print("[SaveManager] Level up - auto-saving...")
	save_game()


## Auto-save when Dragon Ball is collected
func _on_dragon_ball_collected(_ball_number: int, _total: int) -> void:
	print("[SaveManager] Dragon Ball collected - auto-saving...")
	save_game()


func _process(delta: float) -> void:
	# Auto-save while playing
	if GameManager.current_state == GameManager.GameState.PLAYING:
		_auto_save_timer += delta
		if _auto_save_timer >= AUTO_SAVE_INTERVAL:
			_auto_save_timer = 0.0
			save_game()


## Save the current game state
func save_game() -> bool:
	if _is_saving:
		push_warning("[SaveManager] Save already in progress")
		return false

	_is_saving = true
	emit_signal("save_started")

	# Backup existing save first
	if FileAccess.file_exists(SAVE_PATH):
		var backup_result = _create_backup()
		if not backup_result:
			push_warning("[SaveManager] Backup failed, continuing with save anyway")

	# Prepare save data
	var save_data := {
		"version": "1.0.0",
		"timestamp": Time.get_unix_time_from_system(),
		"player": GameManager.get_data(),
		"quests": _get_quest_state(),
		"world": _get_world_state(),
		"dragon_balls": DragonBallSystem.get_save_data(),
		"npc_hints": NPCDatabase.get_save_data(),
	}

	# Write to file
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("[SaveManager] Failed to open save file: %s" % FileAccess.get_open_error())
		_is_saving = false
		emit_signal("save_completed", false)
		return false

	var json_string := JSON.stringify(save_data, "\t")
	file.store_string(json_string)
	file.close()

	_is_saving = false
	emit_signal("save_completed", true)
	print("[SaveManager] Game saved successfully")
	return true


## Load game state from file
func load_game() -> bool:
	emit_signal("load_started")

	if not FileAccess.file_exists(SAVE_PATH):
		print("[SaveManager] No save file found")
		emit_signal("load_completed", false)
		return false

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("[SaveManager] Failed to open save file")
		emit_signal("load_completed", false)
		return false

	var json_string := file.get_as_text()
	file.close()

	var json := JSON.new()
	var parse_result := json.parse(json_string)
	if parse_result != OK:
		push_error("[SaveManager] Failed to parse save file: %s" % json.get_error_message())
		# Try loading backup
		return _load_backup()

	var save_data: Dictionary = json.get_data()

	# Validate save data
	if not _validate_save_data(save_data):
		push_error("[SaveManager] Save data validation failed")
		return _load_backup()

	# Apply loaded data
	_apply_save_data(save_data)

	emit_signal("load_completed", true)
	print("[SaveManager] Game loaded successfully")
	return true


## Create a backup of the current save
func _create_backup() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return true  # Nothing to backup

	var source := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if source == null:
		return false

	var content := source.get_as_text()
	source.close()

	var dest := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
	if dest == null:
		return false

	dest.store_string(content)
	dest.close()

	return true


## Try to load from backup
func _load_backup() -> bool:
	if not FileAccess.file_exists(BACKUP_PATH):
		push_error("[SaveManager] No backup file found")
		emit_signal("load_completed", false)
		return false

	print("[SaveManager] Attempting to load from backup...")

	var file := FileAccess.open(BACKUP_PATH, FileAccess.READ)
	if file == null:
		emit_signal("load_completed", false)
		return false

	var json_string := file.get_as_text()
	file.close()

	var json := JSON.new()
	if json.parse(json_string) != OK:
		emit_signal("load_completed", false)
		return false

	var save_data: Dictionary = json.get_data()
	if not _validate_save_data(save_data):
		emit_signal("load_completed", false)
		return false

	_apply_save_data(save_data)
	emit_signal("load_completed", true)
	print("[SaveManager] Loaded from backup successfully")
	return true


## Validate save data structure
func _validate_save_data(data: Dictionary) -> bool:
	if not data.has("version"):
		return false
	if not data.has("player"):
		return false
	if not data.player is Dictionary:
		return false
	return true


## Apply loaded data to game systems
func _apply_save_data(data: Dictionary) -> void:
	# Player data
	if data.has("player"):
		GameManager.set_data(data.player)

	# Quest state
	if data.has("quests"):
		_apply_quest_state(data.quests)

	# World state
	if data.has("world"):
		_apply_world_state(data.world)

	# Dragon Ball state - IMPORTANT for preserving collection progress
	if data.has("dragon_balls"):
		DragonBallSystem.load_save_data(data.dragon_balls)

	# NPC hint usage
	if data.has("npc_hints"):
		NPCDatabase.load_save_data(data.npc_hints)


## Get current quest state for saving
func _get_quest_state() -> Dictionary:
	if not QuestManager:
		return {}

	return {
		"active_quests": QuestManager.active_quests.keys(),
		"completed_quests": QuestManager.completed_quests,
		"daily_quests": QuestManager.daily_quests,
		"chaos_modifier": QuestManager.chaos_modifier,
		"performance_data": QuestManager.performance_data,
	}


## Apply quest state from save
func _apply_quest_state(data: Dictionary) -> void:
	if not QuestManager:
		return

	# Restore completed quests
	if "completed_quests" in data:
		QuestManager.completed_quests = data.completed_quests

	# Restore active quests
	if "active_quests" in data:
		for quest_id in data.active_quests:
			if not quest_id in QuestManager.active_quests:
				QuestManager.start_quest(quest_id)

	# Restore daily quests
	if "daily_quests" in data:
		QuestManager.daily_quests = data.daily_quests

	# Restore chaos modifier
	if "chaos_modifier" in data:
		QuestManager.chaos_modifier = data.chaos_modifier

	# Restore performance data (understanding scores per category/topic)
	if "performance_data" in data:
		QuestManager.performance_data = data.performance_data


## Get current world state for saving
func _get_world_state() -> Dictionary:
	return {
		"player_position": {
			"x": GameManager.player_position.x,
			"y": GameManager.player_position.y,
			"z": GameManager.player_position.z
		}
	}


## Apply world state from save
func _apply_world_state(data: Dictionary) -> void:
	if data.has("player_position"):
		var pos = data.player_position
		GameManager.player_position = Vector3(pos.x, pos.y, pos.z)


## Delete save file (for new game)
func delete_save() -> bool:
	var deleted := false

	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		deleted = true

	if FileAccess.file_exists(BACKUP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))

	return deleted


## Check if a save file exists
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


## Event handler
func _on_save_requested() -> void:
	save_game()
