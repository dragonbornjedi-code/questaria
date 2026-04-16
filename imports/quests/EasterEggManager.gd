extends Node
class_name EasterEggManager
## Easter egg detection and rewards system
## References: DBZ over 9000, Pokemon catch, Mario hidden blocks, Numberblocks fusion

signal easter_egg_found(egg_id: String, reward: Dictionary)
signal achievement_unlocked(achievement: String)

# Easter egg definitions
const EASTER_EGGS := {
	# Dragon Ball Z - Power Level Over 9000
	"dbz_over_9000": {
		"name": "It's Over 9000!",
		"description": "Reach 9001+ XP in a single session",
		"trigger_type": "xp_threshold",
		"threshold": 9001,
		"reward": {"gold": 100, "title": "Super Saiyan"},
		"sound": "over_9000",
		"animation": "power_up_aura"
	},

	# Pokemon - Gotta Catch 'Em All
	"pokemon_catch": {
		"name": "Gotta Catch 'Em All!",
		"description": "Complete quests in all 20 categories",
		"trigger_type": "all_categories",
		"reward": {"gold": 200, "title": "Pokemon Master"},
		"sound": "pokemon_catch",
		"animation": "pokeball_throw"
	},

	# Mario - Hidden Blocks
	"mario_block_1": {
		"name": "Hidden Block!",
		"description": "Found a secret Mario block",
		"trigger_type": "location",
		"location": Vector3(0, 5, 0),  # Placeholder coords
		"reward": {"gold": 10, "item": "mushroom"},
		"sound": "mario_coin",
		"animation": "block_hit"
	},

	# Numberblocks Fusion
	"numberblocks_fusion": {
		"name": "Numberblocks Unite!",
		"description": "Complete 5 + 5 math quests to make 10",
		"trigger_type": "math_combo",
		"combo": [5, 5],
		"reward": {"gold": 50, "companion": "ten_block"},
		"sound": "fusion",
		"animation": "numberblock_combine"
	},

	# Sonic - Gotta Go Fast
	"sonic_speed": {
		"name": "Gotta Go Fast!",
		"description": "Complete 5 quests in under 10 minutes",
		"trigger_type": "speed_run",
		"quest_count": 5,
		"time_limit": 600,  # seconds
		"reward": {"gold": 75, "title": "Speed Demon"},
		"sound": "sonic_ring",
		"animation": "blue_blur"
	},

	# Zelda - Secret Found
	"zelda_secret": {
		"name": "Secret Found!",
		"description": "Discover a hidden area",
		"trigger_type": "exploration",
		"reward": {"gold": 25, "item": "heart_piece"},
		"sound": "zelda_secret",
		"animation": "treasure_chest"
	},

	# Undertale - Mercy
	"undertale_mercy": {
		"name": "Mercy!",
		"description": "Choose kindness in 10 social quests",
		"trigger_type": "choice_count",
		"choice": "mercy",
		"count": 10,
		"reward": {"gold": 100, "title": "Pacifist"},
		"sound": "undertale_spare",
		"animation": "heart_glow"
	},

	# Minecraft - Diamond Find
	"minecraft_diamond": {
		"name": "Diamonds!",
		"description": "Earn 1000 total gold",
		"trigger_type": "gold_threshold",
		"threshold": 1000,
		"reward": {"item": "diamond_pickaxe", "gold": 50},
		"sound": "minecraft_levelup",
		"animation": "diamond_sparkle"
	},

	# Kirby - All You Can Eat
	"kirby_feast": {
		"name": "All You Can Eat!",
		"description": "Complete all nutrition quests in one day",
		"trigger_type": "daily_category",
		"category": "nutrition",
		"reward": {"gold": 40, "title": "Hungry Hero"},
		"sound": "kirby_inhale",
		"animation": "feast_mode"
	},

	# Star Wars - Use the Force
	"starwars_force": {
		"name": "Use the Force!",
		"description": "Complete 3 meditation quests in a row",
		"trigger_type": "streak",
		"category": "MM",
		"streak": 3,
		"reward": {"gold": 60, "title": "Jedi Apprentice"},
		"sound": "lightsaber",
		"animation": "force_glow"
	}
}

# Tracking state
var discovered_eggs: Array[String] = []
var session_xp := 0
var categories_completed: Array[String] = []
var speed_run_start := 0.0
var speed_run_count := 0
var mercy_choices := 0
var total_gold := 0
var current_streak := {}


func _ready() -> void:
	# Connect to relevant signals
	_connect_to_game_systems()
	_load_discovered_eggs()


func _connect_to_game_systems() -> void:
	"""Connect to GameManager and QuestManager for tracking."""
	var game_manager = get_node_or_null("/root/GameManager")
	if game_manager:
		if game_manager.has_signal("quest_completed"):
			game_manager.quest_completed.connect(_on_quest_completed)
		if game_manager.has_signal("xp_gained"):
			game_manager.xp_gained.connect(_on_xp_gained)
		if game_manager.has_signal("gold_earned"):
			game_manager.gold_earned.connect(_on_gold_earned)


