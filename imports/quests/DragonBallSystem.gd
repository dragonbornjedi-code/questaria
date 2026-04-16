extends Node
## Note: Removed class_name to avoid hiding autoload singleton
## Access this script via the DragonBallSystem autoload instead
## Dragon Ball Collection System - DBZ Easter Egg
## Collect all 7 Dragon Balls, summon Shenron, make a wish!

signal dragon_ball_collected(ball_number: int, total: int)
signal all_dragon_balls_collected()
signal shenron_summoned()
signal wish_granted(wish_type: String, reward: Dictionary)
signal dragon_balls_scattered()

## Testing level signals
signal testing_level_reached(level: int)
signal category_test_completed(category: String, score: float, passed: bool)
signal all_tests_passed(level: int)
signal test_failed(level: int, failed_categories: Array)

## Dragon Ball tracking
var collected_balls: Array[int] = []  # Which balls (1-7) are collected
var wishes_made: int = 0
var shenron_available := false

## Testing levels - EVERY 5th level requires passing ALL category tests at 90%+
## Dragon Ball is awarded ONLY upon passing the test level
## NO LEVEL CAP - this cycles infinitely!
## Levels 5,10,15,20,25,30,35 = first cycle
## Levels 40,45,50,55,60,65,70 = second cycle, etc.
const TEST_PASS_THRESHOLD := 0.90  # 90% required to pass

## Current Dragon Ball cycle (0 = first set, 1 = second set after first wish, etc.)
var current_cycle: int = 0

## Total Shenron summons across all cycles
var total_wishes_granted: int = 0

## Track test results for current testing level
var current_test_results: Dictionary = {}  # category -> score (0.0-1.0)
var awaiting_test_completion := false

## Wish Categories
enum WishType {
	SKIN,
	COMPANION,
	ABILITY,
	MOUNT,
	GOLD,
	XP_BOOST
}

## Available wishes - Shenron can grant any of these
const WISHES := {
	# Special Skins
	"skin_super_saiyan": {
		"type": WishType.SKIN,
		"name": "Super Saiyan Skin",
		"description": "Transform with golden hair and aura!",
		"rarity": "legendary"
	},
	"skin_goku_gi": {
		"type": WishType.SKIN,
		"name": "Goku's Gi",
		"description": "The iconic orange fighting uniform.",
		"rarity": "epic"
	},
	"skin_vegeta_armor": {
		"type": WishType.SKIN,
		"name": "Saiyan Armor",
		"description": "Vegeta's royal battle armor.",
		"rarity": "epic"
	},
	"skin_piccolo": {
		"type": WishType.SKIN,
		"name": "Piccolo's Cape",
		"description": "Weighted training gear of the Namekian warrior.",
		"rarity": "epic"
	},

	# Companions/Pets
	"companion_flying_nimbus": {
		"type": WishType.COMPANION,
		"name": "Flying Nimbus",
		"description": "A magical cloud that only the pure of heart can ride!",
		"rarity": "legendary",
		"can_fly": true
	},
	"companion_baby_dragon": {
		"type": WishType.COMPANION,
		"name": "Baby Shenron",
		"description": "A tiny dragon companion who follows you everywhere.",
		"rarity": "legendary"
	},
	"companion_puar": {
		"type": WishType.COMPANION,
		"name": "Puar",
		"description": "A shape-shifting flying cat!",
		"rarity": "epic"
	},
	"companion_korin": {
		"type": WishType.COMPANION,
		"name": "Korin",
		"description": "The wise cat sage. Gives bonus XP!",
		"rarity": "epic",
		"xp_bonus": 0.1
	},

	# Special Abilities
	"ability_kamehameha": {
		"type": WishType.ABILITY,
		"name": "Kamehameha",
		"description": "The legendary energy wave attack!",
		"rarity": "legendary",
		"damage": 100,
		"charge_time": 2.0
	},
	"ability_instant_transmission": {
		"type": WishType.ABILITY,
		"name": "Instant Transmission",
		"description": "Teleport anywhere you can see!",
		"rarity": "legendary",
		"cooldown": 30.0
	},
	"ability_ki_flight": {
		"type": WishType.ABILITY,
		"name": "Ki Flight",
		"description": "Fly using your own energy! (No mount needed)",
		"rarity": "legendary"
	},
	"ability_solar_flare": {
		"type": WishType.ABILITY,
		"name": "Solar Flare",
		"description": "Blind all enemies temporarily!",
		"rarity": "epic",
		"duration": 5.0
	},

	# Mounts (early access before level 100)
	"mount_nimbus_cloud": {
		"type": WishType.MOUNT,
		"name": "Flying Nimbus Mount",
		"description": "Ride the magical cloud through the sky!",
		"rarity": "legendary"
	},

	# Resources
	"gold_fortune": {
		"type": WishType.GOLD,
		"name": "Fortune",
		"description": "Receive 10,000 gold!",
		"amount": 10000,
		"rarity": "rare"
	},
	"xp_wisdom": {
		"type": WishType.XP_BOOST,
		"name": "Wisdom of the Elders",
		"description": "Gain 5 levels instantly!",
		"levels": 5,
		"rarity": "epic"
	}
}

