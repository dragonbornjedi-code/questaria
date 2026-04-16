extends Node
class_name MathQuizQuest
## Generates age-appropriate math problems for Ezra's Quest
## Integrates with Numberblocks for visual math

signal problem_generated(problem: Dictionary)
signal answer_submitted(correct: bool, problem: Dictionary)
signal quest_completed(score: int, total: int)

enum Operation {
	ADDITION,
	SUBTRACTION,
	MULTIPLICATION,
	DIVISION,
	COUNTING,
	COMPARISON
}

enum Difficulty {
	PRESCHOOL,     # Ages 3-4: Counting 1-10, simple addition
	KINDERGARTEN,  # Ages 5-6: Addition/subtraction to 20
	FIRST_GRADE,   # Ages 6-7: Addition/subtraction to 100
	SECOND_GRADE,  # Ages 7-8: Multiplication basics
	THIRD_GRADE    # Ages 8-9: Division, word problems
}

@export var difficulty: Difficulty = Difficulty.KINDERGARTEN
@export var problems_per_quest := 5
@export var use_numberblocks := true

var current_problem: Dictionary = {}
var problems_attempted := 0
var problems_correct := 0
var problem_history: Array[Dictionary] = []

# Difficulty settings
const DIFFICULTY_CONFIG := {
	Difficulty.PRESCHOOL: {
		"max_number": 10,
		"operations": [Operation.COUNTING, Operation.ADDITION],
		"allow_negatives": false
	},
	Difficulty.KINDERGARTEN: {
		"max_number": 20,
		"operations": [Operation.ADDITION, Operation.SUBTRACTION, Operation.COUNTING],
		"allow_negatives": false
	},
	Difficulty.FIRST_GRADE: {
		"max_number": 100,
		"operations": [Operation.ADDITION, Operation.SUBTRACTION, Operation.COMPARISON],
		"allow_negatives": false
	},
	Difficulty.SECOND_GRADE: {
		"max_number": 100,
		"operations": [Operation.ADDITION, Operation.SUBTRACTION, Operation.MULTIPLICATION],
		"allow_negatives": false
	},
	Difficulty.THIRD_GRADE: {
		"max_number": 1000,
		"operations": [Operation.ADDITION, Operation.SUBTRACTION, Operation.MULTIPLICATION, Operation.DIVISION],
		"allow_negatives": false
	}
}


func _ready() -> void:
	pass


func start_quest() -> void:
	"""Start a new math quiz quest."""
	problems_attempted = 0
	problems_correct = 0
	problem_history.clear()
	generate_next_problem()


func generate_next_problem() -> Dictionary:
	"""Generate the next math problem based on difficulty."""
	var config = DIFFICULTY_CONFIG[difficulty]
	var operation = config.operations[randi() % config.operations.size()]

	current_problem = _generate_problem(operation, config.max_number)
	current_problem["operation"] = operation
	current_problem["difficulty"] = difficulty

	problem_generated.emit(current_problem)
	return current_problem


func _generate_problem(operation: Operation, max_num: int) -> Dictionary:
	"""Generate a specific type of problem."""
	var problem := {}

	match operation:
		Operation.COUNTING:
			problem = _generate_counting(max_num)
		Operation.ADDITION:
			problem = _generate_addition(max_num)
		Operation.SUBTRACTION:
			problem = _generate_subtraction(max_num)
		Operation.MULTIPLICATION:
			problem = _generate_multiplication(max_num)
		Operation.DIVISION:
			problem = _generate_division(max_num)
		Operation.COMPARISON:
			problem = _generate_comparison(max_num)

	return problem


func _generate_counting(max_num: int) -> Dictionary:
	"""Generate a counting problem."""
	var count = randi_range(1, min(max_num, 10))
	var item = ["apples", "stars", "blocks", "coins"][randi() % 4]

	return {
		"type": "counting",
		"question": "Count the %s: How many are there?" % item,
		"visual_count": count,
		"visual_item": item,
		"answer": count,
		"numberblock_values": [count]
	}


func _generate_addition(max_num: int) -> Dictionary:
	"""Generate an addition problem."""
	var a: int
	var b: int

	if difficulty == Difficulty.PRESCHOOL:
		a = randi_range(1, 5)
		b = randi_range(1, 5)
	elif difficulty == Difficulty.KINDERGARTEN:
		a = randi_range(1, 10)
		b = randi_range(1, 10)
	else:
		a = randi_range(1, max_num / 2)
		b = randi_range(1, max_num / 2)

	return {
		"type": "addition",
		"question": "%d + %d = ?" % [a, b],
		"operand_a": a,
		"operand_b": b,
		"answer": a + b,
		"numberblock_values": [a, b]
	}


func _generate_subtraction(max_num: int) -> Dictionary:
	"""Generate a subtraction problem (ensures non-negative result)."""
	var a: int
	var b: int

	if difficulty == Difficulty.KINDERGARTEN:
		a = randi_range(5, 20)
		b = randi_range(1, a)  # Ensure b <= a
	else:
		a = randi_range(10, max_num)
		b = randi_range(1, a)

	return {
		"type": "subtraction",
		"question": "%d - %d = ?" % [a, b],
		"operand_a": a,
		"operand_b": b,
		"answer": a - b,
		"numberblock_values": [a, b]
	}


