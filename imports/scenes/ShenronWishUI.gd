extends Control
class_name ShenronWishUI
## Shenron Wish Selection UI
## Epic menu for choosing your wish after summoning Shenron

signal wish_selected(wish_id: String)
signal wish_cancelled()

@export var legendary_color := Color(1.0, 0.84, 0.0)  # Gold
@export var epic_color := Color(0.6, 0.2, 0.8)  # Purple
@export var rare_color := Color(0.2, 0.4, 0.8)  # Blue

@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var shenron_message: Label = $Panel/VBox/ShenronMessage
@onready var wish_container: VBoxContainer = $Panel/VBox/ScrollContainer/WishContainer
@onready var confirm_button: Button = $Panel/VBox/HBox/ConfirmButton
@onready var cancel_button: Button = $Panel/VBox/HBox/CancelButton

var wish_buttons: Dictionary = {}  # wish_id -> Button
var selected_wish_id: String = ""


func _ready() -> void:
	_connect_signals()
	visible = false
	confirm_button.disabled = true


func _connect_signals() -> void:
	DragonBallSystem.shenron_summoned.connect(_on_shenron_summoned)

	if confirm_button:
		confirm_button.pressed.connect(_on_confirm_pressed)
	if cancel_button:
		cancel_button.pressed.connect(_on_cancel_pressed)


func _on_shenron_summoned() -> void:
	# Wait for cutscene intro
	await get_tree().create_timer(2.0).timeout
	show_wish_menu()


func show_wish_menu() -> void:
	visible = true

	# Clear previous wishes
	for child in wish_container.get_children():
		child.queue_free()
	wish_buttons.clear()
	selected_wish_id = ""
	confirm_button.disabled = true

	# Epic Shenron dialogue
	shenron_message.text = "I AM SHENRON, THE ETERNAL DRAGON!\nSTATE YOUR WISH, AND IT SHALL BE GRANTED!"

	# Animate text typing effect
	_animate_shenron_text()

	# Get available wishes
	var available_wishes := DragonBallSystem.get_available_wishes()

	if available_wishes.is_empty():
		shenron_message.text = "YOU HAVE ALREADY RECEIVED ALL WISHES.\nTHE DRAGON BALLS ARE MERELY DECORATIVE NOW."
		return

	# Sort by rarity: legendary first, then epic, then rare
	available_wishes.sort_custom(func(a, b):
		var rarity_order := {"legendary": 0, "epic": 1, "rare": 2}
		return rarity_order.get(a.rarity, 3) < rarity_order.get(b.rarity, 3)
	)

	# Create wish buttons
	for wish in available_wishes:
		var button := _create_wish_button(wish)
		wish_container.add_child(button)
		wish_buttons[wish.id] = button

	# Animate in
	modulate.a = 0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.5)


func _create_wish_button(wish: Dictionary) -> Button:
	var button := Button.new()
	button.name = wish.id
	button.custom_minimum_size = Vector2(400, 80)
	button.toggle_mode = true
	button.button_group = _get_or_create_button_group()

	# Container for wish info
	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Rarity indicator
	var rarity_panel := Panel.new()
	rarity_panel.custom_minimum_size = Vector2(10, 60)
	match wish.rarity:
		"legendary":
			rarity_panel.modulate = legendary_color
		"epic":
			rarity_panel.modulate = epic_color
		"rare":
			rarity_panel.modulate = rare_color
	hbox.add_child(rarity_panel)

	# Wish info
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var name_label := Label.new()
	name_label.text = wish.name
	name_label.add_theme_font_size_override("font_size", 18)
	match wish.rarity:
		"legendary":
			name_label.add_theme_color_override("font_color", legendary_color)
		"epic":
			name_label.add_theme_color_override("font_color", epic_color)
	vbox.add_child(name_label)

	var desc_label := Label.new()
	desc_label.text = wish.description
	desc_label.add_theme_font_size_override("font_size", 12)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	vbox.add_child(desc_label)

	var rarity_label := Label.new()
	rarity_label.text = "[%s]" % wish.rarity.to_upper()
	rarity_label.add_theme_font_size_override("font_size", 10)
	match wish.rarity:
		"legendary":
			rarity_label.add_theme_color_override("font_color", legendary_color)
		"epic":
			rarity_label.add_theme_color_override("font_color", epic_color)
		"rare":
			rarity_label.add_theme_color_override("font_color", rare_color)
	vbox.add_child(rarity_label)

	hbox.add_child(vbox)
	button.add_child(hbox)

	button.toggled.connect(_on_wish_toggled.bind(wish.id))

	return button


var _button_group: ButtonGroup = null


func _get_or_create_button_group() -> ButtonGroup:
	if _button_group == null:
		_button_group = ButtonGroup.new()
	return _button_group


func _on_wish_toggled(toggled: bool, wish_id: String) -> void:
	if toggled:
		selected_wish_id = wish_id
		confirm_button.disabled = false

		# Update Shenron's message
		var wish := DragonBallSystem.WISHES.get(wish_id, {})
		shenron_message.text = "YOU WISH FOR %s?\nIS THIS YOUR FINAL DECISION?" % wish.get("name", "UNKNOWN").to_upper()
	else:
		if selected_wish_id == wish_id:
			selected_wish_id = ""
			confirm_button.disabled = true


func _on_confirm_pressed() -> void:
	if selected_wish_id.is_empty():
		return

	# Disable UI during wish granting
	confirm_button.disabled = true
	cancel_button.disabled = true

	# Epic confirmation
	shenron_message.text = "YOUR WISH HAS BEEN GRANTED!\nFAREWELL..."

	# Animate Shenron leaving
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color(1, 1, 0, 1), 0.5)
	tween.tween_property(self, "modulate:a", 0.0, 1.0)

	await tween.finished

	# Actually grant the wish
	emit_signal("wish_selected", selected_wish_id)
	DragonBallSystem.make_wish(selected_wish_id)

	visible = false


func _on_cancel_pressed() -> void:
	shenron_message.text = "YOU DARE REFUSE MY POWER?\nVERY WELL... I SHALL WAIT."
	emit_signal("wish_cancelled")

	await get_tree().create_timer(1.5).timeout

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await tween.finished
	visible = false


func _animate_shenron_text() -> void:
	# Simple typewriter effect
	var full_text := shenron_message.text
	shenron_message.text = ""
	shenron_message.visible_characters = 0

	var tween := create_tween()
	tween.tween_property(shenron_message, "visible_ratio", 1.0, 2.0)


## Get wish type icon (for future use with actual icons)
func _get_wish_type_icon(wish_type: int) -> String:
	match wish_type:
		DragonBallSystem.WishType.SKIN:
			return "[SKIN]"
		DragonBallSystem.WishType.COMPANION:
			return "[PET]"
		DragonBallSystem.WishType.ABILITY:
			return "[POWER]"
		DragonBallSystem.WishType.MOUNT:
			return "[MOUNT]"
		DragonBallSystem.WishType.GOLD:
			return "[GOLD]"
		DragonBallSystem.WishType.XP_BOOST:
			return "[XP]"
		_:
			return "[???]"
