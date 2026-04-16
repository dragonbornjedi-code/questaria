extends Resource
class_name Quest
## Quest data resource - defines a single quest
## Matches the 20-category system from QUEST_CATEGORY_MASTER.md
## Integrated with Home Assistant for smart home verification

@export_group("Identity")
@export var quest_id := ""  # Format: XX### (e.g., L001, M105)
@export var quest_name := ""
@export var description := ""

@export_group("Category")
@export_enum("L", "M", "S", "T", "H", "LC", "PF", "YM", "GM", "FM", "ER", "SS", "SC", "MM", "HS", "SA", "MR", "TM", "VA", "MP")
var category := "L"
@export var topic := ""  # Sub-topic within category (e.g., "Addition", "Phonics")
@export var difficulty := 1  # 1-6 based on quest ID range

@export_group("Rewards")
@export var base_xp := 10
@export var base_gold := 5
@export var bonus_rewards: Array = []  # Item IDs

@export_group("Requirements")
@export var prerequisites: Array = []  # Quest IDs
@export var min_level := 1
@export var age_range := "4-6"

@export_group("Objectives")
@export var objectives: Array[Dictionary] = []
# Format: {"type": "count/timer/choice", "target": 5, "description": "..."}

@export_group("Quest Giver")
@export var npc_id := ""
@export var start_dialogue := ""
@export var complete_dialogue := ""

@export_group("Smart Home Integration")
@export_enum("none", "motion", "timer", "camera", "audio", "hardware", "parent")
var verification_method := "none"
@export var ha_sensor := ""  # e.g., "sensor.bathroom_motion", "sensor.bedroom_motion"
@export var verification_timeout := 120  # Seconds to complete before warning
@export var requires_hardware: Array[String] = []  # ["webcam", "microphone", "wii", "motion_sensor"]
@export var scheduled_time := ""  # Format: "HH:MM" for routine quests (empty = anytime)
@export var is_routine_quest := false  # Part of morning/evening routine?
@export var lockout_on_skip := false  # Lock devices if skipped?


## Check if player can start this quest
func can_start(player_level: int, completed_quests: Array) -> bool:
	# Check level
	if player_level < min_level:
		return false

	# Check prerequisites
	for prereq in prerequisites:
		if not prereq in completed_quests:
			return false

	return true


## Get category full name
func get_category_name() -> String:
	var names := {
		"L": "Literacy",
		"M": "Mathematics",
		"S": "Science",
		"T": "Technology",
		"H": "History & Culture",
		"LC": "Language & Communication",
		"PF": "Physical Fitness",
		"YM": "Yoga & Mindfulness",
		"GM": "Gross Motor Skills",
		"FM": "Fine Motor Skills",
		"ER": "Emotional Regulation",
		"SS": "Social Skills",
		"SC": "Self-Care & Hygiene",
		"MM": "Meditation & Mindfulness",
		"HS": "Household Skills",
		"SA": "Safety & Awareness",
		"MR": "Money & Responsibility",
		"TM": "Time Management",
		"VA": "Visual Arts",
		"MP": "Music & Performing Arts"
	}
	return names.get(category, "Unknown")


## Calculate final XP with Chaos Orb modifier
func get_final_xp(chaos_modifier: float = 1.0) -> int:
	return int(base_xp * chaos_modifier)


## Calculate final gold with Chaos Orb modifier
func get_final_gold(chaos_modifier: float = 1.0) -> int:
	return int(base_gold * chaos_modifier)
