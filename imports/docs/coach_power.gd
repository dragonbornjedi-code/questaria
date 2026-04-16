extends CharacterBody3D
class_name CoachPower

## Coach Power - The Strength Training Master
## A powerful red echidna who teaches muscle-building & strength quests
## Inspired by Knuckles - all about power and determination!

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal strength_challenge_started()

@export_group("NPC Info")
@export var npc_name: String = "Coach Power"
@export var specialty: String = "Strength Training"
@export var category_code: String = "PF"
@export var subcategory: String = "strength"
@export var catchphrase: String = "Strength comes from within!"

@export_group("Strength Stats")
@export var power_level: int = 100
@export var is_flexing: bool = false

@export_group("Quest Categories")
var teachable_skills: Array[String] = [
	"Push-ups",
	"Squats",
	"Planks",
	"Muscle building",
	"Core strength",
	"Upper body",
	"Lower body",
	"Endurance"
]

var power_quotes: Array[String] = [
	"Real strength isn't just muscles - it's never giving up!",
	"Every push-up makes you STRONGER! Feel that power!",
	"You're tougher than you think! Let's prove it!",
	"Strength training builds more than muscles - it builds CHARACTER!",
	"Don't just be fast - be POWERFUL!",
	"Your body is YOUR treasure! Protect it by making it strong!",
	"Champions are made one rep at a time!",
	"Feel the burn? That's your body getting STRONGER!"
]

var current_quest: Dictionary = {}

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("teachers")
	add_to_group("physical_fitness")
	add_to_group("strength_training")
	print("[NPC] Coach Power ready to build strength!")

func get_greeting(player_emotion: String = "neutral") -> String:
	var greetings: Dictionary = {
		"happy": "Hey champ! Ready to get POWERFUL today?",
		"sad": "Feeling down? Nothing builds confidence like getting STRONG!",
		"anxious": "Take a deep breath. We'll start slow - strength takes time.",
		"frustrated": "Got some frustration? Let's PUNCH it out! (Safely, of course)",
		"tired": "Rest is important for muscles! But a little stretch won't hurt.",
		"neutral": "Yo! Ready to build some serious strength? Let's DO this!"
	}
	return greetings.get(player_emotion, greetings["neutral"])

func offer_quest(difficulty: int = 1) -> Dictionary:
	var quests: Array[Dictionary] = [
		{
			"id": "PF030",
			"name": "Power Push-ups",
			"description": "Do 5 push-ups! I'll count with you!",
			"type": "strength",
			"xp": 20,
			"gold": 10,
			"difficulty": 1,
			"intro": "Push-ups build ARM POWER! Down, up, down, up - you got this!"
		},
		{
			"id": "PF031",
			"name": "Super Squats",
			"description": "Do 10 squats! Strong legs, strong hero!",
			"type": "strength",
			"xp": 20,
			"gold": 10,
			"difficulty": 1,
			"intro": "Squats make your legs SUPER strong! Ready? Down... and UP!"
		},
		{
			"id": "PF032",
			"name": "Plank Power",
			"description": "Hold a plank for 20 seconds!",
			"type": "strength",
			"xp": 25,
			"gold": 12,
			"difficulty": 2,
			"intro": "Planks build your CORE - that's your center of power!"
		},
		{
			"id": "PF130",
			"name": "Mountain Climbers",
			"description": "Do 15 mountain climbers!",
			"type": "strength",
			"xp": 30,
			"gold": 15,
			"difficulty": 2,
			"intro": "Mountain climbers work EVERYTHING! Climb that invisible mountain!"
		},
		{
			"id": "PF131",
			"name": "Wall Sit Challenge",
			"description": "Hold a wall sit for 30 seconds!",
			"type": "strength",
			"xp": 35,
			"gold": 18,
			"difficulty": 3,
			"intro": "Wall sits are TOUGH! But you're TOUGHER!"
		},
		{
			"id": "PF230",
			"name": "Power Circuit",
			"description": "Complete a mini circuit: 5 push-ups, 10 squats, 15 sec plank!",
			"type": "strength",
			"xp": 50,
			"gold": 25,
			"difficulty": 3,
			"intro": "This is the POWER CIRCUIT! Three exercises, one powerful you!"
		}
	]

	var available: Array[Dictionary] = []
	for quest in quests:
		if quest["difficulty"] <= difficulty:
			available.append(quest)

	if available.is_empty():
		return quests[0]

	current_quest = available[randi() % available.size()]
	quest_offered.emit(current_quest)
	return current_quest

func get_encouragement() -> String:
	return power_quotes[randi() % power_quotes.size()]

func start_strength_challenge() -> void:
	strength_challenge_started.emit()
	print("[Coach Power] Strength challenge initiated!")

func complete_quest_dialogue() -> String:
	var responses: Array[String] = [
		"YEAH! I can SEE those muscles growing! Amazing work!",
		"That's what I'm talking about! POWERFUL!",
		"You crushed it! High five! ✊",
		"Now THAT'S strength! I'm proud of you!",
		"INCREDIBLE! You're getting stronger every day!"
	]
	return responses[randi() % responses.size()]

func get_failure_response() -> String:
	var responses: Array[String] = [
		"That's okay! Even I didn't start this strong. Keep trying!",
		"Strength takes TIME. Rest up and we'll try again!",
		"Every attempt makes you stronger! You've got this!",
		"Don't give up! Champions never quit - and neither do you!"
	]
	return responses[randi() % responses.size()]

func interact() -> void:
	dialogue_started.emit(npc_name)
	print("[Coach Power] Let's build some POWER, little hero!")

func get_teaching_style() -> String:
	return "intense_motivating"

func get_quest_type() -> String:
	return "strength"

func _physics_process(_delta: float) -> void:
	if is_flexing:
		# Flexing animation
		pass
