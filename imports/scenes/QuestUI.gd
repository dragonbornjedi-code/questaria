extends CanvasLayer
class_name QuestUI
## Quest UI - Shows active quests, objectives, and completion popups
## Add to HUD or main UI scene

@export_group("References")
@export var quest_panel: Control
@export var quest_list: VBoxContainer
@export var notification_popup: Control
@export var completion_popup: Control

@export_group("Prefabs")
@export var quest_entry_scene: PackedScene
@export var objective_entry_scene: PackedScene

var _quest_entries: Dictionary = {}  # quest_id -> Control


func _ready() -> void:
	_setup_ui()

	# Connect to quest events
	QuestManager.quest_accepted.connect(_on_quest_accepted)
	QuestManager.quest_objective_updated.connect(_on_objective_updated)
	QuestManager.quest_completed.connect(_on_quest_completed)
	QuestManager.quest_failed.connect(_on_quest_failed)


func _setup_ui() -> void:
	# Create quest panel if not assigned
	if not quest_panel:
		quest_panel = PanelContainer.new()
		quest_panel.name = "QuestPanel"
		quest_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		quest_panel.position = Vector2(-220, 10)
		quest_panel.custom_minimum_size = Vector2(200, 100)
		add_child(quest_panel)

		var vbox := VBoxContainer.new()
		quest_panel.add_child(vbox)

		var title := Label.new()
		title.text = "Active Quests"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(title)

		quest_list = VBoxContainer.new()
		quest_list.name = "QuestList"
		vbox.add_child(quest_list)

	# Create notification popup if not assigned
	if not notification_popup:
		notification_popup = _create_notification_popup()
		add_child(notification_popup)
		notification_popup.visible = false

	# Create completion popup if not assigned
	if not completion_popup:
		completion_popup = _create_completion_popup()
		add_child(completion_popup)
		completion_popup.visible = false


func _create_notification_popup() -> Control:
	var popup := PanelContainer.new()
	popup.name = "NotificationPopup"
	popup.set_anchors_preset(Control.PRESET_CENTER_TOP)
	popup.position = Vector2(-150, 50)
	popup.custom_minimum_size = Vector2(300, 60)

	var label := Label.new()
	label.name = "Text"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	popup.add_child(label)

	return popup


func _create_completion_popup() -> Control:
	var popup := PanelContainer.new()
	popup.name = "CompletionPopup"
	popup.set_anchors_preset(Control.PRESET_CENTER)
	popup.custom_minimum_size = Vector2(350, 150)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	popup.add_child(vbox)

	var title := Label.new()
	title.name = "Title"
	title.text = "Quest Complete!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	vbox.add_child(title)

	var quest_name := Label.new()
	quest_name.name = "QuestName"
	quest_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(quest_name)

	var rewards := Label.new()
	rewards.name = "Rewards"
	rewards.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(rewards)

	return popup


func _on_quest_accepted(quest_id: String) -> void:
	var quest := QuestManager.get_quest(quest_id)
	if not quest:
		return

	# Add to quest list
	var entry := _create_quest_entry(quest)
	_quest_entries[quest_id] = entry
	quest_list.add_child(entry)

	# Show notification
	_show_notification("New Quest: %s" % quest.quest_name)


func _create_quest_entry(quest: Quest) -> Control:
	var container := VBoxContainer.new()
	container.name = quest.quest_id

	var title := Label.new()
	title.name = "Title"
	title.text = quest.quest_name
	title.add_theme_font_size_override("font_size", 14)
	container.add_child(title)

	# Add objectives
	for i in range(quest.objectives.size()):
		var obj_label := Label.new()
		obj_label.name = "Objective_%d" % i
		var obj_data: Dictionary = quest.objectives[i]
		obj_label.text = "  ○ %s (0/%d)" % [obj_data.description, obj_data.get("target", 1)]
		obj_label.add_theme_font_size_override("font_size", 12)
		container.add_child(obj_label)

	var sep := HSeparator.new()
	container.add_child(sep)

	return container


func _on_objective_updated(quest_id: String, obj_idx: int, current: int, target: int) -> void:
	if not quest_id in _quest_entries:
		return

	var entry: Control = _quest_entries[quest_id]
	var obj_label := entry.get_node_or_null("Objective_%d" % obj_idx)

	if obj_label and obj_label is Label:
		var quest := QuestManager.get_quest(quest_id)
		if quest and obj_idx < quest.objectives.size():
			var obj_data: Dictionary = quest.objectives[obj_idx]
			var complete := current >= target
			var marker := "●" if complete else "○"
			obj_label.text = "  %s %s (%d/%d)" % [marker, obj_data.description, current, target]


func _on_quest_completed(quest_id: String, rewards: Dictionary) -> void:
	var quest := QuestManager.get_quest(quest_id)
	if not quest:
		return

	# Remove from list
	if quest_id in _quest_entries:
		var entry := _quest_entries[quest_id]
		entry.queue_free()
		_quest_entries.erase(quest_id)

	# Show completion popup
	_show_completion(quest, rewards)


func _on_quest_failed(quest_id: String) -> void:
	# Remove from list
	if quest_id in _quest_entries:
		var entry := _quest_entries[quest_id]
		entry.queue_free()
		_quest_entries.erase(quest_id)

	_show_notification("Quest Failed!")


func _show_notification(text: String) -> void:
	var label := notification_popup.get_node_or_null("Text")
	if label and label is Label:
		label.text = text

	notification_popup.visible = true
	notification_popup.modulate.a = 1.0

	# Fade out after 3 seconds
	var tween := create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(notification_popup, "modulate:a", 0.0, 1.0)
	await tween.finished
	notification_popup.visible = false


func _show_completion(quest: Quest, rewards: Dictionary) -> void:
	var quest_name_label := completion_popup.get_node_or_null("VBoxContainer/QuestName")
	var rewards_label := completion_popup.get_node_or_null("VBoxContainer/Rewards")

	if quest_name_label and quest_name_label is Label:
		quest_name_label.text = quest.quest_name

	if rewards_label and rewards_label is Label:
		rewards_label.text = "+%d XP  +%d Gold" % [rewards.xp, rewards.gold]

	completion_popup.visible = true

	# Play celebration sound
	EventBus.emit_signal("sfx_requested", "quest_complete", null)

	# Hide after 4 seconds
	await get_tree().create_timer(4.0).timeout
	completion_popup.visible = false
