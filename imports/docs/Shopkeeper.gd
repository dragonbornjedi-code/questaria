extends Area3D
class_name Shopkeeper
## NPC that opens the gold shop when interacted with

@export var npc_name := "Goldie the Merchant"
@export var npc_color := Color(1.0, 0.85, 0.0)  # Gold color
@export var greeting := "Welcome to my shop! I have wonderful treasures!"
@export var shop_prompt := "Press E to browse my wares!"
@export var farewell := "Come back soon with more gold!"

var player_nearby := false
var shop_ui: ShopUI

# UI references
var dialogue_panel: Control
var dialogue_label: Label
var name_label: Label


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	add_to_group("npcs")
	add_to_group("shopkeepers")

	# Set mesh color to gold
	var mesh := get_node_or_null("MeshInstance3D")
	if mesh and mesh.mesh:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = npc_color
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.8, 0.0)
		mat.emission_energy_multiplier = 0.3
		mesh.material_override = mat

	# Find UI elements
	await get_tree().process_frame
	_find_ui()


func _find_ui() -> void:
	dialogue_panel = get_tree().get_first_node_in_group("dialogue_panel")
	if dialogue_panel:
		name_label = dialogue_panel.get_node_or_null("NameLabel")
		dialogue_label = dialogue_panel.get_node_or_null("DialogueLabel")
		if not name_label:
			name_label = dialogue_panel.get_node_or_null("Panel/MarginContainer/VBox/NameLabel")
		if not dialogue_label:
			dialogue_label = dialogue_panel.get_node_or_null("Panel/MarginContainer/VBox/DialogueLabel")
		dialogue_panel.visible = false

	# Find shop UI
	shop_ui = get_tree().get_first_node_in_group("shop_ui")
	if shop_ui:
		shop_ui.shop_closed.connect(_on_shop_closed)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		_show_greeting()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		_hide_dialogue()


func _input(event: InputEvent) -> void:
	if not player_nearby:
		return

	# Don't process if shop is open
	if shop_ui and shop_ui.visible:
		return

	# Handle both keyboard E and "interact" action
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		_open_shop()
	elif event.is_action_pressed("interact"):
		_open_shop()


func _open_shop() -> void:
	if shop_ui:
		_hide_dialogue()
		shop_ui.show_shop()
		print("[Shopkeeper] Opening shop!")
	else:
		_show_message("Shop is closed for repairs!")


func _on_shop_closed() -> void:
	if player_nearby:
		_show_message(farewell)


func _show_greeting() -> void:
	var gold := 0
	if GameManager:
		gold = GameManager.player_data.gold

	var msg := "%s\n\n%s\n\nYour gold: %d" % [greeting, shop_prompt, gold]
	_show_message(msg)


func _show_message(text: String) -> void:
	if dialogue_panel:
		dialogue_panel.visible = true
		if name_label:
			name_label.text = npc_name
		if dialogue_label:
			dialogue_label.text = text


func _hide_dialogue() -> void:
	if dialogue_panel:
		dialogue_panel.visible = false
