extends CharacterBody3D
class_name CoachFlight

## Coach Flight - The Gymnastics & Aerobics Instructor
## A clever two-tailed fox who teaches flexibility, balance, and aerobics
## Inspired by Tails - smart, inventive, and always supportive!

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal aerobics_started()

@export_group("NPC Info")
@export var npc_name: String = "Coach Flight"
@export var specialty: String = "Gymnastics & Aerobics"
@export var category_code: String = "PF"
@export var subcategory: String = "gymnastics"
@export var catchphrase: String = "Believe in yourself and you can fly!"

@export_group("Flight Stats")
@export var hover_height: float = 0.5
@export var is_hovering: bool = true
@export var tail_spin_speed: float = 5.0

@export_group("Quest Categories")
var teachable_skills: Array[String] = [
	"Stretching",
	"Balance",
	"Flexibility",
	"Aerobics",
	"Dance moves",
	"Coordination",
	"Tumbling basics",
	"Breathing exercises"
]

var flight_quotes: Array[String] = [
	"Flexibility helps you do ANYTHING! Stretch it out!",
	"Balance is the key to everything - life AND gymnastics!",
	"Your body can do amazing things when you believe!",
	"Aerobics makes your heart strong and happy!",
	"Dancing is just gymnastics with music! Let's groove!",
	"Breathe in... breathe out... feel that calm energy!",
	"Even I had to practice to spin my tails! Keep trying!",
	"Small steps lead to big achievements!"
]

var current_quest: Dictionary = {}

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("teachers")
	add_to_group("physical_fitness")
	add_to_group("gymnastics")
	print("[NPC] Coach Flight ready to teach gymnastics!")

func get_greeting(player_emotion: String = "neutral") -> String:
	var greetings: Dictionary = {
		"happy": "Hey friend! Your energy is GREAT! Ready to stretch and move?",
		"sad": "Aww, feeling blue? Movement and stretching always cheer me up!",
		"anxious": "Take it easy! We'll do calming stretches and breathing.",
		"frustrated": "Deep breaths! Let's channel that energy into something fun!",
		"tired": "Gentle stretches are perfect when you're tired! They help you feel better!",
		"neutral": "Hi there! Ready for some fun gymnastics? Let's get flexible!"
	}
	return greetings.get(player_emotion, greetings["neutral"])

func offer_quest(difficulty: int = 1) -> Dictionary:
	var quests: Array[Dictionary] = [
		{
			"id": "PF040",
			"name": "Toe Touch Stretch",
			"description": "Try to touch your toes! Stretch slowly and gently.",
			"type": "flexibility",
			"xp": 15,
			"gold": 8,
			"difficulty": 1,
			"intro": "Toe touches help you become SUPER flexible! Reach down slowly..."
		},
		{
			"id": "PF041",
			"name": "Butterfly Stretch",
			"description": "Sit like a butterfly and gently flap your wings!",
			"type": "flexibility",
			"xp": 15,
			"gold": 8,
			"difficulty": 1,
			"intro": "Put your feet together and pretend you're a butterfly! Flap flap!"
		},
		{
			"id": "PF042",
			"name": "Flamingo Balance",
			"description": "Stand on one foot for 15 seconds! Like a flamingo!",
			"type": "balance",
			"xp": 20,
			"gold": 10,
			"difficulty": 1,
			"intro": "Flamingos are AMAZING balancers! Can you be a flamingo?"
		},
		{
			"id": "PF140",
			"name": "Dance Freeze",
			"description": "Dance when music plays, freeze when it stops!",
			"type": "aerobics",
			"xp": 25,
			"gold": 12,
			"difficulty": 2,
			"intro": "This is SO fun! Dance, dance, dance... FREEZE!"
		},
		{
			"id": "PF141",
			"name": "Star Jumps",
			"description": "Do 10 star jumps! Spread out like a star in the sky!",
			"type": "aerobics",
			"xp": 25,
			"gold": 12,
			"difficulty": 2,
			"intro": "Star jumps are like jumping jacks but MORE sparkly! Be a STAR!"
		},
		{
			"id": "PF142",
			"name": "Cat-Cow Stretch",
			"description": "Do the cat-cow yoga stretch 5 times!",
			"type": "flexibility",
			"xp": 20,
			"gold": 10,
			"difficulty": 2,
			"intro": "Arch like a cat... dip like a cow... this feels SO good!"
		},
		{
			"id": "PF240",
			"name": "Airplane Balance",
			"description": "Balance on one foot with arms out like an airplane for 20 seconds!",
			"type": "balance",
			"xp": 30,
			"gold": 15,
			"difficulty": 3,
			"intro": "Pretend you're flying! Arms out, one leg back... WHOOOOSH!"
		},
		{
			"id": "PF241",
			"name": "Aerobics Routine",
			"description": "Follow along with a 2-minute dance aerobics routine!",
			"type": "aerobics",
			"xp": 40,
			"gold": 20,
			"difficulty": 3,
			"intro": "Time to MOVE! Follow my moves and let's get that heart pumping!"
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
	return flight_quotes[randi() % flight_quotes.size()]

func start_aerobics() -> void:
	aerobics_started.emit()
	print("[Coach Flight] Aerobics session starting!")

func complete_quest_dialogue() -> String:
	var responses: Array[String] = [
		"WOW! Your form was AMAZING! Great job!",
		"You're getting so flexible! I'm impressed!",
		"Perfect balance! You're a natural!",
		"That was BEAUTIFUL! High five! ✋",
		"You're flying high today! Fantastic work!"
	]
	return responses[randi() % responses.size()]

func get_failure_response() -> String:
	var responses: Array[String] = [
		"That's okay! Flexibility takes practice. Keep stretching!",
		"Balance is tricky! Even I wobble sometimes. Try again!",
		"Great effort! Every stretch makes you more flexible!",
		"Don't worry! Learning takes time. You're doing great!"
	]
	return responses[randi() % responses.size()]

func interact() -> void:
	dialogue_started.emit(npc_name)
	print("[Coach Flight] Let's stretch and fly, friend!")

func get_teaching_style() -> String:
	return "gentle_supportive"

func get_quest_type() -> String:
	return "gymnastics"

func _physics_process(delta: float) -> void:
	if is_hovering:
		# Gentle hover animation with tail spin
		position.y = hover_height + sin(Time.get_ticks_msec() * 0.003) * 0.1
