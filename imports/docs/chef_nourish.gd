extends CharacterBody3D
class_name NPCChefNourish

## Chef Nourish - Master of Healthy Eating
## Category: SC (Self-Care & Hygiene)
## Specialties: nutrition, healthy eating, cooking

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal dialogue_ended()
signal recipe_shared(recipe_name: String)

@export_group("NPC Settings")
@export var npc_name: String = "Chef Nourish"
@export var personality: String = "Warm, nurturing, passionate about healthy food"
@export var category: String = "SC"
@export var is_interactable: bool = true

@export_group("Recipes")
@export var healthy_recipes: Array[String] = [
	"Rainbow Fruit Salad",
	"Veggie Power Soup",
	"Energy Smoothie",
	"Whole Grain Hero Sandwich"
]

@export_group("Dialogue")
@export var greeting_happy: String = "Welcome to my kitchen! You look energized - have you been eating your veggies?"
@export var greeting_sad: String = "Oh dear, you look a bit tired. Let me make you something nutritious!"
@export var greeting_default: String = "Hello, young chef! Ready to learn about healthy eating?"

@export_group("Food Groups")
@export var food_groups: Dictionary = {
	"fruits": ["apples", "bananas", "berries", "oranges"],
	"vegetables": ["carrots", "broccoli", "spinach", "peppers"],
	"proteins": ["eggs", "beans", "fish", "chicken"],
	"grains": ["bread", "rice", "oats", "pasta"],
	"dairy": ["milk", "cheese", "yogurt"]
}

var current_emotion: String = "neutral"
var player_nearby: bool = false
var is_talking: bool = false

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("interactable")
	add_to_group("food_npcs")
	_setup_interaction_area()
	print("[NPC] %s is ready to cook!" % npc_name)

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
	var greeting := _get_greeting_for_emotion(current_emotion)
	_display_dialogue(greeting)

func _get_greeting_for_emotion(emotion: String) -> String:
	match emotion:
		"happy", "excited":
			return greeting_happy
		"sad", "anxious", "tired":
			return greeting_sad
		_:
			return greeting_default

func share_recipe() -> String:
	var recipe: String = healthy_recipes[randi() % healthy_recipes.size()]
	recipe_shared.emit(recipe)
	return recipe

func teach_food_group(group: String) -> Array:
	if group in food_groups:
		return food_groups[group]
	return []

func _display_dialogue(text: String) -> void:
	print("[%s] %s" % [npc_name, text])

func offer_quest(quest_data: Dictionary) -> void:
	quest_data["offered_by"] = npc_name
	quest_data["category"] = category
	quest_offered.emit(quest_data)

func end_dialogue() -> void:
	is_talking = false
	dialogue_ended.emit()

func get_available_quests() -> Array[Dictionary]:
	return [
		{
			"quest_id": "SC001",
			"name": "Rainbow Plate Challenge",
			"description": "Eat foods from 5 different colors today!",
			"xp_reward": 25,
			"gold_reward": 15
		},
		{
			"quest_id": "SC002",
			"name": "Veggie Victory",
			"description": "Try a new vegetable you've never eaten before!",
			"xp_reward": 30,
			"gold_reward": 20
		}
	]
