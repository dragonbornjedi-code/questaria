extends CharacterBody3D
class_name SpidermanChristmas

## Spider-Man Christmas Edition - Seasonal Holiday NPC
## A friendly neighborhood Spider-Man spreading holiday cheer!
## Available during December/Holiday season

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal web_swing_started()

@export_group("NPC Info")
@export var npc_name: String = "Holiday Spider-Man"
@export var specialty: String = "Holiday Cheer & Agility"
@export var category_code: String = "SS"  # Social Skills + Physical
@export var catchphrase: String = "With great power comes great holiday responsibility!"

@export_group("Seasonal Settings")
@export var active_months: Array[int] = [12, 1]  # December and January
@export var model_path: String = "res://assets/models/generated/seasonal/spiderman_christmas.glb"

@export_group("Spider Stats")
@export var web_swing_speed: float = 15.0
@export var is_swinging: bool = false

var holiday_quotes: Array[String] = [
	"Hey there, little hero! Ready to spread some holiday cheer?",
	"Even Spider-Man takes time to celebrate with family!",
	"The best gift you can give is kindness - no webs required!",
	"Ho ho ho... wait, that's the other guy. Thwip thwip!",
	"My spider-sense is tingling... with holiday spirit!",
	"Remember - heroes help others, especially during the holidays!",
	"Being kind is a superpower EVERYONE has!",
	"Let's swing into some holiday fun!"
]

var current_quest: Dictionary = {}

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("seasonal")
	add_to_group("holiday")

	# Check if we should be active
	var current_month: int = Time.get_date_dict_from_system()["month"]
	if current_month not in active_months:
		visible = false
		set_process(false)
		print("[Seasonal] Spider-Man Christmas hibernating until December!")
	else:
		print("[Seasonal] Spider-Man Christmas is HERE! Happy Holidays!")

func is_in_season() -> bool:
	var current_month: int = Time.get_date_dict_from_system()["month"]
	return current_month in active_months

func get_greeting(player_emotion: String = "neutral") -> String:
	var greetings: Dictionary = {
		"happy": "Hey web-head! You're looking AMAZING today! Ready for holiday fun?",
		"sad": "Aww, feeling down? Even I get sad sometimes. But friends help! I'm here for you!",
		"anxious": "Take a breath, little hero. Spider-sense says everything's gonna be okay!",
		"frustrated": "Whoa, tough day? Let's channel that energy into something HEROIC!",
		"tired": "Even superheroes need rest! But a little holiday cheer might perk you up!",
		"neutral": "Hey there, friendly neighborhood kid! Ready for some holiday adventures?"
	}
	return greetings.get(player_emotion, greetings["neutral"])

func offer_quest(difficulty: int = 1) -> Dictionary:
	var quests: Array[Dictionary] = [
		{
			"id": "HOLIDAY001",
			"name": "Kindness Web",
			"description": "Do 3 kind things for family members today!",
			"type": "social",
			"xp": 30,
			"gold": 20,
			"difficulty": 1,
			"intro": "A hero's greatest power is KINDNESS! Let's spread some!"
		},
		{
			"id": "HOLIDAY002",
			"name": "Holiday Helper",
			"description": "Help wrap a present or decorate something!",
			"type": "household",
			"xp": 25,
			"gold": 15,
			"difficulty": 1,
			"intro": "Even Spidey helps Aunt May with holiday prep! Your turn!"
		},
		{
			"id": "HOLIDAY003",
			"name": "Spider Stretch",
			"description": "Do 5 spider-like stretches! Reach high, crouch low!",
			"type": "physical",
			"xp": 20,
			"gold": 10,
			"difficulty": 1,
			"intro": "Gotta stay flexible to swing through the city! Stretch it out!"
		},
		{
			"id": "HOLIDAY004",
			"name": "Gratitude Journal",
			"description": "Tell someone 3 things you're grateful for!",
			"type": "emotional",
			"xp": 35,
			"gold": 20,
			"difficulty": 2,
			"intro": "Being grateful is a SUPERPOWER! What are you thankful for?"
		},
		{
			"id": "HOLIDAY005",
			"name": "Hero Card",
			"description": "Make a holiday card for someone you love!",
			"type": "creative",
			"xp": 40,
			"gold": 25,
			"difficulty": 2,
			"intro": "Even I send cards to MJ and Aunt May! Let's make one!"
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
	return holiday_quotes[randi() % holiday_quotes.size()]

func complete_quest_dialogue() -> String:
	var responses: Array[String] = [
		"AMAZING! You're a TRUE hero! *shoots web celebration*",
		"That was SPECTACULAR! High-five! ✋🕸️",
		"Aunt May would be SO proud of you!",
		"Now THAT'S what I call friendly neighborhood heroics!",
		"WOW! You've got the heart of a real superhero!"
	]
	return responses[randi() % responses.size()]

func get_failure_response() -> String:
	var responses: Array[String] = [
		"Hey, even I mess up sometimes! That's how we learn!",
		"No worries, web-head! Heroes never give up!",
		"Remember - it's not about being perfect, it's about trying!",
		"Even Spider-Man fell off buildings at first. Keep swinging!"
	]
	return responses[randi() % responses.size()]

func interact() -> void:
	dialogue_started.emit(npc_name)
	print("[Spider-Man] Thwip thwip! Let's be heroes together!")

func start_web_swing() -> void:
	web_swing_started.emit()
	is_swinging = true
	print("[Spider-Man] THWIP! Here we go!")

func get_teaching_style() -> String:
	return "friendly_heroic"

func _physics_process(delta: float) -> void:
	if is_swinging:
		# Web swinging animation
		position.y = 2.0 + sin(Time.get_ticks_msec() * 0.005) * 1.0
