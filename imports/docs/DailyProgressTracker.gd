extends Control
class_name DailyProgressTracker
## Shows daily quest progress: X of Y quests, streak, category bars

@onready var progress_bar: ProgressBar = $VBox/ProgressBar
@onready var progress_label: Label = $VBox/ProgressLabel
@onready var streak_label: Label = $VBox/StreakLabel
@onready var category_container: VBoxContainer = $VBox/CategoryBars

var category_bars: Dictionary = {}  # category_code -> ProgressBar

# Daily targets
var daily_quest_target := 15
var quests_completed_today := 0
var current_streak := 0


func _ready() -> void:
	# Connect to signals
	if QuestManager:
		QuestManager.quest_completed.connect(_on_quest_completed)

	if GameManager:
		GameManager.day_changed.connect(_on_day_changed)

	# Create category progress bars
	_setup_category_bars()

	# Initial update
	call_deferred("_update_display")


func _setup_category_bars() -> void:
	"""Create progress bars for each category."""
	if not category_container:
		return

	# Main categories with colors
	var categories := [
		{"code": "L", "name": "Literacy", "color": Color(0.9, 0.7, 0.4)},
		{"code": "M", "name": "Math", "color": Color(0.4, 0.6, 0.9)},
		{"code": "PF", "name": "Physical", "color": Color(0.9, 0.4, 0.3)},
		{"code": "ER", "name": "Emotional", "color": Color(0.9, 0.7, 0.8)},
		{"code": "HS", "name": "Life Skills", "color": Color(0.6, 0.5, 0.4)},
		{"code": "VA", "name": "Creative", "color": Color(0.9, 0.5, 0.9)},
	]

	for cat in categories:
		var hbox := HBoxContainer.new()

		var label := Label.new()
		label.text = cat.name
		label.custom_minimum_size.x = 80
		label.add_theme_font_size_override("font_size", 12)

		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(100, 15)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.max_value = 3  # Target 3 quests per main category
		bar.value = 0
		bar.show_percentage = false

		# Style the bar with category color
		var style := StyleBoxFlat.new()
		style.bg_color = cat.color
		bar.add_theme_stylebox_override("fill", style)

		hbox.add_child(label)
		hbox.add_child(bar)
		category_container.add_child(hbox)

		category_bars[cat.code] = bar


func _update_display() -> void:
	"""Update all progress displays."""
	# Count today's completed quests
	quests_completed_today = QuestManager.completed_quests.size() if QuestManager else 0

	# Update main progress
	var progress := float(quests_completed_today) / float(daily_quest_target)
	if progress_bar:
		progress_bar.value = progress * 100

	if progress_label:
		progress_label.text = "%d / %d Quests Today" % [quests_completed_today, daily_quest_target]

	# Update streak
	if streak_label:
		if current_streak > 0:
			streak_label.text = "%d Day Streak!" % current_streak
			streak_label.visible = true
		else:
			streak_label.visible = false

	# Update category bars
	_update_category_bars()


func _update_category_bars() -> void:
	"""Update progress bars for each category."""
	if not QuestManager:
		return

	# Count completed quests per category group
	var category_counts := {}

	for quest_id in QuestManager.completed_quests:
		var quest = QuestManager.get_quest(quest_id)
		if quest:
			var cat: String = quest.category
			# Map to main categories
			var main_cat := _get_main_category(cat)
			if main_cat in category_counts:
				category_counts[main_cat] += 1
			else:
				category_counts[main_cat] = 1

	# Update bars
	for cat_code in category_bars:
		var bar: ProgressBar = category_bars[cat_code]
		var count: int = category_counts.get(cat_code, 0)
		bar.value = min(count, bar.max_value)


func _get_main_category(category_code: String) -> String:
	"""Map category codes to main display categories."""
	match category_code:
		"L", "LC":
			return "L"  # Literacy
		"M", "S", "T", "H":
			return "M"  # Academic/Math
		"PF", "YM", "GM", "FM":
			return "PF"  # Physical
		"ER", "SS", "SC", "MM":
			return "ER"  # Emotional
		"HS", "SA", "MR", "TM":
			return "HS"  # Life Skills
		"VA", "MP":
			return "VA"  # Creative
	return category_code


func _on_quest_completed(_quest_id: String, _rewards: Dictionary) -> void:
	"""Handle quest completion."""
	_update_display()

	# Check for daily target reached
	if quests_completed_today == daily_quest_target:
		_celebrate_daily_goal()


func _on_day_changed(_new_day: int) -> void:
	"""Handle new day - reset progress, update streak."""
	# Check if yesterday's goal was met
	if quests_completed_today >= daily_quest_target:
		current_streak += 1
	else:
		current_streak = 0

	# Reset for new day
	quests_completed_today = 0
	_update_display()


func _celebrate_daily_goal() -> void:
	"""Celebrate reaching the daily quest goal!"""
	# Flash the progress bar
	if progress_bar:
		var original_color := progress_bar.modulate
		var tween := create_tween()
		tween.tween_property(progress_bar, "modulate", Color.GOLD, 0.2)
		tween.tween_property(progress_bar, "modulate", original_color, 0.2)
		tween.set_loops(3)

	# Update label
	if progress_label:
		progress_label.text = "DAILY GOAL REACHED!"


func get_save_data() -> Dictionary:
	"""Get data for saving."""
	return {
		"quests_completed_today": quests_completed_today,
		"current_streak": current_streak,
	}


func load_save_data(data: Dictionary) -> void:
	"""Load saved progress data."""
	if "quests_completed_today" in data:
		quests_completed_today = data.quests_completed_today
	if "current_streak" in data:
		current_streak = data.current_streak
	_update_display()
