extends Area3D
class_name QuestGiver
## NPC that gives quests from specific categories
## Press E to open quest list for this NPC's category

@export var npc_name := "Quest Giver"
@export var npc_title := ""  # Title shown under name
@export var npc_color := Color(0.8, 0.4, 0.8)
@export_enum("L", "M", "S", "T", "H", "LC", "PF", "YM", "GM", "FM", "ER", "SS", "SC", "MM", "HS", "SA", "MR", "TM", "VA", "MP")
var primary_category = "L"  # Can be string or int from enum
var category: String:  # Alias for primary_category
	get: return get_category_string()
	set(value): primary_category = value

# Convert enum index to category string
const CATEGORY_LOOKUP := ["L", "M", "S", "T", "H", "LC", "PF", "YM", "GM", "FM", "ER", "SS", "SC", "MM", "HS", "SA", "MR", "TM", "VA", "MP"]

func get_category_string() -> String:
	if primary_category is int:
		return CATEGORY_LOOKUP[primary_category] if primary_category < CATEGORY_LOOKUP.size() else "L"
	return str(primary_category)

@export var greeting := "Hello, adventurer!"
@export var quest_offer := "Press E to see my quests!"
@export var quest_complete := "Well done! Here's your reward!"
@export var no_quests := "No quests available right now."

var player_nearby := false
var interaction_state := "idle"  # idle, showing_list, turning_in

# UI references
var dialogue_panel: Control
var dialogue_label: Label
var name_label: Label
var quest_list_panel: QuestListPanel

signal quest_offered(quest_id: String)
signal quest_turned_in(quest_id: String)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	add_to_group("npcs")
	add_to_group("quest_givers")

	# Set mesh color if we have one
	var mesh := get_node_or_null("MeshInstance3D")
	if mesh and mesh.mesh:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = npc_color
		mesh.material_override = mat

	# Find UI elements
	await get_tree().process_frame
	_find_ui()

func _find_ui() -> void:
	dialogue_panel = get_tree().get_first_node_in_group("dialogue_panel")
	if dialogue_panel:
		# Try multiple structures - Minimal.tscn vs DialoguePanel.tscn
		name_label = dialogue_panel.get_node_or_null("NameLabel")
		dialogue_label = dialogue_panel.get_node_or_null("DialogueLabel")
		# Also try nested structure
		if not name_label:
			name_label = dialogue_panel.get_node_or_null("Panel/MarginContainer/VBox/NameLabel")
		if not dialogue_label:
			dialogue_label = dialogue_panel.get_node_or_null("Panel/MarginContainer/VBox/DialogueLabel")
		# Hide initially
		dialogue_panel.visible = false

	# Find quest list panel
	quest_list_panel = get_tree().get_first_node_in_group("quest_list_panel")
	if quest_list_panel:
		quest_list_panel.panel_closed.connect(_on_quest_list_closed)
		quest_list_panel.quest_accepted.connect(_on_quest_accepted)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		_show_greeting()

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		interaction_state = "idle"
		_hide_dialogue()

func _input(event: InputEvent) -> void:
	if not player_nearby:
		return

	# Don't process input if quest list is showing (it handles its own input)
	if interaction_state == "showing_list":
		return

	# Handle both keyboard E and "interact" action (for mobile)
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		_interact()
	elif event.is_action_pressed("interact"):
		_interact()

func _interact() -> void:
	# State machine for quest interaction
	match interaction_state:
		"showing_list":
			# Quest list handles its own input
			return

		"turning_in":
			# Complete the quest
			var my_category := get_category_string()
			for quest_id in QuestManager.active_quests.duplicate():
				var quest = QuestManager.get_quest(quest_id)
				if quest and quest.category == my_category:
					var progress = QuestManager.get_progress(quest_id)
					if progress and _is_quest_done(progress):
						_complete_quest(quest_id)
						interaction_state = "idle"
						return
			interaction_state = "idle"
			return

	# Default: idle state - check what to do
	var my_category := get_category_string()

	# Check if player has active quest from us to turn in
	for quest_id in QuestManager.active_quests:
		var quest = QuestManager.get_quest(quest_id)
		if quest and quest.category == my_category:
			var progress = QuestManager.get_progress(quest_id)
			if progress and _is_quest_done(progress):
				# Quest is complete - offer to turn in
				_show_message("%s\n\nQuest complete! Press E to claim reward!" % quest_complete)
				interaction_state = "turning_in"
				return

	# Show quest list panel with all daily quests for this category
	if quest_list_panel:
		_hide_dialogue()
		quest_list_panel.show_quests(my_category, npc_name)
		interaction_state = "showing_list"
		print("[QuestGiver] Showing quest list for category: %s" % my_category)
	else:
		_show_message("Quest panel not available!")

func _on_quest_list_closed() -> void:
	interaction_state = "idle"
	if player_nearby:
		_show_greeting()

func _on_quest_accepted(quest_id: String) -> void:
	quest_offered.emit(quest_id)
	print("[QuestGiver] Quest accepted from list: %s" % quest_id)

func _is_quest_done(progress) -> bool:
	var quest = progress.quest
	for i in range(quest.objectives.size()):
		var target: int = quest.objectives[i].get("target", 1)
		if progress.objectives_progress[i] < target:
			return false
	return true

func _complete_quest(quest_id: String) -> void:
	var quest = QuestManager.get_quest(quest_id)
	QuestManager.complete_quest(quest_id)

	_show_message("%s\n\n+%d XP\n+%d Gold" % [
		quest_complete,
		quest.get_final_xp(QuestManager.chaos_modifier),
		quest.get_final_gold(QuestManager.chaos_modifier)
	])
	quest_turned_in.emit(quest_id)

func _show_greeting() -> void:
	var my_category := get_category_string()
	var daily_count := QuestManager.get_daily_quests_for_category(my_category).size()
	var active_count := QuestManager.get_active_quests_for_category(my_category).size()

	var msg := "%s\n\n%s" % [greeting, quest_offer]
	if daily_count > 0 or active_count > 0:
		msg += "\n\nDaily quests: %d | Active: %d" % [daily_count, active_count]
	_show_message(msg)

func _show_message(text: String) -> void:
	if dialogue_panel:
		dialogue_panel.visible = true
		if name_label:
			name_label.text = npc_name
		if dialogue_label:
			dialogue_label.text = text
		print("[%s] %s" % [npc_name, text])

func _hide_dialogue() -> void:
	if dialogue_panel:
		dialogue_panel.visible = false
