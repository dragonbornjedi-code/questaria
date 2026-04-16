extends Node
class_name CountingGame

## Counting Mini-Game
## Player counts objects on screen - great for math learning

signal game_started()
signal game_completed(score: int, accuracy: float)
signal round_completed(correct: bool, player_answer: int, actual: int)
signal streak_achieved(streak: int)

@export_group("Game Settings")
@export var min_objects: int = 1
@export var max_objects: int = 10
@export var rounds_per_game: int = 5
@export var time_per_round: float = 30.0

@export_group("Rewards")
@export var xp_per_correct: int = 10
@export var xp_bonus_perfect: int = 50
@export var gold_per_correct: int = 5

@export_group("Objects to Count")
@export var countable_objects: Array[String] = [
	"stars", "coins", "gems", "apples", "hearts", "flowers"
]

var current_round: int = 0
var correct_answers: int = 0
var current_answer: int = 0
var current_streak: int = 0
var best_streak: int = 0
var is_playing: bool = false
var round_timer: float = 0.0

func _ready() -> void:
	add_to_group("minigames")
	print("[MiniGame] Counting Game ready!")

func start_game() -> void:
	current_round = 0
	correct_answers = 0
	current_streak = 0
	is_playing = true
	game_started.emit()
	_start_round()

func _start_round() -> void:
	current_round += 1
	current_answer = randi_range(min_objects, max_objects)
	round_timer = time_per_round

	var object_type: String = countable_objects[randi() % countable_objects.size()]
	print("[Counting] Round %d: Count the %s! (Answer: %d)" % [current_round, object_type, current_answer])

func submit_answer(player_answer: int) -> bool:
	var correct: bool = player_answer == current_answer
	round_completed.emit(correct, player_answer, current_answer)

	if correct:
		correct_answers += 1
		current_streak += 1
		if current_streak > best_streak:
			best_streak = current_streak
		if current_streak >= 3:
			streak_achieved.emit(current_streak)
		print("[Counting] Correct! Streak: %d" % current_streak)
	else:
		current_streak = 0
		print("[Counting] Wrong! It was %d" % current_answer)

	# Check if game is over
	if current_round >= rounds_per_game:
		_end_game()
	else:
		_start_round()

	return correct

func _end_game() -> void:
	is_playing = false
	var accuracy: float = float(correct_answers) / float(rounds_per_game) * 100.0
	var total_xp: int = correct_answers * xp_per_correct
	if correct_answers == rounds_per_game:
		total_xp += xp_bonus_perfect

	print("[Counting] Game Over! Score: %d/%d (%.1f%%)" % [correct_answers, rounds_per_game, accuracy])
	game_completed.emit(correct_answers, accuracy)

func get_results() -> Dictionary:
	return {
		"correct": correct_answers,
		"total": rounds_per_game,
		"accuracy": float(correct_answers) / float(rounds_per_game) * 100.0,
		"best_streak": best_streak,
		"xp_earned": correct_answers * xp_per_correct + (xp_bonus_perfect if correct_answers == rounds_per_game else 0),
		"gold_earned": correct_answers * gold_per_correct
	}

func _process(delta: float) -> void:
	if is_playing and round_timer > 0:
		round_timer -= delta
		if round_timer <= 0:
			# Time's up for this round
			submit_answer(-1)  # Auto-fail
