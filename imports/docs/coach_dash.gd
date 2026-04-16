extends CharacterBody3D
class_name CoachDash

## Coach Dash - The Speed-Loving PE Teacher
## A fast blue hedgehog who teaches Physical Fitness (PF) quests
## Inspired by a certain speedy blue hero...

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal speed_challenge_started()

@export_group("NPC Info")
@export var npc_name: String = "Coach Dash"
@export var specialty: String = "Physical Fitness"
@export var category_code: String = "PF"
@export var catchphrase: String = "Gotta go fast... but safely!"

@export_group("Speed Stats")
@export var run_speed: float = 12.0
@export var idle_tap_speed: float = 3.0
@export var is_running: bool = false

@export_group("Quest Categories")
var teachable_skills: Array[String] = [
	"Running",
	"Jumping",
	"Stretching",
	"Sports basics",
	"Cardio exercises",
	"Speed training",
	"Agility drills",
	"Warm-ups"
]

var speed_quotes: Array[String] = [
	"Speed isn't just about going fast - it's about being ready!",
	"Every champion starts with a single step. Let's take that step!",
	"Warming up is the secret to going SUPER fast!",
	"You're faster than you think! Let's prove it!",
	"Exercise gives you POWER! Feel that energy!",
	"Running is freedom! Let's feel the wind!",
	"Stretch first, speed later - that's the pro way!",
	"Your body is amazing! Let's see what it can do!"
]

var current_quest: Dictionary = {}

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("teachers")
	add_to_group("physical_fitness")
	print("[NPC] Coach Dash ready to race!")

func get_greeting(player_emotion: String = "neutral") -> String:
	var greetings: Dictionary = {
		"happy": "Hey there, speedster! Ready to burn some energy?",
		"sad": "Hey champ, feeling slow today? Exercise always helps me feel better!",
		"anxious": "Take a deep breath! We'll start slow and easy, okay?",
		"frustrated": "Got some energy to burn? Let's channel it into something awesome!",
		"tired": "Feeling tired? A little movement can actually give you MORE energy!",
		"neutral": "Yo! Ready to get moving? Let's warm up those muscles!"
	}
	return greetings.get(player_emotion, greetings["neutral"])

func offer_quest(difficulty: int = 1) -> Dictionary:
	var quests: Array[Dictionary] = [
		{
			"id": "PF001",
			"name": "Jumping Jacks Challenge",
			"description": "Do 10 jumping jacks! I'll count with you!",
			"type": "physical",
			"xp": 15,
			"gold": 8,
			"difficulty": 1,
			"intro": "Jumping jacks are the BEST warm-up! Arms up, legs out, let's GO!"
		},
		{
			"id": "PF010",
			"name": "Run in Place Race",
			"description": "Run in place as fast as you can for 30 seconds!",
			"type": "physical",
			"xp": 20,
			"gold": 10,
			"difficulty": 1,
			"intro": "Show me your speed! Run like you're chasing your dreams!"
		},
		{
			"id": "PF020",
			"name": "Stretch and Reach",
			"description": "Follow along with 5 stretching exercises",
			"type": "physical",
			"xp": 15,
			"gold": 8,
			"difficulty": 1,
			"intro": "Stretching makes you FLEXIBLE! And flexible means FAST!"
		},
		{
			"id": "PF101",
			"name": "Speed Squats",
			"description": "Do 15 squats! Strong legs = fast running!",
			"type": "physical",
			"xp": 25,
			"gold": 12,
			"difficulty": 2,
			"intro": "Squats build POWER! Ready to feel strong?"
		},
		{
			"id": "PF110",
			"name": "Agility Course",
			"description": "Follow my obstacle course instructions!",
			"type": "physical",
			"xp": 30,
			"gold": 15,
			"difficulty": 2,
			"intro": "Agility is about quick changes! Left, right, jump, duck - let's go!"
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
	return speed_quotes[randi() % speed_quotes.size()]

func start_speed_challenge() -> void:
	speed_challenge_started.emit()
	print("[Coach Dash] Speed challenge initiated!")

func complete_quest_dialogue() -> String:
	var responses: Array[String] = [
		"WOOHOO! You're getting FASTER! I can feel it!",
		"Amazing work! Your speed is improving!",
		"That was AWESOME! High five! ✋",
		"You're a natural athlete! Keep it up!",
		"INCREDIBLE! You're almost as fast as me! Almost... 😉"
	]
	return responses[randi() % responses.size()]

func get_failure_response() -> String:
	var responses: Array[String] = [
		"No worries! Even I trip sometimes. Let's try again!",
		"Practice makes perfect! Rest up and we'll race again!",
		"Every stumble makes you stronger! You've got this!",
		"That's okay! Champions never give up - and neither do you!"
	]
	return responses[randi() % responses.size()]

func interact() -> void:
	dialogue_started.emit(npc_name)
	print("[Coach Dash] Ready to race, little hero?")

func get_teaching_style() -> String:
	return "energetic_encouraging"

func _physics_process(delta: float) -> void:
	if is_running:
		# Idle animation - tapping foot impatiently
		pass
