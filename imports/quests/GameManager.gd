extends Node
## GameManager - Central game state and player data management
## Autoload singleton - access via GameManager.method()

signal game_state_changed(new_state: GameState)
signal emotion_changed(emotion: String, intensity: float)
signal player_data_changed()
signal gold_changed(new_amount: int)
signal xp_changed(new_amount: int, new_level: int)

enum GameState { MENU, PLAYING, PAUSED, QUEST, CUTSCENE, LOADING }
var current_state: GameState = GameState.MENU

## Player data - persisted via SaveManager
var player_data := {
	"name": "Ezra",
	"level": 1,
	"xp": 0,
	"gold": 0,
	"health": 100,
	"max_health": 100,
	"emotions": {
		"happy": 0.5,
		"calm": 0.5,
		"focus": 0.5,
		"confidence": 0.5,
		"resilience": 0.5
	},
	"quests_completed": [],
	"collectibles": {},
	"unlocked_abilities": ["jump", "run"],
	"easter_eggs_found": [],
	"play_time_seconds": 0,
	"settings": {
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"colorblind_mode": "none",
		"dyslexia_font": false
	}
}

## Player position for world managers
var player_position: Vector3 = Vector3.ZERO

## Time tracking
var _play_time_start: float = 0.0


func _ready() -> void:
	_play_time_start = Time.get_unix_time_from_system()
	process_mode = Node.PROCESS_MODE_ALWAYS  # Keep running when paused
	# Start in playing state
	change_state(GameState.PLAYING)


func _process(_delta: float) -> void:
	# Update play time
	if current_state == GameState.PLAYING:
		player_data.play_time_seconds = int(Time.get_unix_time_from_system() - _play_time_start)


## State Management
func change_state(new_state: GameState) -> void:
	var old_state = current_state
	current_state = new_state

	match new_state:
		GameState.PAUSED:
			get_tree().paused = true
		GameState.PLAYING:
			get_tree().paused = false
		GameState.CUTSCENE:
			# Disable player input during cutscenes
			pass

	emit_signal("game_state_changed", new_state)
	print("[GameManager] State changed: %s -> %s" % [GameState.keys()[old_state], GameState.keys()[new_state]])


func pause_game() -> void:
	if current_state == GameState.PLAYING:
		change_state(GameState.PAUSED)


func resume_game() -> void:
	if current_state == GameState.PAUSED:
		change_state(GameState.PLAYING)


## XP and Leveling
func add_xp(amount: int) -> void:
	player_data.xp += amount

	var level_up_occurred = false
	while player_data.xp >= get_xp_for_level(player_data.level + 1):
		player_data.xp -= get_xp_for_level(player_data.level + 1)
		player_data.level += 1
		level_up_occurred = true
		_on_level_up()

	emit_signal("xp_changed", player_data.xp, player_data.level)
	emit_signal("player_data_changed")


func get_xp_for_level(level: int) -> int:
	# SM64-style exponential scaling
	return int(100 * pow(level, 1.5))


func get_xp_progress() -> float:
	var needed = get_xp_for_level(player_data.level + 1)
	return float(player_data.xp) / float(needed)


func _on_level_up() -> void:
	# Increase max health
	player_data.max_health += 10
	player_data.health = player_data.max_health

	# Trigger celebration
	EventBus.emit_signal("level_up", player_data.level)

	# Easter egg: DBZ "Over 9000" at level 10
	if player_data.level >= 10:
		var power_level = player_data.level * 1000
		if power_level > 9000 and not "dbz_power_level" in player_data.easter_eggs_found:
			EventBus.emit_signal("easter_egg_found", "dbz_power_level")

	print("[GameManager] LEVEL UP! Now level %d" % player_data.level)


## Gold Management
func add_gold(amount: int) -> void:
	player_data.gold += amount
	emit_signal("gold_changed", player_data.gold)
	emit_signal("player_data_changed")


