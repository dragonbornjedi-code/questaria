extends CanvasLayer
class_name RoutineQuestOverlay
## RoutineQuestOverlay - Popup for scheduled routine quests
## Shows when a routine quest is triggered via NotificationReceiver/Home Assistant
## Displays quest name, countdown timer for grace period, Accept/Start buttons

signal quest_accepted(quest_id: String)
signal quest_started(quest_id: String)
signal quest_snoozed(quest_id: String, snooze_minutes: int)
signal quest_dismissed(quest_id: String)
signal grace_period_expired(quest_id: String)

const DEFAULT_GRACE_PERIOD := 300.0  # 5 minutes default grace period
const SNOOZE_DURATION := 300.0  # 5 minutes snooze
const WARNING_THRESHOLD := 60.0  # Flash timer when under 1 minute
const CRITICAL_THRESHOLD := 30.0  # Critical color when under 30 seconds

@export var grace_period_seconds: float = DEFAULT_GRACE_PERIOD
@export var auto_hide_on_expire: bool = false
@export var play_sound_on_show: bool = true
@export var flash_when_urgent: bool = true

# Node references
@onready var dimmer: ColorRect = $Dimmer
@onready var panel: PanelContainer = $Panel
@onready var quest_name_label: Label = $Panel/MarginContainer/VBox/QuestNameLabel
@onready var description_label: Label = $Panel/MarginContainer/VBox/DescriptionLabel
@onready var timer_label: Label = $Panel/MarginContainer/VBox/TimerContainer/TimerLabel
@onready var grace_period_label: Label = $Panel/MarginContainer/VBox/GracePeriodLabel
@onready var source_label: Label = $Panel/MarginContainer/VBox/SourceLabel
@onready var accept_button: Button = $"Panel/MarginContainer/VBox/ButtonRow/AcceptButton"
@onready var start_button: Button = $"Panel/MarginContainer/VBox/ButtonRow/StartButton"
@onready var snooze_button: Button = $"Panel/MarginContainer/VBox/SnoozeRow/SnoozeButton"
@onready var dismiss_button: Button = $"Panel/MarginContainer/VBox/SnoozeRow/DismissButton"

var current_quest_id: String = ""
var current_quest_name: String = ""
var current_source: String = ""
var time_remaining: float = 0.0
var is_active: bool = false
var is_urgent: bool = false
var _flash_state: bool = false
var _notification_receiver: Node = null

# Style references for dynamic coloring
var _original_timer_color: Color
var _warning_color := Color(1.0, 0.8, 0.2, 1.0)
var _critical_color := Color(1.0, 0.3, 0.3, 1.0)


func _ready() -> void:
	_connect_buttons()
	_setup_styling()
	_connect_to_notification_receiver()
	hide_overlay()
	print("[RoutineQuestOverlay] Ready")


func _connect_buttons() -> void:
	accept_button.pressed.connect(_on_accept_pressed)
	start_button.pressed.connect(_on_start_pressed)
	snooze_button.pressed.connect(_on_snooze_pressed)
	dismiss_button.pressed.connect(_on_dismiss_pressed)


func _setup_styling() -> void:
	_original_timer_color = timer_label.get_theme_color("font_color")

	# Style the panel with a nice dark theme
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.14, 0.22, 0.98)
	style.border_color = Color(0.4, 0.6, 1.0, 1.0)
	style.set_border_width_all(3)
	style.set_corner_radius_all(15)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
	style.shadow_size = 12
	panel.add_theme_stylebox_override("panel", style)

	# Style accept button (green)
	var accept_style := StyleBoxFlat.new()
	accept_style.bg_color = Color(0.2, 0.6, 0.3, 1.0)
	accept_style.set_corner_radius_all(8)
	accept_button.add_theme_stylebox_override("normal", accept_style)

	var accept_hover := accept_style.duplicate()
	accept_hover.bg_color = Color(0.25, 0.7, 0.35, 1.0)
	accept_button.add_theme_stylebox_override("hover", accept_hover)

	# Style start button (blue)
	var start_style := StyleBoxFlat.new()
	start_style.bg_color = Color(0.2, 0.4, 0.7, 1.0)
	start_style.set_corner_radius_all(8)
	start_button.add_theme_stylebox_override("normal", start_style)

	var start_hover := start_style.duplicate()
	start_hover.bg_color = Color(0.25, 0.5, 0.8, 1.0)
	start_button.add_theme_stylebox_override("hover", start_hover)