## Wishes the player has already received (can't wish for same thing twice)
var granted_wishes: Array[String] = []


func _ready() -> void:
	# Connect to level up events
	EventBus.level_up.connect(_on_level_up)


func _on_level_up(new_level: int) -> void:
	# Check if this is a testing level (EVERY 5th level - infinite!)
	if is_testing_level(new_level):
		# Don't auto-award - must pass tests first!
		awaiting_test_completion = true
		current_test_results.clear()
		emit_signal("testing_level_reached", new_level)

		var ball_number := get_ball_number_for_level(new_level)
		EventBus.emit_signal("ui_prompt", "TESTING LEVEL %d! Pass all category tests at 90%%+ to earn Dragon Ball #%d!" % [new_level, ball_number])


## Check if a level is a testing level (every 5th level, infinite)
func is_testing_level(level: int) -> bool:
	return level > 0 and level % 5 == 0


## Get which Dragon Ball (1-7) this level awards
func get_ball_number_for_level(level: int) -> int:
	if not is_testing_level(level):
		return 0

	# Calculate position in current cycle
	# Level 5 = ball 1, level 10 = ball 2, ... level 35 = ball 7
	# Level 40 = ball 1 (new cycle), level 45 = ball 2, etc.
	var test_index := (level / 5) - 1  # 0-indexed
	var ball_in_cycle := (test_index % 7) + 1  # 1-7
	return ball_in_cycle


## Get which cycle we're in based on level
func get_cycle_for_level(level: int) -> int:
	if not is_testing_level(level):
		return current_cycle
	var test_index := (level / 5) - 1
	return test_index / 7  # Integer division


## Submit a test result for a category
func submit_test_result(category: String, score: float) -> void:
	if not awaiting_test_completion:
		return

	current_test_results[category] = score
	var passed := score >= TEST_PASS_THRESHOLD

	emit_signal("category_test_completed", category, score, passed)

	if passed:
		EventBus.emit_signal("ui_prompt", "%s Test: %.0f%% - PASSED!" % [category, score * 100])
	else:
		EventBus.emit_signal("ui_prompt", "%s Test: %.0f%% - Need 90%% to pass!" % [category, score * 100])


## Check if all required tests are complete and passing
func check_all_tests_passed() -> bool:
	if not awaiting_test_completion:
		return false

	# Get all required categories from GameManager
	var required_categories := _get_required_categories()

	# Check each category
	var failed_categories: Array[String] = []
	for category in required_categories:
		if category not in current_test_results:
			return false  # Test not yet taken
		if current_test_results[category] < TEST_PASS_THRESHOLD:
			failed_categories.append(category)

	var current_level: int = GameManager.player_data.get("level", 1)

	if failed_categories.size() == 0:
		# All tests passed!
		awaiting_test_completion = false
		emit_signal("all_tests_passed", current_level)

		# NOW award the Dragon Ball (using infinite cycle calculation)
		var ball_number := get_ball_number_for_level(current_level)
		collect_dragon_ball(ball_number)
		return true
	else:
		emit_signal("test_failed", current_level, failed_categories)
		return false


