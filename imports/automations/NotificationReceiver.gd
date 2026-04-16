extends Node
## NotificationReceiver - Listens for quest triggers from Home Assistant
## NOTE: This is an autoload singleton - access via NotificationReceiver global
## When HA triggers a scheduled quest via WebSocket events, this popups the quest UI
## even if the player wasn't actively questing

signal scheduled_quest_received(quest_id: String, source: String)
signal notification_dismissed()

const NOTIFICATION_DURATION := 10.0  # Seconds to show notification before auto-dismiss
const URGENT_FLASH_INTERVAL := 0.5  # Flash interval for urgent notifications

var ha_connector: Node
var quest_popup: Control
var is_notification_visible := false
var pending_quests: Array[Dictionary] = []  # Queue of pending quest notifications

var _flash_timer: Timer
var _auto_dismiss_timer: Timer


func _ready() -> void:
	_setup_timers()
	_connect_to_ha()
	_create_quest_popup()
	print("[NotificationReceiver] Ready - listening for HA quest triggers")


func _setup_timers() -> void:
	_flash_timer = Timer.new()
	_flash_timer.wait_time = URGENT_FLASH_INTERVAL
	_flash_timer.timeout.connect(_on_flash_timer)
	add_child(_flash_timer)

	_auto_dismiss_timer = Timer.new()
	_auto_dismiss_timer.one_shot = true
	_auto_dismiss_timer.timeout.connect(_on_auto_dismiss)
	add_child(_auto_dismiss_timer)


func _connect_to_ha() -> void:
	# Connect to HAConnector autoload
	call_deferred("_find_and_connect_ha")


func _find_and_connect_ha() -> void:
	# Try autoload first
	if has_node("/root/HAConnector"):
		ha_connector = get_node("/root/HAConnector")
	else:
		# Search scene tree
		ha_connector = _find_node_by_class(get_tree().root, "HAConnector")

	if ha_connector:
		# Connect to quest trigger signal from HAConnector
		if ha_connector.has_signal("quest_triggered"):
			ha_connector.quest_triggered.connect(_on_ha_quest_triggered)
			print("[NotificationReceiver] Connected to HAConnector quest_triggered signal")

		# Connect to scheduled quest signal for scheduled automations
		if ha_connector.has_signal("scheduled_quest_received"):
			ha_connector.scheduled_quest_received.connect(_on_ha_scheduled_quest)
			print("[NotificationReceiver] Connected to HAConnector scheduled_quest_received signal")
	else:
		push_warning("[NotificationReceiver] HAConnector not found - HA quest triggers disabled")


func _find_node_by_class(node: Node, class_name_str: String) -> Node:
	if node.get_class() == class_name_str:
		return node
	if node.get_script() and node.get_script().get_global_name() == class_name_str:
		return node
	for child in node.get_children():
		var found := _find_node_by_class(child, class_name_str)
		if found:
			return found
	return null


func _create_quest_popup() -> void:
	# Create a CanvasLayer for popup to always be on top
	var canvas_layer := CanvasLayer.new()
	canvas_layer.name = "NotificationLayer"
	canvas_layer.layer = 100  # High layer to be on top
	add_child(canvas_layer)

	quest_popup = _build_popup_ui()
	canvas_layer.add_child(quest_popup)
	quest_popup.visible = false


