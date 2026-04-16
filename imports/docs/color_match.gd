extends Node
class_name ColorMatchGame

## Color Matching Mini-Game
## Match colors - great for pattern recognition

signal game_started()
signal color_shown(color_name: String, color_value: Color)
signal answer_submitted(correct: bool)
signal game_completed(score: int, total: int)

@export_group("Game Settings")
@export var rounds_per_game: int = 8
@export var colors: Dictionary = {
	"red": Color.RED,
	"blue": Color.BLUE,
	"green": Color.GREEN,
	"yellow": Color.YELLOW,
	"orange": Color.ORANGE,
	"purple": Color.PURPLE,
	"pink": Color.PINK,
	"white": Color.WHITE
}

@export_group("Rewards")
@export var xp_per_correct: int = 12
@export var gold_per_correct: int = 6

var current_round: int = 0
var score: int = 0
var current_color: String = ""
var is_playing: bool = false

func _ready() -> void:
	add_to_group("minigames")
	print("[MiniGame] Color Match ready!")

func start_game() -> void:
	current_round = 0
	score = 0
	is_playing = true
	game_started.emit()
	_next_round()

func _next_round() -> void:
	if current_round >= rounds_per_game:
		_end_game()
		return

	current_round += 1
	var color_names: Array = colors.keys()
	current_color = color_names[randi() % color_names.size()]

	color_shown.emit(current_color, colors[current_color])
	print("[ColorMatch] Round %d: What color is this? (Answer: %s)" % [current_round, current_color])

func submit_answer(color_name: String) -> bool:
	var correct: bool = color_name.to_lower() == current_color.to_lower()

	if correct:
		score += 1
		print("[ColorMatch] Correct!")
	else:
		print("[ColorMatch] Wrong! It was %s" % current_color)

	answer_submitted.emit(correct)
	_next_round()

	return correct

func _end_game() -> void:
	is_playing = false
	print("[ColorMatch] Game Over! Score: %d/%d" % [score, rounds_per_game])
	game_completed.emit(score, rounds_per_game)

func get_results() -> Dictionary:
	return {
		"score": score,
		"total": rounds_per_game,
		"accuracy": float(score) / float(rounds_per_game) * 100.0,
		"xp_earned": score * xp_per_correct,
		"gold_earned": score * gold_per_correct
	}

func get_available_colors() -> Array:
	return colors.keys()
