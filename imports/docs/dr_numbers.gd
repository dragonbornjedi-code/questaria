extends CharacterBody3D
class_name NPCDrNumbers

## Dr. Numbers - The Numberblocks-Inspired Math Wizard
## Category: M (Mathematics)
## Specialties: counting, addition, patterns, shapes
## Easter Egg: Numberblocks fusion reference!

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal dialogue_ended()
signal math_problem_solved(problem: String, answer: int)
signal numberblocks_easter_egg()

@export_group("NPC Settings")
@export var npc_name: String = "Dr. Numbers"
@export var personality: String = "Enthusiastic, playful, makes math magical"
@export var category: String = "M"
@export var is_interactable: bool = true

@export_group("Math Problems")
@export var counting_range: Vector2i = Vector2i(1, 20)
@export var addition_max: int = 10
@export var shapes: Array[String] = ["circle", "square", "triangle", "rectangle", "star", "heart"]

@export_group("Numberblocks References")
@export var numberblock_facts: Dictionary = {
	1: "One is a single red block - always ready to start!",
	2: "Two is orange and loves to pair up!",
	3: "Three is yellow and makes triangles!",
	4: "Four is green and makes perfect squares!",
	5: "Five is teal and the star of the show!",
	10: "Ten is the ultimate team player!"
}

@export_group("Dialogue")
@export var greeting_happy: String = "1, 2, 3... YOU'RE HERE! Let's count our way to adventure!"
@export var greeting_sad: String = "Numbers can be tricky, but together we'll figure them out!"
@export var greeting_default: String = "Welcome to the Number Zone! Ready to play with math?"

var current_emotion: String = "neutral"
var player_nearby: bool = false
var is_talking: bool = false
var problems_solved: int = 0

func _ready() -> void:
	add_to_group("npcs")
	add_to_group("interactable")
	add_to_group("math_npcs")
	_setup_interaction_area()
	print("[NPC] %s is ready to count!" % npc_name)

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
		"sad", "frustrated":
			return greeting_sad
		_:
			return greeting_default

func generate_counting_problem() -> Dictionary:
	var target: int = randi_range(counting_range.x, counting_range.y)
	return {
		"type": "counting",
		"instruction": "Count to %d!" % target,
		"answer": target
	}

func generate_addition_problem() -> Dictionary:
	var a: int = randi_range(1, addition_max)
	var b: int = randi_range(1, addition_max - a)
	return {
		"type": "addition",
		"instruction": "What is %d + %d?" % [a, b],
		"answer": a + b
	}

func generate_shape_quest() -> Dictionary:
	var target_shape: String = shapes[randi() % shapes.size()]
	return {
		"type": "shapes",
		"instruction": "Find something shaped like a %s!" % target_shape,
		"shape": target_shape
	}

func check_answer(problem: Dictionary, player_answer: int) -> bool:
	if player_answer == problem.get("answer", -1):
		problems_solved += 1
		math_problem_solved.emit(problem.get("instruction", ""), player_answer)

		# Easter egg check
		if problems_solved >= 10:
			_trigger_numberblocks_easter_egg()

		return true
	return false

func _trigger_numberblocks_easter_egg() -> void:
	numberblocks_easter_egg.emit()
	_display_dialogue("WOW! You've solved so many problems - you're becoming a Numberblock!")

func get_numberblock_fact(number: int) -> String:
	if number in numberblock_facts:
		return numberblock_facts[number]
	return "Every number is special in its own way!"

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
			"quest_id": "M001",
			"name": "Counting Champion",
			"description": "Count from 1 to 20 without mistakes!",
			"xp_reward": 25,
			"gold_reward": 15
		},
		{
			"quest_id": "M002",
			"name": "Addition Adventure",
			"description": "Solve 5 addition problems!",
			"xp_reward": 35,
			"gold_reward": 20
		},
		{
			"quest_id": "M003",
			"name": "Shape Hunter",
			"description": "Find 5 different shapes in your house!",
			"xp_reward": 30,
			"gold_reward": 15
		}
	]
