extends CanvasLayer
class_name QuestCompleteDialog
## Parent confirmation dialog for completing quests
## Shows quest details and allows parent to confirm completion

signal quest_confirmed(quest_id: String)
signal dialog_closed

@onready var panel: PanelContainer = $CenterContainer/Panel
@onready var quest_name_label: Label = $CenterContainer/Panel/VBox/QuestName
@onready var quest_desc_label: Label = $CenterContainer/Panel/VBox/QuestDesc
@onready var rewards_label: Label = $CenterContainer/Panel/VBox/Rewards
@onready var confirm_button: Button = $CenterContainer/Panel/VBox/Buttons/ConfirmButton
@onready var cancel_button: Button = $CenterContainer/Panel/VBox/Buttons/CancelButton

var current_quest_id: String = ""
var current_quest: Resource = null


func _ready() -> void:
	visible = false
	add_to_group("quest_complete_dialog")
	confirm_button.pressed.connect(_on_confirm_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)

	# Allow clicking background to close
	$Background.gui_input.connect(_on_background_input)


func show_quest(quest_id: String) -> void:
	"""Show the confirmation dialog for a specific quest."""
	current_quest_id = quest_id
	current_quest = QuestManager.get_quest(quest_id)

	if not current_quest:
		push_error("[QuestCompleteDialog] Quest not found: %s" % quest_id)
		return

	# Populate dialog
	quest_name_label.text = current_quest.quest_name
	quest_desc_label.text = current_quest.description

	# Calculate rewards with chaos modifier
	var xp := current_quest.get_final_xp(QuestManager.chaos_modifier)
	var gold := current_quest.get_final_gold(QuestManager.chaos_modifier)
	rewards_label.text = "Rewards: +%d XP, +%d Gold" % [xp, gold]

	# Show dialog
	visible = true
	confirm_button.grab_focus()


func hide_dialog() -> void:
	visible = false
	current_quest_id = ""
	current_quest = null
	dialog_closed.emit()


func _on_confirm_pressed() -> void:
	if current_quest_id.is_empty():
		return

	# Mark quest as complete
	QuestManager.mark_quest_complete(current_quest_id)

	quest_confirmed.emit(current_quest_id)
	hide_dialog()


func _on_cancel_pressed() -> void:
	hide_dialog()


func _on_background_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			hide_dialog()


func _input(event: InputEvent) -> void:
	if not visible:
		return

	# Close on Escape
	if event.is_action_pressed("ui_cancel"):
		hide_dialog()
		get_viewport().set_input_as_handled()