func _connect_to_notification_receiver() -> void:
	# Try to find NotificationReceiver to integrate with it
	call_deferred("_find_notification_receiver")


func _find_notification_receiver() -> void:
	# Check autoload first
	if has_node("/root/NotificationReceiver"):
		_notification_receiver = get_node("/root/NotificationReceiver")
	else:
		# Search scene tree
		var receivers := get_tree().get_nodes_in_group("notification_receiver")
		if receivers.size() > 0:
			_notification_receiver = receivers[0]

	if _notification_receiver:
		# Connect to its signals if available
		if _notification_receiver.has_signal("scheduled_quest_received"):
			_notification_receiver.scheduled_quest_received.connect(_on_external_quest_received)
		print("[RoutineQuestOverlay] Connected to NotificationReceiver")


func _process(delta: float) -> void:
	if not is_active:
		return

	# Update countdown timer
	time_remaining -= delta
	if time_remaining <= 0:
		time_remaining = 0
		_on_grace_period_expired()

	_update_timer_display()
	_check_urgency()


func _update_timer_display() -> void:
	var minutes := int(time_remaining) / 60
	var seconds := int(time_remaining) % 60
	timer_label.text = "%d:%02d" % [minutes, seconds]


func _check_urgency() -> void:
	if time_remaining <= CRITICAL_THRESHOLD:
		timer_label.add_theme_color_override("font_color", _critical_color)
		if flash_when_urgent:
			_flash_panel()
	elif time_remaining <= WARNING_THRESHOLD:
		timer_label.add_theme_color_override("font_color", _warning_color)
	else:
		timer_label.add_theme_color_override("font_color", _original_timer_color)


func _flash_panel() -> void:
	_flash_state = not _flash_state
	var style: StyleBoxFlat = panel.get_theme_stylebox("panel")
	if _flash_state:
		style.border_color = Color(1.0, 0.4, 0.3, 1.0)
	else:
		style.border_color = Color(0.4, 0.6, 1.0, 1.0)


## Show the overlay for a routine quest
func show_routine_quest(quest_id: String, quest_name: String, source: String = "Schedule", grace_period: float = -1.0, urgent: bool = false) -> void:
	current_quest_id = quest_id
	current_quest_name = quest_name
	current_source = source
	is_urgent = urgent

	# Set grace period
	if grace_period > 0:
		time_remaining = grace_period
	else:
		time_remaining = grace_period_seconds

	# Update UI
	quest_name_label.text = quest_name
	source_label.text = "From: %s" % source

	# Set description based on urgency
	if urgent:
		description_label.text = "Urgent! This quest needs attention now!"
		grace_period_label.text = "Time to respond"
	else:
		description_label.text = "It's time for your scheduled quest!"
		grace_period_label.text = "Grace period remaining"

	_update_timer_display()

	# Show with animation
	_show_with_animation()

	is_active = true

	# Play notification sound
	if play_sound_on_show:
		_play_notification_sound()

	print("[RoutineQuestOverlay] Showing quest: %s (%s)" % [quest_id, quest_name])


func _show_with_animation() -> void:
	visible = true
	dimmer.modulate.a = 0.0
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.8, 0.8)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(dimmer, "modulate:a", 1.0, 0.25)
	tween.tween_property(panel, "modulate:a", 1.0, 0.3)
	tween.tween_property(panel, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BACK)


func hide_overlay() -> void:
	is_active = false

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(dimmer, "modulate:a", 0.0, 0.2)
	tween.tween_property(panel, "modulate:a", 0.0, 0.2)
	tween.tween_property(panel, "scale", Vector2(0.9, 0.9), 0.2)
	await tween.finished

	visible = false

	# Reset timer color
	timer_label.add_theme_color_override("font_color", _original_timer_color)


func _play_notification_sound() -> void:
	# Request sound through EventBus if available
	if EventBus and EventBus.has_signal("sfx_requested"):
		EventBus.emit_signal("sfx_requested", "routine_notification", null)