## Get required test categories (from quest system)
func _get_required_categories() -> Array[String]:
	# These match the 20 categories from QUEST_CATEGORY_MASTER.md
	return [
		"L",   # Literacy
		"M",   # Mathematics
		"S",   # Science
		"T",   # Technology
		"H",   # History & Culture
		"LC",  # Language & Communication
		"PF",  # Physical Fitness
		"YM",  # Yoga & Mindful Movement
		"GM",  # Gross Motor Skills
		"FM",  # Fine Motor Skills
		"ER",  # Emotional Regulation
		"SS",  # Social Skills
		"SC",  # Self-Care & Hygiene
		"MM",  # Meditation & Mindfulness
		"HS",  # Household Skills
		"SA",  # Safety & Awareness
		"MR",  # Money & Responsibility
		"TM",  # Time Management
		"VA",  # Visual Arts
		"MP"   # Music & Performing Arts
	]


## Get test status for UI display
func get_test_status() -> Dictionary:
	var required := _get_required_categories()
	var status := {
		"awaiting": awaiting_test_completion,
		"categories": {},
		"passed_count": 0,
		"total_count": required.size()
	}

	for category in required:
		if category in current_test_results:
			var score: float = current_test_results[category]
			var passed := score >= TEST_PASS_THRESHOLD
			status.categories[category] = {"score": score, "passed": passed, "completed": true}
			if passed:
				status.passed_count += 1
		else:
			status.categories[category] = {"score": 0.0, "passed": false, "completed": false}

	return status


func collect_dragon_ball(ball_number: int) -> void:
	if ball_number in collected_balls:
		return  # Already have this one

	collected_balls.append(ball_number)
	collected_balls.sort()

	emit_signal("dragon_ball_collected", ball_number, collected_balls.size())

	# Play collection effects
	EventBus.emit_signal("sfx_requested", "dragon_ball_collect", null)

	# Special message based on which ball
	var star_name := _get_star_name(ball_number)
	EventBus.emit_signal("ui_prompt", "You found the %s Dragon Ball!" % star_name)

	# Check if all 7 collected
	if collected_balls.size() >= 7:
		shenron_available = true
		emit_signal("all_dragon_balls_collected")
		EventBus.emit_signal("ui_prompt", "All 7 Dragon Balls collected! Summon Shenron!")


func _get_star_name(ball_number: int) -> String:
	match ball_number:
		1: return "One-Star"
		2: return "Two-Star"
		3: return "Three-Star"
		4: return "Four-Star"  # Goku's grandfather's ball!
		5: return "Five-Star"
		6: return "Six-Star"
		7: return "Seven-Star"
		_: return "Mystery"


func can_summon_shenron() -> bool:
	return collected_balls.size() >= 7 and shenron_available


func summon_shenron() -> void:
	if not can_summon_shenron():
		EventBus.emit_signal("ui_prompt", "Collect all 7 Dragon Balls first!")
		return

	emit_signal("shenron_summoned")

	# Epic summoning sequence
	GameManager.change_state(GameManager.GameState.CUTSCENE)

	# Play Shenron summoning effects
	EventBus.emit_signal("sfx_requested", "shenron_summon", null)
	EventBus.emit_signal("music_requested", "shenron_theme")

	# Sky darkens, dragon appears...
	EventBus.emit_signal("cutscene_started", "shenron_summon")


func get_available_wishes() -> Array[Dictionary]:
	var available: Array[Dictionary] = []

	for wish_id in WISHES:
		if wish_id not in granted_wishes:
			var wish = WISHES[wish_id].duplicate()
			wish["id"] = wish_id
			available.append(wish)

	return available


func make_wish(wish_id: String) -> bool:
	if not can_summon_shenron():
		return false

	if wish_id not in WISHES:
		return false

	if wish_id in granted_wishes:
		EventBus.emit_signal("ui_prompt", "This wish has already been granted!")
		return false

	var wish = WISHES[wish_id]

	# Grant the wish based on type
	match wish.type:
		WishType.SKIN:
			_grant_skin(wish_id, wish)
		WishType.COMPANION:
			_grant_companion(wish_id, wish)
		WishType.ABILITY:
			_grant_ability(wish_id, wish)
		WishType.MOUNT:
			_grant_mount(wish_id, wish)
		WishType.GOLD:
			GameManager.add_gold(wish.amount)
		WishType.XP_BOOST:
			for i in range(wish.levels):
				GameManager.add_xp(GameManager.get_xp_for_level(GameManager.player_data.level + 1))

	# Mark wish as granted
	granted_wishes.append(wish_id)
	wishes_made += 1

	emit_signal("wish_granted", wish_id, wish)

	# Shenron leaves, Dragon Balls scatter
	_scatter_dragon_balls()

	# End cutscene
	await get_tree().create_timer(3.0).timeout
	EventBus.emit_signal("cutscene_ended", "shenron_summon")
	GameManager.change_state(GameManager.GameState.PLAYING)

	return true


