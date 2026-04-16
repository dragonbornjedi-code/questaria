extends CharacterBody3D
class_name NPCTimeKeeperTick

## Time Keeper Tick - Master of Schedules and Routines
## Category: TM (Time Management)
## Specialties: telling time, routines, schedules, punctuality

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal dialogue_ended()
signal routine_started(routine_name: String)
signal time_learned(hour: int, minute: int)

@export_group("NPC Settings")
@export var npc_name: String = "Time Keeper Tick"
@export var personality: String = "Precise, helpful, makes schedules fun"
@export var category: String = "TM"
@export var is_interactable: bool = true

@export_group("Daily Routines")
@export var morning_routine: Array[String] = [
	"Wake up and stretch",
	"Brush teeth",
	"Get dressed",
	"Eat breakfast",
	"Ready for the day!"
]

@export var evening_routine: Array[String] = [
	"Dinner time",
	"Bath or shower",
	"Put on pajamas",
	"Brush teeth",
	"Story time",
	"Lights out!"
]

@export_group("Time Lessons")
@export var clock_facts: Dictionary = {
	"hour_hand": "The short hand shows the HOUR!",
	"minute_hand": "The long hand shows the MINUTES!",
	"oclock": "When the long hand points to 12, it's exactly o'clock!",
	"half_past": "When the long hand points to 6, it's half past!"
}

@export_group("Dialogue")
@export var greeting_happy: String = "Tick tock! Perfect timing - you're right on schedule!"
@export var greeting_sad: String = "Don't worry about being late - every moment is a fresh start!"
@export var greeting_default: String = "Welcome! Time flies when you're having fun - let's learn together!"

var current_emotion: String = "neutral"
var player_nearby: bool = false
var is_talking: bool = false

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("interactable")
	add_to_group("time_npcs")
	_setup_interaction_area()
	print("[NPC] %s is ready!" % npc_name)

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
		"sad", "anxious":
			return greeting_sad
		_:
			return greeting_default

func get_current_time_formatted() -> String:
	var time := Time.get_time_dict_from_system()
	var hour: int = time.hour
	var minute: int = time.minute
	var period: String = "AM" if hour < 12 else "PM"
	if hour > 12:
		hour -= 12
	elif hour == 0:
		hour = 12
	return "%d:%02d %s" % [hour, minute, period]

func teach_time(hour: int, minute: int) -> String:
	time_learned.emit(hour, minute)
	if minute == 0:
		return "This is %d o'clock! The long hand points straight up!" % hour
	elif minute == 30:
		return "This is half past %d! The long hand points straight down!" % hour
	else:
		return "This is %d:%02d!" % [hour, minute]

func start_routine(routine_type: String) -> Array[String]:
	routine_started.emit(routine_type)
	match routine_type:
		"morning":
			return morning_routine
		"evening":
			return evening_routine
		_:
			return []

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
			"quest_id": "TM001",
			"name": "Morning Hero",
			"description": "Complete your morning routine on time!",
			"xp_reward": 30,
			"gold_reward": 20
		},
		{
			"quest_id": "TM002",
			"name": "Clock Reader",
			"description": "Tell the time 3 times today!",
			"xp_reward": 25,
			"gold_reward": 15
		}
	]
