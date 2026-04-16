extends CharacterBody3D
class_name CompanionDigit

## Digit - The Math Robot Helper
## Helps with counting and math problems
## Abilities: counting, calculations, number games

signal companion_spoke(message: String)
signal problem_posed(problem: String, answer: int)
signal answer_checked(correct: bool)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Digit"
@export var companion_type: String = "Math Robot"
@export var evolution_level: int = 1
@export var max_evolution: int = 3
@export var specialty: String = "Mathematics"

@export_group("Following")
@export var follow_speed: float = 5.0
@export var follow_distance: float = 1.5
@export var hover_bob: float = 0.2

@export_group("Math Settings")
@export var max_number: int = 10
@export var problems_solved: int = 0

@export_group("Encouragement")
@export var correct_responses: Array[String] = [
	"BEEP BOOP! Correct!",
	"Processing... PERFECT!",
	"Math circuits approve!",
	"You're a calculation champion!",
	"Error not found - you're right!"
]

@export var wrong_responses: Array[String] = [
	"Almost! Let's try again!",
	"Recalculating... you've got this!",
	"Math takes practice - try once more!",
	"Digit believes in you!"
]

var player: Node3D = null
var experience: int = 0
var exp_to_evolve: int = 90
var bob_time: float = 0.0
var current_problem: Dictionary = {}

func _ready() -> void:
	add_to_group("companions")
	add_to_group("math_helpers")
	_find_player()
	print("[Companion] %s boots up!" % companion_name)

func _find_player() -> void:
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]

func _physics_process(delta: float) -> void:
	if not player:
		_find_player()
		return
	_follow_player(delta)
	_hover_animation(delta)

func _follow_player(delta: float) -> void:
	var target_pos := player.global_position + Vector3(1, 0.8, -1)
	var distance := global_position.distance_to(target_pos)
	if distance > follow_distance:
		var direction := (target_pos - global_position).normalized()
		velocity = direction * follow_speed
		move_and_slide()

func _hover_animation(delta: float) -> void:
	bob_time += delta * 3.0
	var bob := sin(bob_time) * hover_bob

func count_with_player(target: int) -> void:
	companion_spoke.emit("Let's count to %d together!" % target)
	for i in range(1, target + 1):
		await get_tree().create_timer(0.5).timeout
		companion_spoke.emit(str(i))
	companion_spoke.emit("We did it! Great counting!")
	add_experience(target)

func generate_addition_problem() -> Dictionary:
	var a: int = randi_range(1, max_number / 2)
	var b: int = randi_range(1, max_number / 2)
	current_problem = {
		"type": "addition",
		"a": a,
		"b": b,
		"answer": a + b,
		"text": "What is %d + %d?" % [a, b]
	}
	problem_posed.emit(current_problem.text, current_problem.answer)
	companion_spoke.emit(current_problem.text)
	return current_problem

func generate_subtraction_problem() -> Dictionary:
	var a: int = randi_range(max_number / 2, max_number)
	var b: int = randi_range(1, a)
	current_problem = {
		"type": "subtraction",
		"a": a,
		"b": b,
		"answer": a - b,
		"text": "What is %d - %d?" % [a, b]
	}
	problem_posed.emit(current_problem.text, current_problem.answer)
	companion_spoke.emit(current_problem.text)
	return current_problem

func check_answer(player_answer: int) -> bool:
	var correct: bool = player_answer == current_problem.get("answer", -1)
	answer_checked.emit(correct)

	if correct:
		var response: String = correct_responses[randi() % correct_responses.size()]
		companion_spoke.emit(response)
		problems_solved += 1
		add_experience(15)
		celebrate()
	else:
		var response: String = wrong_responses[randi() % wrong_responses.size()]
		companion_spoke.emit(response)
		add_experience(3)  # Still get some XP for trying!

	return correct

func celebrate() -> void:
	celebrated.emit()
	companion_spoke.emit("BEEP BEEP! CELEBRATION PROTOCOL!")

func add_experience(amount: int) -> void:
	experience += amount
	if experience >= exp_to_evolve and evolution_level < max_evolution:
		evolution_ready.emit()

func evolve() -> void:
	if evolution_level < max_evolution:
		evolution_level += 1
		experience = 0
		exp_to_evolve = int(exp_to_evolve * 1.5)
		max_number += 10  # Can do bigger numbers!
		celebrate()
		companion_spoke.emit("UPGRADE COMPLETE! Digit can count higher now!")

func react_to_emotion(emotion: String) -> void:
	match emotion:
		"frustrated":
			companion_spoke.emit("Math is hard! But Digit will help!")
		"happy":
			celebrate()
