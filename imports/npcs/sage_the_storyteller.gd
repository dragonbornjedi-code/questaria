extends CharacterBody3D
class_name NPCSageStoryteller

## Sage the Storyteller - Master of Tales and History
## Category: H (History & Culture)
## Specialties: stories, history, traditions, cultures

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal dialogue_ended()
signal story_told(story_id: String)

@export_group("NPC Settings")
@export var npc_name: String = "Sage the Storyteller"
@export var personality: String = "Wise, dramatic, loves sharing ancient tales"
@export var category: String = "H"
@export var is_interactable: bool = true

@export_group("Stories")
@export var stories: Array[String] = [
	"The Dragon's First Flight",
	"How the Stars Got Their Names",
	"The Brave Little Knight",
	"The Rainbow Bridge Legend"
]

@export_group("Dialogue")
@export var greeting_happy: String = "Ah, a bright-eyed adventurer! Come, sit by my fire and hear a tale!"
@export var greeting_sad: String = "I see clouds in your eyes, young one. Perhaps a story will lift your spirits?"
@export var greeting_default: String = "Welcome, seeker of wisdom. What tale shall I share today?"

var current_emotion: String = "neutral"
var player_nearby: bool = false
var is_talking: bool = false
var stories_told: Array[String] = []

@onready var animation_player: AnimationPlayer = $AnimationPlayer if has_node("AnimationPlayer") else null
@onready var campfire_particles: GPUParticles3D = $CampfireParticles if has_node("CampfireParticles") else null

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("interactable")
	add_to_group("storytellers")
	_setup_interaction_area()
	print("[NPC] %s is ready to share tales!" % npc_name)

func _setup_interaction_area() -> void:
	var interaction_area := Area3D.new()
	interaction_area.name = "InteractionArea"
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 3.0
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
		"sad", "anxious":
			return greeting_sad
		_:
			return greeting_default

func tell_story(story_index: int = -1) -> String:
	var index := story_index if story_index >= 0 else randi() % stories.size()
	var story: String = stories[index]
	stories_told.append(story)
	story_told.emit(story)
	return story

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
			"quest_id": "H001",
			"name": "Story Collector",
			"description": "Listen to 3 different stories from Sage",
			"xp_reward": 30,
			"gold_reward": 20
		}
	]
