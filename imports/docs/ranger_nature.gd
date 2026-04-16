extends CharacterBody3D
class_name NPCRangerNature

## Ranger Nature - Guardian of the Wild
## Category: S (Science - Nature)
## Specialties: animals, plants, weather, nature exploration

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal dialogue_ended()
signal animal_discovered(animal_name: String)
signal weather_explained(weather_type: String)

@export_group("NPC Settings")
@export var npc_name: String = "Ranger Nature"
@export var personality: String = "Adventurous, knowledgeable, loves all creatures"
@export var category: String = "S"
@export var is_interactable: bool = true

@export_group("Animal Encyclopedia")
@export var animals: Dictionary = {
	"forest": ["deer", "owl", "rabbit", "fox", "squirrel"],
	"water": ["fish", "frog", "duck", "turtle", "beaver"],
	"sky": ["eagle", "butterfly", "hummingbird", "hawk"],
	"underground": ["mole", "worm", "ant", "beetle"]
}

@export_group("Weather Facts")
@export var weather_facts: Dictionary = {
	"sunny": "The sun gives us light and helps plants grow!",
	"rainy": "Rain fills rivers and helps flowers bloom!",
	"snowy": "Snow is frozen water falling from clouds!",
	"windy": "Wind is air moving around the Earth!",
	"cloudy": "Clouds are made of tiny water droplets!"
}

@export_group("Dialogue")
@export var greeting_happy: String = "Hello, fellow nature explorer! The forest is alive with wonders today!"
@export var greeting_sad: String = "Even the mightiest oak started as a tiny seed. What's troubling you, friend?"
@export var greeting_default: String = "Welcome to the wild! Ready to discover nature's secrets?"

var current_emotion: String = "neutral"
var player_nearby: bool = false
var is_talking: bool = false
var animals_discovered: Array[String] = []

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("interactable")
	add_to_group("nature_npcs")
	_setup_interaction_area()
	print("[NPC] %s is ready to explore!" % npc_name)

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
		"happy", "excited", "curious":
			return greeting_happy
		"sad", "anxious":
			return greeting_sad
		_:
			return greeting_default

func discover_animal(habitat: String) -> String:
	if habitat in animals:
		var habitat_animals: Array = animals[habitat]
		var animal: String = habitat_animals[randi() % habitat_animals.size()]
		if animal not in animals_discovered:
			animals_discovered.append(animal)
			animal_discovered.emit(animal)
		return animal
	return ""

func explain_weather(weather_type: String) -> String:
	if weather_type in weather_facts:
		weather_explained.emit(weather_type)
		return weather_facts[weather_type]
	return "That's an interesting weather pattern!"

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
			"quest_id": "S001",
			"name": "Animal Spotter",
			"description": "Find and identify 5 different animals!",
			"xp_reward": 35,
			"gold_reward": 20
		},
		{
			"quest_id": "S002",
			"name": "Weather Watcher",
			"description": "Observe and describe today's weather!",
			"xp_reward": 20,
			"gold_reward": 10
		}
	]