func spend_gold(amount: int) -> bool:
	if player_data.gold >= amount:
		player_data.gold -= amount
		emit_signal("gold_changed", player_data.gold)
		emit_signal("player_data_changed")
		return true
	return false


## Emotion System - Core of Ezra's Quest
func update_emotion(emotion: String, delta: float) -> void:
	if emotion in player_data.emotions:
		var old_value = player_data.emotions[emotion]
		player_data.emotions[emotion] = clampf(old_value + delta, 0.0, 1.0)

		emit_signal("emotion_changed", emotion, player_data.emotions[emotion])

		# Check for emotion milestones
		if old_value < 0.9 and player_data.emotions[emotion] >= 0.9:
			EventBus.emit_signal("emotion_milestone", emotion, "high")
		elif old_value > 0.1 and player_data.emotions[emotion] <= 0.1:
			EventBus.emit_signal("emotion_milestone", emotion, "low")


func get_emotion(emotion: String) -> float:
	return player_data.emotions.get(emotion, 0.5)


func get_dominant_emotion() -> String:
	var highest = 0.0
	var dominant = "calm"
	for emotion in player_data.emotions:
		if player_data.emotions[emotion] > highest:
			highest = player_data.emotions[emotion]
			dominant = emotion
	return dominant


## Health Management
func take_damage(amount: int) -> void:
	player_data.health = max(0, player_data.health - amount)
	emit_signal("player_data_changed")

	if player_data.health <= 0:
		_on_player_defeated()


func heal(amount: int) -> void:
	player_data.health = min(player_data.max_health, player_data.health + amount)
	emit_signal("player_data_changed")


func _on_player_defeated() -> void:
	# Gentle failure - resilience building, not punishment
	update_emotion("resilience", 0.05)  # Actually gain resilience from failure!
	EventBus.emit_signal("player_defeated")

	# Respawn with some health
	await get_tree().create_timer(2.0).timeout
	player_data.health = int(player_data.max_health * 0.5)
	emit_signal("player_data_changed")


## Abilities
func unlock_ability(ability: String) -> void:
	if not ability in player_data.unlocked_abilities:
		player_data.unlocked_abilities.append(ability)
		EventBus.emit_signal("ability_unlocked", ability)


func has_ability(ability: String) -> bool:
	return ability in player_data.unlocked_abilities


## Collectibles
func add_collectible(item_type: String, amount: int = 1) -> void:
	if not item_type in player_data.collectibles:
		player_data.collectibles[item_type] = 0
	player_data.collectibles[item_type] += amount

	EventBus.emit_signal("collectible_picked", item_type, amount)
	emit_signal("player_data_changed")


func get_collectible_count(item_type: String) -> int:
	return player_data.collectibles.get(item_type, 0)


## Quest Tracking
func complete_quest(quest_id: String) -> void:
	if not quest_id in player_data.quests_completed:
		player_data.quests_completed.append(quest_id)
		emit_signal("player_data_changed")


func is_quest_completed(quest_id: String) -> bool:
	return quest_id in player_data.quests_completed


## Easter Eggs
func discover_easter_egg(egg_id: String) -> void:
	if not egg_id in player_data.easter_eggs_found:
		player_data.easter_eggs_found.append(egg_id)
		EventBus.emit_signal("easter_egg_found", egg_id)
		emit_signal("player_data_changed")


## Data Access
func get_data() -> Dictionary:
	return player_data.duplicate(true)


func set_data(data: Dictionary) -> void:
	player_data = data
	emit_signal("player_data_changed")


## Spawn point for area transitions
var _next_spawn_point := ""


func set_spawn_point(spawn_name: String) -> void:
	_next_spawn_point = spawn_name


func get_spawn_point() -> String:
	var spawn := _next_spawn_point
	_next_spawn_point = ""
	return spawn


## Player lock state for dialogues/cutscenes
var _player_locked := false


func set_player_locked(locked: bool) -> void:
	_player_locked = locked


func is_player_locked() -> bool:
	return _player_locked
