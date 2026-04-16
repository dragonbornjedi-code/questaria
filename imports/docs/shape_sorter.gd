extends Node
class_name ShapeSorterGame

## Shape Sorting Mini-Game
## Sort shapes into correct categories

signal game_started()
signal shape_presented(shape_name: String, properties: Dictionary)
signal shape_sorted(correct: bool, shape: String, chosen_category: String)
signal game_completed(score: int, total: int)

@export_group("Game Settings")
@export var shapes_per_game: int = 10

@export_group("Shape Definitions")
var shapes: Dictionary = {
	"circle": {"sides": 0, "corners": 0, "round": true},
	"square": {"sides": 4, "corners": 4, "round": false},
	"triangle": {"sides": 3, "corners": 3, "round": false},
	"rectangle": {"sides": 4, "corners": 4, "round": false},
	"pentagon": {"sides": 5, "corners": 5, "round": false},
	"hexagon": {"sides": 6, "corners": 6, "round": false},
	"star": {"sides": 10, "corners": 10, "round": false},
	"heart": {"sides": 0, "corners": 1, "round": true},
	"oval": {"sides": 0, "corners": 0, "round": true}
}

@export_group("Sort Categories")
var categories: Dictionary = {
	"round": ["circle", "oval", "heart"],
	"3_sides": ["triangle"],
	"4_sides": ["square", "rectangle"],
	"many_sides": ["pentagon", "hexagon", "star"]
}

@export_group("Rewards")
@export var xp_per_correct: int = 15
@export var gold_per_correct: int = 8

var current_shape: String = ""
var shapes_sorted: int = 0
var correct_sorts: int = 0
var is_playing: bool = false

func _ready() -> void:
	add_to_group("minigames")
	print("[MiniGame] Shape Sorter ready!")

func start_game() -> void:
	shapes_sorted = 0
	correct_sorts = 0
	is_playing = true
	game_started.emit()
	_present_shape()

func _present_shape() -> void:
	if shapes_sorted >= shapes_per_game:
		_end_game()
		return

	var shape_names: Array = shapes.keys()
	current_shape = shape_names[randi() % shape_names.size()]
	var properties: Dictionary = shapes[current_shape]

	shape_presented.emit(current_shape, properties)
	print("[ShapeSorter] Sort this shape: %s" % current_shape)

func sort_shape(chosen_category: String) -> bool:
	shapes_sorted += 1

	var correct: bool = false
	if chosen_category in categories:
		correct = current_shape in categories[chosen_category]

	if correct:
		correct_sorts += 1
		print("[ShapeSorter] Correct! %s goes in %s" % [current_shape, chosen_category])
	else:
		print("[ShapeSorter] Wrong category for %s" % current_shape)

	shape_sorted.emit(correct, current_shape, chosen_category)
	_present_shape()

	return correct

func _end_game() -> void:
	is_playing = false
	print("[ShapeSorter] Game Over! Score: %d/%d" % [correct_sorts, shapes_per_game])
	game_completed.emit(correct_sorts, shapes_per_game)

func get_results() -> Dictionary:
	return {
		"correct": correct_sorts,
		"total": shapes_per_game,
		"accuracy": float(correct_sorts) / float(shapes_per_game) * 100.0,
		"xp_earned": correct_sorts * xp_per_correct,
		"gold_earned": correct_sorts * gold_per_correct
	}

func get_shape_info(shape_name: String) -> Dictionary:
	if shape_name in shapes:
		return shapes[shape_name]
	return {}

func get_categories() -> Array:
	return categories.keys()
