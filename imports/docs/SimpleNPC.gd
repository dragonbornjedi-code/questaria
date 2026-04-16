extends Area3D
## Simple NPC with basic dialogue
## Press E to interact when nearby

@export var npc_name := "Friendly Guide"
@export var dialogue_lines: Array[String] = [
	"Hello adventurer! Welcome to Ezra's Quest!",
	"Collect the golden coins to earn gold and XP!",
	"Jump on the platforms to find more treasures!",
	"Good luck on your adventure!"
]

var player_nearby := false
var current_line := 0
var is_talking := false

# UI references (set by scene or found automatically)
var dialogue_panel: Control
var dialogue_label: Label
var name_label: Label

signal dialogue_started
signal dialogue_ended

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	# Try to find dialogue UI
	await get_tree().process_frame
	dialogue_panel = get_tree().get_first_node_in_group("dialogue_panel")
	if dialogue_panel:
		name_label = dialogue_panel.get_node_or_null("NameLabel")
		dialogue_label = dialogue_panel.get_node_or_null("DialogueLabel")

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = true

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		if is_talking:
			end_dialogue()

func _input(event: InputEvent) -> void:
	if not player_nearby:
		return

	if event.is_action_pressed("interact") or (event is InputEventKey and event.pressed and event.keycode == KEY_E):
		if not is_talking:
			start_dialogue()
		else:
			advance_dialogue()

func start_dialogue() -> void:
	is_talking = true
	current_line = 0
	dialogue_started.emit()
	show_current_line()

func advance_dialogue() -> void:
	current_line += 1
	if current_line >= dialogue_lines.size():
		end_dialogue()
	else:
		show_current_line()

func end_dialogue() -> void:
	is_talking = false
	current_line = 0
	dialogue_ended.emit()
	if dialogue_panel:
		dialogue_panel.visible = false

func show_current_line() -> void:
	var line := dialogue_lines[current_line]
	print("[", npc_name, "]: ", line)

	if dialogue_panel:
		dialogue_panel.visible = true
		if name_label:
			name_label.text = npc_name
		if dialogue_label:
			dialogue_label.text = line