func _generate_multiplication(max_num: int) -> Dictionary:
	"""Generate a multiplication problem."""
	var a = randi_range(1, 10)
	var b = randi_range(1, 10)

	# For younger kids, keep one factor small
	if difficulty == Difficulty.SECOND_GRADE:
		a = randi_range(1, 5)
		b = randi_range(1, 10)

	return {
		"type": "multiplication",
		"question": "%d × %d = ?" % [a, b],
		"operand_a": a,
		"operand_b": b,
		"answer": a * b,
		"numberblock_values": [a, b]  # Could show a groups of b
	}


func _generate_division(max_num: int) -> Dictionary:
	"""Generate a division problem (ensures clean division)."""
	var b = randi_range(2, 10)
	var answer = randi_range(1, 10)
	var a = b * answer  # Ensures clean division

	return {
		"type": "division",
		"question": "%d ÷ %d = ?" % [a, b],
		"operand_a": a,
		"operand_b": b,
		"answer": answer,
		"numberblock_values": [a]  # Show splitting
	}


func _generate_comparison(max_num: int) -> Dictionary:
	"""Generate a comparison problem (greater than, less than, equal)."""
	var a = randi_range(1, max_num)
	var b = randi_range(1, max_num)

	var correct_answer: String
	if a > b:
		correct_answer = ">"
	elif a < b:
		correct_answer = "<"
	else:
		correct_answer = "="

	return {
		"type": "comparison",
		"question": "%d ? %d (Use <, >, or =)" % [a, b],
		"operand_a": a,
		"operand_b": b,
		"answer": correct_answer,
		"answer_options": ["<", ">", "="],
		"numberblock_values": [a, b]
	}


func submit_answer(answer) -> bool:
	"""Submit an answer for the current problem."""
	problems_attempted += 1

	var correct = false

	# Handle different answer types
	if typeof(answer) == TYPE_STRING and typeof(current_problem.answer) == TYPE_STRING:
		correct = answer.strip_edges().to_lower() == current_problem.answer.to_lower()
	elif typeof(answer) == TYPE_INT or typeof(answer) == TYPE_FLOAT:
		correct = int(answer) == int(current_problem.answer)
	else:
		correct = answer == current_problem.answer

	if correct:
		problems_correct += 1

	# Store in history
	var history_entry = current_problem.duplicate()
	history_entry["submitted_answer"] = answer
	history_entry["was_correct"] = correct
	problem_history.append(history_entry)

	answer_submitted.emit(correct, current_problem)

	# Check if quest complete
	if problems_attempted >= problems_per_quest:
		quest_completed.emit(problems_correct, problems_attempted)
	else:
		# Generate next problem
		generate_next_problem()

	return correct


func get_hint() -> String:
	"""Get a hint for the current problem."""
	if current_problem.is_empty():
		return "No problem active"

	match current_problem.type:
		"addition":
			return "Try counting %d, then count %d more!" % [
				current_problem.operand_a,
				current_problem.operand_b
			]
		"subtraction":
			return "Start with %d, then take away %d!" % [
				current_problem.operand_a,
				current_problem.operand_b
			]
		"multiplication":
			return "Think of %d groups of %d things!" % [
				current_problem.operand_a,
				current_problem.operand_b
			]
		"division":
			return "If you share %d things among %d friends, how many does each get?" % [
				current_problem.operand_a,
				current_problem.operand_b
			]
		"counting":
			return "Point to each %s and count out loud!" % current_problem.visual_item
		"comparison":
			return "Which number is bigger, %d or %d?" % [
				current_problem.operand_a,
				current_problem.operand_b
			]

	return "Think carefully!"


func get_numberblock_setup() -> Dictionary:
	"""Get Numberblock configuration for visual representation."""
	if not use_numberblocks or current_problem.is_empty():
		return {}

	var setup := {
		"blocks": [],
		"animation": ""
	}

	var values = current_problem.get("numberblock_values", [])

	for value in values:
		setup.blocks.append({
			"value": value,
			"position": Vector3(setup.blocks.size() * 2, 0, 0)
		})

	# Set animation type
	match current_problem.type:
		"addition":
			setup.animation = "combine"
		"subtraction":
			setup.animation = "split"
		"multiplication":
			setup.animation = "duplicate"
		"division":
			setup.animation = "divide"

	return setup


func get_score() -> Dictionary:
	"""Get current score information."""
	return {
		"correct": problems_correct,
		"attempted": problems_attempted,
		"total": problems_per_quest,
		"percentage": (float(problems_correct) / max(problems_attempted, 1)) * 100,
		"remaining": problems_per_quest - problems_attempted
	}


func get_performance_summary() -> Dictionary:
	"""Get performance summary for the quest."""
	var by_type := {}

	for entry in problem_history:
		var type = entry.type
		if type not in by_type:
			by_type[type] = {"correct": 0, "total": 0}
		by_type[type].total += 1
		if entry.was_correct:
			by_type[type].correct += 1

	return {
		"score": get_score(),
		"by_type": by_type,
		"history": problem_history
	}


func set_difficulty_for_age(age: int) -> void:
	"""Set appropriate difficulty based on child's age."""
	if age <= 4:
		difficulty = Difficulty.PRESCHOOL
	elif age <= 6:
		difficulty = Difficulty.KINDERGARTEN
	elif age <= 7:
		difficulty = Difficulty.FIRST_GRADE
	elif age <= 8:
		difficulty = Difficulty.SECOND_GRADE
	else:
		difficulty = Difficulty.THIRD_GRADE

	print("[MathQuizQuest] Set difficulty to %s for age %d" % [
		Difficulty.keys()[difficulty],
		age
	])