func _build_popup_ui() -> Control:
	var popup := PanelContainer.new()
	popup.name = "ScheduledQuestPopup"
	popup.set_anchors_preset(Control.PRESET_CENTER_TOP)
	popup.anchor_top = 0.1
	popup.anchor_bottom = 0.1
	popup.custom_minimum_size = Vector2(400, 180)
	popup.size = Vector2(400, 180)
	popup.position.x = -200  # Center offset

	# Style the panel
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.15, 0.25, 0.95)
	style.border_color = Color(0.3, 0.6, 1.0, 1.0)
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	style.shadow_size = 8
	popup.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 15)
	margin.add_theme_constant_override("margin_bottom", 15)
	popup.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# Header with icon and title
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	vbox.add_child(header)

	var icon_label := Label.new()
	icon_label.name = "IconLabel"
	icon_label.text = "🎯"  # Quest target icon
	icon_label.add_theme_font_size_override("font_size", 28)
	header.add_child(icon_label)

	var title := Label.new()
	title.name = "TitleLabel"
	title.text = "Scheduled Quest!"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4, 1.0))
	header.add_child(title)

	# Quest name
	var quest_name := Label.new()
	quest_name.name = "QuestNameLabel"
	quest_name.text = "Quest Name Here"
	quest_name.add_theme_font_size_override("font_size", 16)
	quest_name.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	vbox.add_child(quest_name)

	# Source info (from HA)
	var source := Label.new()
	source.name = "SourceLabel"
	source.text = "From: Home Assistant Schedule"
	source.add_theme_font_size_override("font_size", 12)
	source.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1.0))
	vbox.add_child(source)

	# Button row
	var button_row := HBoxContainer.new()
	button_row.alignment = BoxContainer.ALIGNMENT_CENTER
	button_row.add_theme_constant_override("separation", 20)
	vbox.add_child(button_row)

	var accept_btn := Button.new()
	accept_btn.name = "AcceptButton"
	accept_btn.text = "Accept Quest"
	accept_btn.custom_minimum_size = Vector2(120, 40)
	accept_btn.pressed.connect(_on_accept_pressed)
	button_row.add_child(accept_btn)

	var dismiss_btn := Button.new()
	dismiss_btn.name = "DismissButton"
	dismiss_btn.text = "Later"
	dismiss_btn.custom_minimum_size = Vector2(100, 40)
	dismiss_btn.pressed.connect(_on_dismiss_pressed)
	button_row.add_child(dismiss_btn)

	return popup


## Called when HAConnector receives a quest trigger from Home Assistant
func _on_ha_quest_triggered(quest_id: String) -> void:
	print("[NotificationReceiver] HA triggered quest: %s" % quest_id)

	# Queue the notification
	var notification := {
		"quest_id": quest_id,
		"source": "Home Assistant",
		"timestamp": Time.get_unix_time_from_system(),
		"urgent": false
	}

	_queue_notification(notification)


## Called when HAConnector receives a scheduled quest from Home Assistant automation
func _on_ha_scheduled_quest(quest_id: String, source: String, urgent: bool) -> void:
	print("[NotificationReceiver] HA scheduled quest: %s (source: %s, urgent: %s)" % [quest_id, source, urgent])

	# Queue the notification with full details
	var notification := {
		"quest_id": quest_id,
		"source": source,
		"timestamp": Time.get_unix_time_from_system(),
		"urgent": urgent
	}

	_queue_notification(notification)


## Receive scheduled quest notification from external source
func receive_scheduled_quest(quest_id: String, source: String = "Schedule", urgent: bool = false) -> void:
	var notification := {
		"quest_id": quest_id,
		"source": source,
		"timestamp": Time.get_unix_time_from_system(),
		"urgent": urgent
	}

	_queue_notification(notification)


func _queue_notification(notification: Dictionary) -> void:
	pending_quests.append(notification)

	# If no notification is showing, show this one
	if not is_notification_visible:
		_show_next_notification()


func _show_next_notification() -> void:
	if pending_quests.is_empty():
		is_notification_visible = false
		return

	var notification: Dictionary = pending_quests.pop_front()
	_display_notification(notification)


