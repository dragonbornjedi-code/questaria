extends CharacterBody3D
class_name NPCSafetySam

## Safety Sam - Protector and Safety Teacher
## Category: SA (Safety & Awareness)
## Specialties: safety rules, emergency procedures, stranger awareness

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal dialogue_ended()
signal safety_rule_learned(rule: String)

@export_group("NPC Settings")
@export var npc_name: String = "Safety Sam"
@export var personality: String = "Protective, calm, reassuring, clear communicator"
@export var category: String = "SA"
@export var is_interactable: bool = true

@export_group("Safety Rules")
@export var home_safety: Array[String] = [
	"Never touch the stove without an adult",
	"Keep toys off the stairs",
	"Don't run with scissors",
	"Always tell an adult where you're going"
]

@export var street_safety: Array[String] = [
	"Look both ways before crossing",
	"Hold an adult's hand near roads",
	"Stay on the sidewalk",
	"Wait for the walk signal"
]

@export var stranger_safety: Array[String] = [
	"Never go with strangers",
	"It's okay to say NO to adults if something feels wrong",
	"Tell a trusted adult if someone makes you uncomfortable",
	"Know your parents' phone numbers"
]

@export var emergency_info: Dictionary = {
	"fire": "Stop, Drop, and Roll! Get out and stay out!",
	"lost": "Stay where you are. Find a mom with kids or a police officer.",
	"emergency_number": "911 is for emergencies only"
}

@export_group("Dialogue")
@export var greeting_happy: String = "Great to see you safe and sound! Ready to learn how to stay safe?"
@export var greeting_sad: String = "Remember, you're never alone. I'm here to help keep you safe."
@export var greeting_default: String = "Hello, young hero! Safety first, adventure second!"

var current_emotion: String = "neutral"
var player_nearby: bool = false
var is_talking: bool = false
var rules_learned: Array[String] = []

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("interactable")
	add_to_group("safety_npcs")
	_setup_interaction_area()
	print("[NPC] %s is ready to protect!" % npc_name)

func _setup_interaction_area() -> void:
	var interaction_area := Area3D.new()
	interaction_area.name = "InteractionArea"
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 2.5
	collision.shape = shape
	interaction_area.add_child(collision)
	add_child(interaction_area)
	interaction_area.body_entered.connect(_on_player_entered)
	interaction_area.body_exited.connect(_on_player_exited)

func _on_player_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = true

func _on_player_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = false

func interact(player_emotion: String = "neutral") -> void:
	if not is_interactable or is_talking:
		return
	current_emotion = player_emotion
	start_dialogue()

func start_dialogue() -> void:
	is_talking = true
	dialogue_started.emit(npc_name)
	_display_dialogue(_get_greeting_for_emotion(current_emotion))

func _get_greeting_for_emotion(emotion: String) -> String:
	match emotion:
		"happy", "excited":
			return greeting_happy
		"sad", "anxious", "scared":
			return greeting_sad
		_:
			return greeting_default

func teach_safety_rule(category_type: String) -> String:
	var rules: Array[String] = []
	match category_type:
		"home":
			rules = home_safety
		"street":
			rules = street_safety
		"stranger":
			rules = stranger_safety
		_:
			rules = home_safety

	var rule: String = rules[randi() % rules.size()]
	if rule not in rules_learned:
		rules_learned.append(rule)
		safety_rule_learned.emit(rule)
	return rule

func get_emergency_info(emergency_type: String) -> String:
	if emergency_type in emergency_info:
		return emergency_info[emergency_type]
	return "Stay calm and find a trusted adult!"

func _display_dialogue(text: String) -> void:
	print("[%s] %s" % [npc_name, text])

func offer_quest(quest_data: Dictionary) -> void:
	quest_data["offered_by"] = npc_name
	quest_offered.emit(quest_data)

func end_dialogue() -> void:
	is_talking = false
	dialogue_ended.emit()

func get_available_quests() -> Array[Dictionary]:
	return [
		{
			"quest_id": "SA001",
			"name": "Safety Star",
			"description": "Learn 5 safety rules!",
			"xp_reward": 30,
			"gold_reward": 20
		},
		{
			"quest_id": "SA002",
			"name": "Emergency Expert",
			"description": "Practice what to do in an emergency!",
			"xp_reward": 35,
			"gold_reward": 25
		}
	]
