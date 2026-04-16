extends Node
## AchievementManager - Tracks and unlocks achievements/badges
## Autoload singleton

signal achievement_unlocked(achievement_id: String, achievement_data: Dictionary)

## All achievements in the game
var achievements := {
	# First steps
	"first_quest": {
		"name": "First Steps",
		"description": "Complete your first quest!",
		"icon": "🌟",
		"xp_reward": 50,
		"condition": "quests_completed >= 1",
	},
	"quest_10": {
		"name": "Quest Seeker",
		"description": "Complete 10 quests",
		"icon": "⚔️",
		"xp_reward": 100,
		"condition": "quests_completed >= 10",
	},
	"quest_50": {
		"name": "Quest Master",
		"description": "Complete 50 quests",
		"icon": "🏆",
		"xp_reward": 250,
		"condition": "quests_completed >= 50",
	},
	"quest_100": {
		"name": "Legend",
		"description": "Complete 100 quests!",
		"icon": "👑",
		"xp_reward": 500,
		"condition": "quests_completed >= 100",
	},

	# Streaks
	"streak_3": {
		"name": "Getting Started",
		"description": "3 day streak!",
		"icon": "🔥",
		"xp_reward": 75,
		"condition": "streak >= 3",
	},
	"streak_7": {
		"name": "Week Warrior",
		"description": "7 day streak!",
		"icon": "🔥",
		"xp_reward": 150,
		"condition": "streak >= 7",
	},
	"streak_30": {
		"name": "Monthly Champion",
		"description": "30 day streak!",
		"icon": "🌟",
		"xp_reward": 500,
		"condition": "streak >= 30",
	},

	# Dragon Balls
	"dragon_ball_1": {
		"name": "Dragon Seeker",
		"description": "Find your first Dragon Ball",
		"icon": "🔮",
		"xp_reward": 100,
		"condition": "dragon_balls >= 1",
	},
	"dragon_ball_7": {
		"name": "Dragon Master",
		"description": "Collect all 7 Dragon Balls!",
		"icon": "🐉",
		"xp_reward": 1000,
		"condition": "dragon_balls >= 7",
	},

	# Categories
	"category_literacy": {
		"name": "Bookworm",
		"description": "Complete 20 Literacy quests",
		"icon": "📚",
		"xp_reward": 150,
		"condition": "category_L >= 20",
	},
	"category_math": {
		"name": "Math Wizard",
		"description": "Complete 20 Math quests",
		"icon": "🔢",
		"xp_reward": 150,
		"condition": "category_M >= 20",
	},
	"category_physical": {
		"name": "Fitness Champion",
		"description": "Complete 20 Physical quests",
		"icon": "💪",
		"xp_reward": 150,
		"condition": "category_PF >= 20",
	},
	"category_creative": {
		"name": "Creative Genius",
		"description": "Complete 20 Art/Music quests",
		"icon": "🎨",
		"xp_reward": 150,
		"condition": "category_VA >= 10 and category_MP >= 10",
	},

	# Leveling
	"level_5": {
		"name": "Apprentice",
		"description": "Reach level 5",
		"icon": "⭐",
		"xp_reward": 100,
		"condition": "level >= 5",
	},
	"level_10": {
		"name": "Adventurer",
		"description": "Reach level 10",
		"icon": "⭐",
		"xp_reward": 200,
		"condition": "level >= 10",
	},
	"level_25": {
		"name": "Hero",
		"description": "Reach level 25",
		"icon": "🌟",
		"xp_reward": 500,
		"condition": "level >= 25",
	},
	"level_50": {
		"name": "Champion",
		"description": "Reach level 50",
		"icon": "🏅",
		"xp_reward": 1000,
		"condition": "level >= 50",
	},

	# Gold
	"gold_100": {
		"name": "Coin Collector",
		"description": "Earn 100 gold total",
		"icon": "🪙",
		"xp_reward": 50,
		"condition": "total_gold >= 100",
	},
	"gold_1000": {
		"name": "Treasure Hunter",
		"description": "Earn 1000 gold total",
		"icon": "💰",
		"xp_reward": 200,
		"condition": "total_gold >= 1000",
	},

	# Special
	"first_purchase": {
		"name": "Shopper",
		"description": "Buy your first item from the shop",
		"icon": "🛒",
		"xp_reward": 25,
		"condition": "purchases >= 1",
	},
	"daily_goal": {
		"name": "Daily Hero",
		"description": "Complete 15 quests in one day",
		"icon": "🎯",
		"xp_reward": 200,
		"condition": "daily_quests >= 15",
	},
}

