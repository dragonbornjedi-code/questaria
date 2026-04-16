extends Control
class_name QuestListPanel
## Shows a list of available/active quests for an NPC category
## Player can select and accept quests from the list

signal quest_selected(quest_id: String)
signal quest_accepted(quest_id: String)
signal quest_complete_requested(quest_id: String)
signal panel_closed()

@export var max_visible_quests := 5

var current_category := ""
var displayed_quests: Array[String] = []
var selected_index := 0
var quest_complete_dialog: QuestCompleteDialog

@onready var title_label := $Panel/VBox/TitleLabel
@onready var quest_list := $Panel/VBox/QuestList
@onready var description_label := $Panel/VBox/DescriptionPanel/DescriptionLabel
@onready var accept_button := $Panel/VBox/ButtonRow/AcceptButton
@onready var complete_button := $Panel/VBox/ButtonRow/CompleteButton
@onready var close_button := $Panel/VBox/ButtonRow/CloseButton

func _ready() -> void:
	visible = false
	add_to_group("quest_list_panel")
	accept_button.pressed.connect(_on_accept_pressed)
	close_button.pressed.connect(_on_close_pressed)
	quest_list.item_selected.connect(_on_quest_selected)

	# Setup complete button
	if complete_button:
		complete_button.pressed.connect(_on_complete_pressed)
		complete_button.visible = false

	# Find QuestCompleteDialog
	await get_tree().process_frame
	quest_complete_dialog = get_tree().get_first_node_in_group("quest_complete_dialog")
	if quest_complete_dialog:
		quest_complete_dialog.add_to_group("quest_complete_dialog")
		quest_complete_dialog.quest_confirmed.connect(_on_quest_confirmed)


func show_quests(category: String, npc_name: String) -> void:
	current_category = category
	displayed_quests.clear()

	# Get daily quests for this category
	var daily := QuestManager.get_daily_quests_for_category(category)
	var active := QuestManager.get_active_quests_for_category(category)

	title_label.text = "%s's Quests" % npc_name
	quest_list.clear()

	# Add active quests first (in progress)
	for quest_id in active:
		var quest = QuestManager.get_quest(quest_id)
		var progress = QuestManager.get_progress(quest_id)
		if quest and progress:
			var status := _get_progress_text(progress)
			quest_list.add_item("[IN PROGRESS] %s %s" % [quest.quest_name, status])
			displayed_quests.append(quest_id)

	# Add available daily quests
	for quest_id in daily:
		if quest_id in QuestManager.active_quests:
			continue  # Already shown above
		if quest_id in QuestManager.completed_quests:
			continue  # Already done today
		var quest = QuestManager.get_quest(quest_id)
		if quest:
			var topic: String = quest.topic if "topic" in quest else ""
			var difficulty_stars := "★".repeat(quest.difficulty) + "☆".repeat(5 - quest.difficulty)
			quest_list.add_item("[%s] %s  %s" % [topic, quest.quest_name, difficulty_stars])
			displayed_quests.append(quest_id)

	if displayed_quests.size() == 0:
		quest_list.add_item("All quests completed for today!")
		accept_button.disabled = true
	else:
		quest_list.select(0)
		_on_quest_selected(0)
		accept_button.disabled = false

	visible = true


func _get_progress_text(progress) -> String:
	var quest = progress.quest
	if quest.objectives.size() > 0:
		var target: int = quest.objectives[0].get("target", 1)
		var current: int = progress.objectives_progress[0] if progress.objectives_progress.size() > 0 else 0
		return "(%d/%d)" % [current, target]
	return ""


func _on_quest_selected(index: int) -> void:
	selected_index = index
	if index < displayed_quests.size():
		var quest_id := displayed_quests[index]
		var quest = QuestManager.get_quest(quest_id)
		if quest:
			var desc: String = str(quest.description)
			var obj_desc := ""
			if quest.objectives.size() > 0:
				obj_desc = quest.objectives[0].get("description", "")

			var topic: String = quest.topic if "topic" in quest else ""
			var understanding := QuestManager.get_understanding_score(current_category, topic)

			description_label.text = "%s\n\n%s\n\nTopic: %s\nUnderstanding: %d%%\nXP: %d | Gold: %d" % [
				desc,
				obj_desc,
				topic,
				int(understanding * 100),
				quest.base_xp,
				quest.base_gold
			]

			# Check if already active
			if quest_id in QuestManager.active_quests:
				accept_button.text = "In Progress"
				accept_button.disabled = true
				# Show complete button for active quests
				if complete_button:
					complete_button.visible = true
					complete_button.text = "Mark Complete"
			else:
				accept_button.text = "Accept Quest"
				accept_button.disabled = false
				# Hide complete button for non-active quests
				if complete_button:
					complete_button.visible = false

			quest_selected.emit(quest_id)


func _on_accept_pressed() -> void:
	if selected_index < displayed_quests.size():
		var quest_id := displayed_quests[selected_index]
		if QuestManager.start_quest(quest_id):
			quest_accepted.emit(quest_id)
			print("[QuestListPanel] Accepted quest: %s" % quest_id)
			# Refresh the list
			show_quests(current_category, title_label.text.replace("'s Quests", ""))


func _on_close_pressed() -> void:
	visible = false
	panel_closed.emit()


func _on_complete_pressed() -> void:
	"""Parent pressed 'Mark Complete' - open confirmation dialog."""
	if selected_index < displayed_quests.size():
		var quest_id := displayed_quests[selected_index]
		if quest_id in QuestManager.active_quests:
			quest_complete_requested.emit(quest_id)
			# Open the confirmation dialog
			if quest_complete_dialog:
				visible = false  # Hide quest list while dialog shows
				quest_complete_dialog.show_quest(quest_id)
			else:
				# Fallback: try to find it again
				quest_complete_dialog = get_tree().get_first_node_in_group("quest_complete_dialog")
				if quest_complete_dialog:
					visible = false
					quest_complete_dialog.show_quest(quest_id)
				else:
					push_warning("[QuestListPanel] QuestCompleteDialog not found!")


func _on_quest_confirmed(quest_id: String) -> void:
	"""Quest was confirmed complete by parent."""
	print("[QuestListPanel] Quest confirmed: %s" % quest_id)
	# Refresh the list to show updated state
	if current_category:
		var npc_name: String = title_label.text.replace("'s Quests", "")
		show_quests(current_category, npc_name)


func _input(event: InputEvent) -> void:
	if not visible:
		return

	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_ESCAPE:
				_on_close_pressed()
			KEY_UP:
				if selected_index > 0:
					quest_list.select(selected_index - 1)
					_on_quest_selected(selected_index - 1)
			KEY_DOWN:
				if selected_index < displayed_quests.size() - 1:
					quest_list.select(selected_index + 1)
					_on_quest_selected(selected_index + 1)
			KEY_ENTER, KEY_E:
				if not accept_button.disabled:
					_on_accept_pressed()
