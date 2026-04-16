extends Control
class_name TestingLevelUI
## UI for Testing Levels - shows all 20 category test progress
## Appears at levels 5, 10, 15, 20, 25, 30, 35

signal test_category_selected(category: String)
signal close_requested()

@export var pass_color := Color(0.2, 0.8, 0.2)  # Green
@export var fail_color := Color(0.8, 0.2, 0.2)  # Red
@export var pending_color := Color(0.5, 0.5, 0.5)  # Gray
@export var in_progress_color := Color(1.0, 0.8, 0.2)  # Yellow

@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var progress_label: Label = $Panel/VBox/ProgressLabel
@onready var category_grid: GridContainer = $Panel/VBox/ScrollContainer/CategoryGrid
@onready var dragon_ball_preview: TextureRect = $Panel/VBox/DragonBallPreview
@onready var close_button: Button = $Panel/VBox/CloseButton

## Category display names
const CATEGORY_NAMES := {
	"L": "Literacy",
	"M": "Mathematics",
	"S": "Science",
	"T": "Technology",
	"H": "History & Culture",
	"LC": "Language & Communication",
	"PF": "Physical Fitness",
	"YM": "Yoga & Movement",
	"GM": "Gross Motor",
	"FM": "Fine Motor",
	"ER": "Emotional Regulation",
	"SS": "Social Skills",
	"SC": "Self-Care",
	"MM": "Meditation",
	"HS": "Household Skills",
	"SA": "Safety",
	"MR": "Money & Responsibility",
	"TM": "Time Management",
	"VA": "Visual Arts",
	"MP": "Music & Performing"
}

var category_buttons: Dictionary = {}  # category_code -> Button
var current_level: int = 0


func _ready() -> void:
	_create_category_buttons()
	_connect_signals()
	visible = false


func _create_category_buttons() -> void:
	for category_code in CATEGORY_NAMES:
		var button := Button.new()
		button.name = category_code
		button.custom_minimum_size = Vector2(200, 60)
		button.text = CATEGORY_NAMES[category_code]

		# Create container for button content
		var vbox := VBoxContainer.new()
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var name_label := Label.new()
		name_label.name = "NameLabel"
		name_label.text = CATEGORY_NAMES[category_code]
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(name_label)

		var score_label := Label.new()
		score_label.name = "ScoreLabel"
		score_label.text = "Not Tested"
		score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		score_label.add_theme_font_size_override("font_size", 12)
		vbox.add_child(score_label)

		var status_label := Label.new()
		status_label.name = "StatusLabel"
		status_label.text = ""
		status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status_label.add_theme_font_size_override("font_size", 14)
		vbox.add_child(status_label)

		button.add_child(vbox)
		button.pressed.connect(_on_category_pressed.bind(category_code))

		category_grid.add_child(button)
		category_buttons[category_code] = button


func _connect_signals() -> void:
	DragonBallSystem.testing_level_reached.connect(_on_testing_level_reached)
	DragonBallSystem.category_test_completed.connect(_on_category_test_completed)
	DragonBallSystem.all_tests_passed.connect(_on_all_tests_passed)
	DragonBallSystem.test_failed.connect(_on_test_failed)

	if close_button:
		close_button.pressed.connect(_on_close_pressed)


func _on_testing_level_reached(level: int) -> void:
	current_level = level
	show_testing_ui(level)


func show_testing_ui(level: int) -> void:
	current_level = level
	visible = true

	# Calculate which Dragon Ball this level awards
	var ball_number := DragonBallSystem.BALL_LEVELS.find(level) + 1

	title_label.text = "TESTING LEVEL %d" % level
	progress_label.text = "Pass ALL categories with 90%%+ to earn the %s Dragon Ball!" % _get_star_name(ball_number)

	_update_all_categories()

	# Animate in
	modulate.a = 0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.3)


func _update_all_categories() -> void:
	var status := DragonBallSystem.get_test_status()
	var passed_count := 0
	var total_count := status.total_count

	for category_code in category_buttons:
		var button: Button = category_buttons[category_code]
		var cat_status: Dictionary = status.categories.get(category_code, {})

		var score_label: Label = button.get_node("VBoxContainer/ScoreLabel") if button.has_node("VBoxContainer/ScoreLabel") else null
		var status_label: Label = button.get_node("VBoxContainer/StatusLabel") if button.has_node("VBoxContainer/StatusLabel") else null

		# Find labels in children
		for child in button.get_children():
			if child is VBoxContainer:
				for subchild in child.get_children():
					if subchild.name == "ScoreLabel":
						score_label = subchild
					elif subchild.name == "StatusLabel":
						status_label = subchild

		if cat_status.get("completed", false):
			var score: float = cat_status.get("score", 0.0)
			var passed: bool = cat_status.get("passed", false)

			if score_label:
				score_label.text = "%.0f%%" % (score * 100)

			if status_label:
				status_label.text = "PASSED" if passed else "RETRY"
				status_label.add_theme_color_override("font_color", pass_color if passed else fail_color)

			button.modulate = pass_color if passed else fail_color
			button.disabled = passed  # Can't re-take passed tests

			if passed:
				passed_count += 1
		else:
			if score_label:
				score_label.text = "Not Tested"
			if status_label:
				status_label.text = "TAP TO START"
				status_label.add_theme_color_override("font_color", pending_color)

			button.modulate = pending_color
			button.disabled = false

	progress_label.text = "%d / %d Categories Passed (90%%+ required)" % [passed_count, total_count]


func _on_category_pressed(category_code: String) -> void:
	emit_signal("test_category_selected", category_code)
	EventBus.emit_signal("category_test_started", category_code)


func _on_category_test_completed(category: String, score: float, passed: bool) -> void:
	_update_all_categories()

	# Animate the updated button
	if category in category_buttons:
		var button: Button = category_buttons[category]
		var tween := create_tween()
		tween.tween_property(button, "scale", Vector2(1.2, 1.2), 0.1)
		tween.tween_property(button, "scale", Vector2(1.0, 1.0), 0.1)


func _on_all_tests_passed(level: int) -> void:
	# Celebration animation
	var tween := create_tween()

	# Flash all buttons green
	for button in category_buttons.values():
		tween.parallel().tween_property(button, "modulate", Color.WHITE, 0.2)

	tween.tween_callback(func():
		for button in category_buttons.values():
			button.modulate = pass_color
	)

	# Show success message
	title_label.text = "ALL TESTS PASSED!"
	progress_label.text = "You earned a Dragon Ball!"

	# Close after delay
	await get_tree().create_timer(3.0).timeout
	hide_testing_ui()


func _on_test_failed(level: int, failed_categories: Array) -> void:
	# Highlight failed categories
	for category in failed_categories:
		if category in category_buttons:
			var button: Button = category_buttons[category]
			var tween := create_tween().set_loops(3)
			tween.tween_property(button, "modulate", fail_color, 0.2)
			tween.tween_property(button, "modulate", Color.WHITE, 0.2)


func _on_close_pressed() -> void:
	emit_signal("close_requested")
	hide_testing_ui()


func hide_testing_ui() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await tween.finished
	visible = false


func _get_star_name(ball_number: int) -> String:
	match ball_number:
		1: return "One-Star"
		2: return "Two-Star"
		3: return "Three-Star"
		4: return "Four-Star"
		5: return "Five-Star"
		6: return "Six-Star"
		7: return "Seven-Star"
		_: return "Mystery"