## Player's unlocked achievements
var unlocked_achievements: Array[String] = []

## Tracking stats for conditions
var stats := {
	"quests_completed": 0,
	"streak": 0,
	"dragon_balls": 0,
	"level": 1,
	"total_gold": 0,
	"purchases": 0,
	"daily_quests": 0,
	"category_L": 0,
	"category_M": 0,
	"category_PF": 0,
	"category_VA": 0,
	"category_MP": 0,
}


func _ready() -> void:
	add_to_group("achievement_manager")

	# Connect to game events
	if QuestManager:
		QuestManager.quest_completed.connect(_on_quest_completed)

	if GameManager:
		GameManager.level_up.connect(_on_level_up)
		GameManager.gold_changed.connect(_on_gold_changed)

	if DragonBallSystem:
		DragonBallSystem.dragon_ball_collected.connect(_on_dragon_ball_collected)

	if ShopManager:
		ShopManager.item_purchased.connect(_on_item_purchased)


func _on_quest_completed(quest_id: String, rewards: Dictionary) -> void:
	stats.quests_completed += 1
	stats.daily_quests += 1

	# Track category
	var quest = QuestManager.get_quest(quest_id)
	if quest:
		var cat_key: String = "category_" + str(quest.category)
		if cat_key in stats:
			stats[cat_key] += 1

	_check_achievements()


func _on_level_up(new_level: int) -> void:
	stats.level = new_level
	_check_achievements()


func _on_gold_changed(new_amount: int) -> void:
	# Track total earned (not current)
	if new_amount > stats.total_gold:
		stats.total_gold = new_amount
	_check_achievements()


func _on_dragon_ball_collected(ball_number: int, total: int) -> void:
	stats.dragon_balls = total
	_check_achievements()


func _on_item_purchased(_item_id: String) -> void:
	stats.purchases += 1
	_check_achievements()


func set_streak(days: int) -> void:
	stats.streak = days
	_check_achievements()


func _check_achievements() -> void:
	"""Check all achievements and unlock any that are earned."""
	for achievement_id in achievements:
		if achievement_id in unlocked_achievements:
			continue  # Already unlocked

		var achievement = achievements[achievement_id]
		if _evaluate_condition(achievement.condition):
			_unlock_achievement(achievement_id)


func _evaluate_condition(condition: String) -> bool:
	"""Evaluate achievement condition string."""
	# Simple parser for conditions like "quests_completed >= 10"
	var expression := Expression.new()

	# Build variable dict
	var vars := stats.duplicate()

	var error := expression.parse(condition, vars.keys())
	if error != OK:
		push_error("[Achievements] Failed to parse: %s" % condition)
		return false

	var result = expression.execute(vars.values())
	if expression.has_execute_failed():
		return false

	return result == true


func _unlock_achievement(achievement_id: String) -> void:
	"""Unlock an achievement and show celebration."""
	if achievement_id in unlocked_achievements:
		return

	unlocked_achievements.append(achievement_id)
	var achievement = achievements[achievement_id]

	print("[Achievements] UNLOCKED: %s - %s" % [achievement.name, achievement.description])

	# Grant XP reward
	if GameManager and achievement.has("xp_reward"):
		GameManager.add_xp(achievement.xp_reward)

	# Play sound
	if AudioManager:
		AudioManager.play_sfx("quest_complete")

	# Emit signal for UI popup
	achievement_unlocked.emit(achievement_id, achievement)


## Get list of all achievements with unlock status
func get_all_achievements() -> Array:
	var result := []
	for id in achievements:
		var data = achievements[id].duplicate()
		data["id"] = id
		data["unlocked"] = id in unlocked_achievements
		result.append(data)
	return result


## Get count of unlocked achievements
func get_unlocked_count() -> int:
	return unlocked_achievements.size()


## Get total achievements
func get_total_count() -> int:
	return achievements.size()


## Save/Load
func get_save_data() -> Dictionary:
	return {
		"unlocked": unlocked_achievements,
		"stats": stats,
	}


func load_save_data(data: Dictionary) -> void:
	if "unlocked" in data:
		unlocked_achievements = data.unlocked
	if "stats" in data:
		for key in data.stats:
			if key in stats:
				stats[key] = data.stats[key]