func _display_notification(notification: Dictionary) -> void:
	var quest_id: String = notification.get("quest_id", "")
	var source: String = notification.get("source", "Unknown")
	var urgent: bool = notification.get("urgent", false)

	# Get quest info from QuestManager
	var quest_name := "Unknown Quest"
	var quest = QuestManager.get_quest(quest_id) if QuestManager else null
	if quest:
		quest_name = quest.quest_name

	# Update popup UI
	var name_label := quest_popup.get_node("MarginContainer/VBoxContainer/QuestNameLabel")
	var source_label := quest_popup.get_node("MarginContainer/VBoxContainer/SourceLabel")

	if name_label:
		name_label.text = quest_name
	if source_label:
		source_label.text = "From: %s" % source

	# Store current quest_id for accept button
	quest_popup.set_meta("current_quest_id", quest_id)

	# Show popup with animation
	quest_popup.visible = true
	quest_popup.modulate.a = 0.0
	quest_popup.scale = Vector2(0.8, 0.8)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(quest_popup, "modulate:a", 1.0, 0.3)
	tween.tween_property(quest_popup, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BACK)

	is_notification_visible = true

	# Start auto-dismiss timer
	_auto_dismiss_timer.start(NOTIFICATION_DURATION)

	# Flash for urgent notifications
	if urgent:
		_flash_timer.start()

	# Play notification sound
	if EventBus and EventBus.has_signal("sfx_requested"):
		EventBus.emit_signal("sfx_requested", "notification", null)

	# Emit signal for other systems
	scheduled_quest_received.emit(quest_id, source)

	print("[NotificationReceiver] Showing notification for quest: %s" % quest_id)


func _on_accept_pressed() -> void:
	var quest_id: String = quest_popup.get_meta("current_quest_id", "")
	if quest_id == "":
		return

	# Stop timers
	_auto_dismiss_timer.stop()
	_flash_timer.stop()

	# Try to start the quest
	if QuestManager and QuestManager.has_method("start_quest"):
		var success := QuestManager.start_quest(quest_id)
		if success:
			print("[NotificationReceiver] Quest accepted: %s" % quest_id)
			# Show the quest list panel if available
			_show_quest_ui()
		else:
			push_warning("[NotificationReceiver] Failed to start quest: %s" % quest_id)

	_hide_notification()


func _on_dismiss_pressed() -> void:
	_auto_dismiss_timer.stop()
	_flash_timer.stop()
	_hide_notification()
	notification_dismissed.emit()


func _on_auto_dismiss() -> void:
	_flash_timer.stop()
	_hide_notification()
	notification_dismissed.emit()


func _hide_notification() -> void:
	var tween := create_tween()
	tween.tween_property(quest_popup, "modulate:a", 0.0, 0.2)
	await tween.finished

	quest_popup.visible = false
	is_notification_visible = false

	# Show next notification if any
	call_deferred("_show_next_notification")


func _on_flash_timer() -> void:
	if not is_notification_visible:
		_flash_timer.stop()
		return

	# Toggle border color for flash effect
	var panel: PanelContainer = quest_popup
	var style: StyleBoxFlat = panel.get_theme_stylebox("panel")
	if style.border_color.r > 0.5:
		style.border_color = Color(1.0, 0.4, 0.3, 1.0)  # Red flash
	else:
		style.border_color = Color(0.3, 0.6, 1.0, 1.0)  # Blue normal


func _show_quest_ui() -> void:
	# Try to show the quest list panel
	var quest_panels := get_tree().get_nodes_in_group("quest_list_panel")
	if quest_panels.size() > 0:
		var panel: Control = quest_panels[0]
		if panel.has_method("show_quests"):
			var quest_id: String = quest_popup.get_meta("current_quest_id", "")
			var quest = QuestManager.get_quest(quest_id) if QuestManager else null
			if quest:
				panel.show_quests(quest.category, "Quest Master")


## Manual trigger for testing
func trigger_test_notification(quest_id: String = "M001") -> void:
	receive_scheduled_quest(quest_id, "Test Trigger", false)


## Check if currently showing a notification
func is_showing_notification() -> bool:
	return is_notification_visible


## Get count of pending notifications
func get_pending_count() -> int:
	return pending_quests.size()


## Clear all pending notifications
func clear_pending() -> void:
	pending_quests.clear()