func _load_discovered_eggs() -> void:
	"""Load previously discovered easter eggs from save."""
	# TODO: Load from save file
	pass


func _save_discovered_eggs() -> void:
	"""Save discovered easter eggs."""
	# TODO: Save to file
	pass


func check_easter_egg(egg_id: String) -> bool:
	"""Check if a specific easter egg condition is met."""
	if egg_id in discovered_eggs:
		return false  # Already found

	var egg = EASTER_EGGS.get(egg_id)
	if not egg:
		return false

	var triggered := false

	match egg.trigger_type:
		"xp_threshold":
			triggered = session_xp >= egg.threshold
		"gold_threshold":
			triggered = total_gold >= egg.threshold
		"all_categories":
			triggered = categories_completed.size() >= 20
		"speed_run":
			if speed_run_count >= egg.quest_count:
				var elapsed = Time.get_ticks_msec() / 1000.0 - speed_run_start
				triggered = elapsed <= egg.time_limit
		"choice_count":
			triggered = mercy_choices >= egg.count
		"streak":
			var cat_streak = current_streak.get(egg.category, 0)
			triggered = cat_streak >= egg.streak

	if triggered:
		_trigger_easter_egg(egg_id)

	return triggered


func _trigger_easter_egg(egg_id: String) -> void:
	"""Trigger an easter egg discovery."""
	if egg_id in discovered_eggs:
		return

	var egg = EASTER_EGGS[egg_id]
	discovered_eggs.append(egg_id)

	print("[EasterEgg] FOUND: %s - %s" % [egg.name, egg.description])

	# Play effects
	_play_easter_egg_effects(egg)

	# Grant rewards
	easter_egg_found.emit(egg_id, egg.reward)

	# Check for achievement
	if egg.reward.has("title"):
		achievement_unlocked.emit(egg.reward.title)

	_save_discovered_eggs()


func _play_easter_egg_effects(egg: Dictionary) -> void:
	"""Play sound and animation for easter egg discovery."""
	# TODO: Play actual sound effect
	print("[EasterEgg] Playing sound: %s" % egg.sound)

	# TODO: Play animation
	print("[EasterEgg] Playing animation: %s" % egg.animation)


func _on_quest_completed(quest_data: Dictionary) -> void:
	"""Handle quest completion for easter egg tracking."""
	var category = quest_data.get("category", "")

	# Track category completion
	if category and category not in categories_completed:
		categories_completed.append(category)

	# Track streaks
	if category:
		current_streak[category] = current_streak.get(category, 0) + 1
		# Reset other category streaks
		for cat in current_streak.keys():
			if cat != category:
				current_streak[cat] = 0

	# Speed run tracking
	if speed_run_count == 0:
		speed_run_start = Time.get_ticks_msec() / 1000.0
	speed_run_count += 1

	# Check all relevant easter eggs
	check_easter_egg("pokemon_catch")
	check_easter_egg("sonic_speed")
	check_easter_egg("starwars_force")


func _on_xp_gained(amount: int) -> void:
	"""Track XP for easter eggs."""
	session_xp += amount
	check_easter_egg("dbz_over_9000")


func _on_gold_earned(amount: int) -> void:
	"""Track gold for easter eggs."""
	total_gold += amount
	check_easter_egg("minecraft_diamond")


func record_mercy_choice() -> void:
	"""Record a mercy/kindness choice for Undertale easter egg."""
	mercy_choices += 1
	check_easter_egg("undertale_mercy")


func check_location(position: Vector3) -> void:
	"""Check if player is near any location-based easter eggs."""
	for egg_id in EASTER_EGGS:
		var egg = EASTER_EGGS[egg_id]
		if egg.trigger_type == "location":
			var distance = position.distance_to(egg.location)
			if distance < 2.0:  # Within 2 units
				_trigger_easter_egg(egg_id)


func check_math_combo(numbers: Array) -> void:
	"""Check for Numberblocks fusion easter egg."""
	var egg = EASTER_EGGS["numberblocks_fusion"]
	if numbers == egg.combo or numbers == [egg.combo[1], egg.combo[0]]:
		_trigger_easter_egg("numberblocks_fusion")


func get_discovered_count() -> int:
	return discovered_eggs.size()


func get_total_count() -> int:
	return EASTER_EGGS.size()


func get_undiscovered() -> Array[String]:
	var undiscovered: Array[String] = []
	for egg_id in EASTER_EGGS:
		if egg_id not in discovered_eggs:
			undiscovered.append(egg_id)
	return undiscovered


func reset_session_tracking() -> void:
	"""Reset session-based tracking (call at session start)."""
	session_xp = 0
	speed_run_start = 0.0
	speed_run_count = 0