func _grant_skin(wish_id: String, wish: Dictionary) -> void:
	if not "unlocked_skins" in GameManager.player_data:
		GameManager.player_data["unlocked_skins"] = []
	GameManager.player_data.unlocked_skins.append(wish_id)
	EventBus.emit_signal("ui_prompt", "Skin unlocked: %s!" % wish.name)


func _grant_companion(wish_id: String, wish: Dictionary) -> void:
	if not "unlocked_companions" in GameManager.player_data:
		GameManager.player_data["unlocked_companions"] = []
	GameManager.player_data.unlocked_companions.append(wish_id)
	EventBus.emit_signal("ui_prompt", "Companion unlocked: %s!" % wish.name)

	# Special: Flying Nimbus also grants early flight
	if wish.get("can_fly", false):
		EventBus.emit_signal("ui_prompt", "You can now fly on the Flying Nimbus!")


func _grant_ability(wish_id: String, wish: Dictionary) -> void:
	GameManager.unlock_ability(wish_id)
	EventBus.emit_signal("ui_prompt", "Ability unlocked: %s!" % wish.name)

	# Special: Ki Flight grants flight without mount
	if wish_id == "ability_ki_flight":
		GameManager.unlock_ability("free_flight")


func _grant_mount(wish_id: String, wish: Dictionary) -> void:
	# This bypasses the level 100 requirement!
	if not "unlocked_mounts" in GameManager.player_data:
		GameManager.player_data["unlocked_mounts"] = []
	GameManager.player_data.unlocked_mounts.append(wish_id)
	EventBus.emit_signal("ui_prompt", "Mount unlocked: %s!" % wish.name)


func _scatter_dragon_balls() -> void:
	# Just like in DBZ - balls scatter across the world after a wish
	collected_balls.clear()
	shenron_available = false

	# Move to next cycle
	current_cycle += 1
	total_wishes_granted += 1

	emit_signal("dragon_balls_scattered")

	# Calculate when next Dragon Ball will be available
	var current_level: int = GameManager.player_data.get("level", 1)
	var next_test_level: int = ((current_level / 5) + 1) * 5  # Next multiple of 5

	EventBus.emit_signal("ui_prompt", "The Dragon Balls have scattered! Collect them again starting at Level %d!" % next_test_level)
	print("[DragonBall] Cycle %d complete. Total wishes: %d. Next ball at level %d" % [current_cycle, total_wishes_granted, next_test_level])


## Get current collection status
func get_collection_status() -> Dictionary:
	return {
		"collected": collected_balls.duplicate(),
		"total": 7,
		"can_summon": can_summon_shenron(),
		"wishes_made": wishes_made
	}


## For saving/loading
func get_save_data() -> Dictionary:
	return {
		"collected_balls": collected_balls,
		"granted_wishes": granted_wishes,
		"wishes_made": wishes_made,
		"shenron_available": shenron_available,
		"awaiting_test_completion": awaiting_test_completion,
		"current_test_results": current_test_results,
		"current_cycle": current_cycle,
		"total_wishes_granted": total_wishes_granted
	}


func load_save_data(data: Dictionary) -> void:
	collected_balls = data.get("collected_balls", [])
	granted_wishes = data.get("granted_wishes", [])
	wishes_made = data.get("wishes_made", 0)
	shenron_available = data.get("shenron_available", false)
	awaiting_test_completion = data.get("awaiting_test_completion", false)
	current_test_results = data.get("current_test_results", {})
	current_cycle = data.get("current_cycle", 0)
	total_wishes_granted = data.get("total_wishes_granted", 0)