func _on_accept_pressed() -> void:
	print("[RoutineQuestOverlay] Quest accepted: %s" % current_quest_id)

	# Try to accept/queue the quest via QuestManager
	if QuestManager and QuestManager.has_method("start_quest"):
		QuestManager.start_quest(current_quest_id)

	quest_accepted.emit(current_quest_id)
	hide_overlay()


func _on_start_pressed() -> void:
	print("[RoutineQuestOverlay] Quest started immediately: %s" % current_quest_id)

	# Start quest and show quest UI
	if QuestManager and QuestManager.has_method("start_quest"):
		QuestManager.start_quest(current_quest_id)

	# Try to show quest tracking UI
	_show_quest_tracking_ui()

	quest_started.emit(current_quest_id)
	hide_overlay()


func _on_snooze_pressed() -> void:
	var snooze_minutes := int(SNOOZE_DURATION / 60)
	print("[RoutineQuestOverlay] Quest snoozed for %d minutes: %s" % [snooze_minutes, current_quest_id])

	quest_snoozed.emit(current_quest_id, snooze_minutes)
	hide_overlay()

	# Schedule re-show after snooze period
	var snooze_timer := get_tree().create_timer(SNOOZE_DURATION)
	snooze_timer.timeout.connect(_on_snooze_complete)


func _on_snooze_complete() -> void:
	# Re-show the overlay after snooze
	if current_quest_id != "":
		show_routine_quest(current_quest_id, current_quest_name, current_source, grace_period_seconds, false)


func _on_dismiss_pressed() -> void:
	print("[RoutineQuestOverlay] Quest dismissed: %s" % current_quest_id)
	quest_dismissed.emit(current_quest_id)
	hide_overlay()


func _on_grace_period_expired() -> void:
	print("[RoutineQuestOverlay] Grace period expired for: %s" % current_quest_id)
	grace_period_expired.emit(current_quest_id)

	if auto_hide_on_expire:
		hide_overlay()
	else:
		# Keep showing but update UI to show expired
		grace_period_label.text = "Grace period EXPIRED!"
		grace_period_label.add_theme_color_override("font_color", _critical_color)
		timer_label.text = "0:00"


func _on_external_quest_received(quest_id: String, source: String) -> void:
	# Triggered by NotificationReceiver when a scheduled quest comes in
	var quest_name := "Unknown Quest"

	# Try to get quest details from QuestManager
	if QuestManager and QuestManager.has_method("get_quest"):
		var quest = QuestManager.get_quest(quest_id)
		if quest:
			quest_name = quest.quest_name

	show_routine_quest(quest_id, quest_name, source)


func _show_quest_tracking_ui() -> void:
	# Try to open quest tracking/list panel
	var quest_panels := get_tree().get_nodes_in_group("quest_list_panel")
	if quest_panels.size() > 0:
		var panel_node: Control = quest_panels[0]
		if panel_node.has_method("show_quests"):
			# Get quest category for filtering
			var quest = QuestManager.get_quest(current_quest_id) if QuestManager else null
			if quest:
				panel_node.show_quests(quest.category, "Routine Quest")


## Check if overlay is currently visible
func is_showing() -> bool:
	return is_active


## Get the current quest ID being displayed
func get_current_quest() -> String:
	return current_quest_id


## Get remaining time in seconds
func get_time_remaining() -> float:
	return time_remaining


## Extend the grace period by additional seconds
func extend_grace_period(additional_seconds: float) -> void:
	time_remaining += additional_seconds
	_update_timer_display()
	print("[RoutineQuestOverlay] Grace period extended by %d seconds" % int(additional_seconds))


## Static helper to show overlay from anywhere
static func show_quest(quest_id: String, quest_name: String, source: String = "Schedule") -> void:
	var overlays := Engine.get_main_loop().root.get_tree().get_nodes_in_group("routine_overlay")
	if overlays.size() > 0:
		var overlay: RoutineQuestOverlay = overlays[0]
		overlay.show_routine_quest(quest_id, quest_name, source)
	else:
		push_warning("[RoutineQuestOverlay] No overlay instance found in scene")
