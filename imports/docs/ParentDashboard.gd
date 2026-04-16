extends CanvasLayer
class_name ParentDashboard
## Parent Dashboard - Password protected stats and settings
## Access code: Hold both triggers + press Start (or type "parent" on keyboard)

signal dashboard_closed

const PARENT_PIN := "1234"  # Simple PIN for now

@onready var pin_panel: Control = $PinPanel
@onready var dashboard_panel: Control = $DashboardPanel
@onready var pin_input: LineEdit = $PinPanel/VBox/PinInput
@onready var pin_error: Label = $PinPanel/VBox/ErrorLabel

# Stats display
@onready var total_quests_label: Label = $DashboardPanel/VBox/Scroll/VBox/StatsGrid/TotalQuestsValue
@onready var total_xp_label: Label = $DashboardPanel/VBox/Scroll/VBox/StatsGrid/TotalXPValue
@onready var level_label: Label = $DashboardPanel/VBox/Scroll/VBox/StatsGrid/LevelValue
@onready var streak_label: Label = $DashboardPanel/VBox/Scroll/VBox/StatsGrid/StreakValue
@onready var playtime_label: Label = $DashboardPanel/VBox/Scroll/VBox/StatsGrid/PlaytimeValue
@onready var favorite_category_label: Label = $DashboardPanel/VBox/Scroll/VBox/StatsGrid/FavoriteCategoryValue

# Category breakdown
@onready var category_grid: GridContainer = $DashboardPanel/VBox/Scroll/VBox/CategoryBreakdown

var is_authenticated := false
var pin_attempts := 0
var secret_key_sequence := []


func _ready() -> void:
	visible = false
	add_to_group("parent_dashboard")

	if pin_panel:
		pin_panel.visible = true
	if dashboard_panel:
		dashboard_panel.visible = false

	if pin_input:
		pin_input.text_submitted.connect(_on_pin_submitted)

	# Connect buttons
	var cancel_btn = $PinPanel/VBox/CancelButton
	if cancel_btn:
		cancel_btn.pressed.connect(hide_dashboard)

	var close_btn = $DashboardPanel/VBox/TitleBar/CloseButton
	if close_btn:
		close_btn.pressed.connect(hide_dashboard)


func _input(event: InputEvent) -> void:
	# Secret key combo to open dashboard: hold Shift + P then type "arent"
	if event is InputEventKey and event.pressed:
		secret_key_sequence.append(event.keycode)
		if secret_key_sequence.size() > 10:
			secret_key_sequence.pop_front()

		# Check for "parent" typed
		var typed := ""
		for k in secret_key_sequence:
			if k >= KEY_A and k <= KEY_Z:
				typed += char(k).to_lower()

		if typed.ends_with("parent"):
			show_dashboard()
			secret_key_sequence.clear()


func show_dashboard() -> void:
	"""Show the dashboard (prompts for PIN first)."""
	visible = true
	is_authenticated = false

	if pin_panel:
		pin_panel.visible = true
	if dashboard_panel:
		dashboard_panel.visible = false

	if pin_input:
		pin_input.text = ""
		pin_input.grab_focus()

	if pin_error:
		pin_error.visible = false

	# Lock player movement
	if GameManager:
		GameManager.lock_player()


func hide_dashboard() -> void:
	"""Close the dashboard."""
	visible = false
	is_authenticated = false

	# Unlock player
	if GameManager:
		GameManager.unlock_player()

	dashboard_closed.emit()


func _on_pin_submitted(pin: String) -> void:
	"""Validate PIN entry."""
	if pin == PARENT_PIN:
		is_authenticated = true
		pin_attempts = 0

		if pin_panel:
			pin_panel.visible = false
		if dashboard_panel:
			dashboard_panel.visible = true

		_load_stats()
	else:
		pin_attempts += 1
		if pin_error:
			pin_error.visible = true
			pin_error.text = "Incorrect PIN (%d/3)" % pin_attempts

		if pin_input:
			pin_input.text = ""

		# Lock out after 3 attempts
		if pin_attempts >= 3:
			hide_dashboard()


func _load_stats() -> void:
	"""Load and display all statistics."""
	if not GameManager:
		return

	var data = GameManager.player_data

	# Basic stats
	if total_quests_label and QuestManager:
		total_quests_label.text = str(QuestManager.completed_quests.size())

	if total_xp_label:
		total_xp_label.text = str(data.get("total_xp", 0))

	if level_label:
		level_label.text = str(data.get("level", 1))

	if streak_label:
		streak_label.text = "%d days" % data.get("streak", 0)

	if playtime_label:
		var minutes: int = int(data.get("playtime_minutes", 0))
		var hours: int = minutes / 60
		var mins: int = minutes % 60
		playtime_label.text = "%dh %dm" % [hours, mins]

	# Find favorite category
	if favorite_category_label and QuestManager:
		var category_counts := {}
		for quest_id in QuestManager.completed_quests:
			var quest = QuestManager.get_quest(quest_id)
			if quest:
				var cat = quest.category
				category_counts[cat] = category_counts.get(cat, 0) + 1

		var max_cat := "None"
		var max_count := 0
		for cat in category_counts:
			if category_counts[cat] > max_count:
				max_count = category_counts[cat]
				max_cat = cat

		favorite_category_label.text = _get_category_name(max_cat)

	# Category breakdown
	_populate_category_breakdown()


func _populate_category_breakdown() -> void:
	"""Fill in per-category stats."""
	if not category_grid or not QuestManager:
		return

	# Clear existing
	for child in category_grid.get_children():
		child.queue_free()

	# Count per category
	var category_counts := {}
	for quest_id in QuestManager.completed_quests:
		var quest = QuestManager.get_quest(quest_id)
		if quest:
			var cat = quest.category
			category_counts[cat] = category_counts.get(cat, 0) + 1

	# Add rows
	var categories := ["L", "M", "S", "T", "H", "LC", "PF", "YM", "GM", "FM",
					   "ER", "SS", "SC", "MM", "HS", "SA", "MR", "TM", "VA", "MP"]

	for cat in categories:
		var name_label := Label.new()
		name_label.text = _get_category_name(cat)

		var count_label := Label.new()
		count_label.text = str(category_counts.get(cat, 0))
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

		category_grid.add_child(name_label)
		category_grid.add_child(count_label)


func _get_category_name(code: String) -> String:
	"""Convert category code to friendly name."""
	var names := {
		"L": "Literacy",
		"M": "Math",
		"S": "Science",
		"T": "Technology",
		"H": "History",
		"LC": "Language",
		"PF": "Physical Fitness",
		"YM": "Yoga",
		"GM": "Gross Motor",
		"FM": "Fine Motor",
		"ER": "Emotional",
		"SS": "Social Skills",
		"SC": "Self-Care",
		"MM": "Meditation",
		"HS": "Household",
		"SA": "Safety",
		"MR": "Money",
		"TM": "Time",
		"VA": "Visual Arts",
		"MP": "Music",
	}
	return names.get(code, code)


func _on_close_pressed() -> void:
	hide_dashboard()


func _on_reset_pressed() -> void:
	"""Reset all progress (with confirmation)."""
	# TODO: Add confirmation dialog
	print("[ParentDashboard] Reset requested - add confirmation!")
