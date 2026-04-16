extends CanvasLayer
class_name ShopUI
## Shop interface for buying items with gold

signal shop_closed

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/VBox/TitleBar/TitleLabel
@onready var gold_label: Label = $Panel/VBox/TitleBar/GoldLabel
@onready var category_tabs: TabContainer = $Panel/VBox/CategoryTabs
@onready var item_description: Label = $Panel/VBox/DescriptionPanel/DescriptionLabel
@onready var buy_button: Button = $Panel/VBox/ButtonRow/BuyButton
@onready var equip_button: Button = $Panel/VBox/ButtonRow/EquipButton
@onready var close_button: Button = $Panel/VBox/ButtonRow/CloseButton

var shop_manager: ShopManager
var selected_item_id := ""
var item_lists: Dictionary = {}  # Category -> ItemList


func _ready() -> void:
	visible = false
	add_to_group("shop_ui")
	add_to_group("ui_panels")

	# Find or create ShopManager
	shop_manager = get_node_or_null("/root/ShopManager")
	if not shop_manager:
		shop_manager = ShopManager.new()
		shop_manager.name = "ShopManager"
		get_tree().root.add_child(shop_manager)

	# Connect buttons
	buy_button.pressed.connect(_on_buy_pressed)
	equip_button.pressed.connect(_on_equip_pressed)
	close_button.pressed.connect(_on_close_pressed)

	# Connect shop manager signals
	shop_manager.item_purchased.connect(_on_item_purchased)
	shop_manager.purchase_failed.connect(_on_purchase_failed)

	# Setup category tabs
	_setup_category_tabs()


func _setup_category_tabs() -> void:
	"""Create tabs for each shop category."""
	# Clear existing tabs
	for child in category_tabs.get_children():
		child.queue_free()

	var categories := [
		{"name": "Colors", "category": ShopManager.Category.AVATAR},
		{"name": "Hats", "category": ShopManager.Category.HAT},
		{"name": "Pets", "category": ShopManager.Category.PET},
		{"name": "Effects", "category": ShopManager.Category.EFFECT},
		{"name": "Emotes", "category": ShopManager.Category.EMOTE},
	]

	for cat_data in categories:
		var scroll := ScrollContainer.new()
		scroll.name = cat_data.name
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var item_list := ItemList.new()
		item_list.name = "ItemList"
		item_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
		item_list.custom_minimum_size = Vector2(0, 200)
		item_list.item_selected.connect(_on_item_selected.bind(cat_data.category))

		scroll.add_child(item_list)
		category_tabs.add_child(scroll)

		item_lists[cat_data.category] = item_list


func show_shop() -> void:
	"""Open the shop."""
	visible = true
	_refresh_all_lists()
	_update_gold_display()
	_clear_selection()

	# Lock player movement
	if GameManager:
		GameManager.lock_player()


func hide_shop() -> void:
	"""Close the shop."""
	visible = false
	shop_closed.emit()

	# Unlock player movement
	if GameManager:
		GameManager.unlock_player()


func _refresh_all_lists() -> void:
	"""Refresh all item lists."""
	for category in item_lists:
		_refresh_list(category)


func _refresh_list(category: ShopManager.Category) -> void:
	"""Refresh a single category's item list."""
	var item_list: ItemList = item_lists[category]
	item_list.clear()

	var items := shop_manager.get_items_by_category(category)
	for item in items:
		var status := ""
		if item.owned:
			status = " [OWNED]"
		var text := "%s - %d gold%s" % [item.name, item.price, status]
		item_list.add_item(text)
		item_list.set_item_metadata(item_list.item_count - 1, item.id)


func _update_gold_display() -> void:
	"""Update the gold counter."""
	if GameManager:
		gold_label.text = "%d Gold" % GameManager.player_data.gold


func _clear_selection() -> void:
	"""Clear item selection."""
	selected_item_id = ""
	item_description.text = "Select an item to see details..."
	buy_button.disabled = true
	buy_button.text = "Buy"
	equip_button.visible = false


func _on_item_selected(index: int, category: ShopManager.Category) -> void:
	"""Handle item selection."""
	var item_list: ItemList = item_lists[category]
	selected_item_id = item_list.get_item_metadata(index)

	var item := shop_manager.get_item(selected_item_id)
	if item.is_empty():
		_clear_selection()
		return

	# Update description
	item_description.text = "%s\n\n%s\n\nPrice: %d gold" % [
		item.name,
		item.description,
		item.price
	]

	# Update buttons
	if item.owned:
		buy_button.text = "Owned"
		buy_button.disabled = true
		equip_button.visible = true
		# Check if equipped
		var is_equipped := _is_item_equipped(selected_item_id, category)
		equip_button.text = "Equipped" if is_equipped else "Equip"
		equip_button.disabled = is_equipped
	else:
		buy_button.text = "Buy (%d)" % item.price
		buy_button.disabled = not shop_manager.can_afford(selected_item_id)
		equip_button.visible = false


func _is_item_equipped(item_id: String, category: ShopManager.Category) -> bool:
	"""Check if an item is currently equipped."""
	match category:
		ShopManager.Category.AVATAR:
			return shop_manager.equipped_items.avatar_color == item_id
		ShopManager.Category.HAT:
			return shop_manager.equipped_items.hat == item_id
		ShopManager.Category.PET:
			return shop_manager.equipped_items.pet == item_id
		ShopManager.Category.EFFECT:
			return shop_manager.equipped_items.effect == item_id
	return false


func _on_buy_pressed() -> void:
	"""Handle buy button press."""
	if selected_item_id:
		shop_manager.purchase_item(selected_item_id)


func _on_equip_pressed() -> void:
	"""Handle equip button press."""
	if selected_item_id:
		shop_manager.equip_item(selected_item_id)
		# Refresh the current selection
		var item := shop_manager.get_item(selected_item_id)
		equip_button.text = "Equipped"
		equip_button.disabled = true


func _on_close_pressed() -> void:
	"""Handle close button press."""
	hide_shop()


func _on_item_purchased(item_id: String) -> void:
	"""Handle successful purchase."""
	_update_gold_display()
	_refresh_all_lists()
	# Re-select the purchased item to update buttons
	if item_id == selected_item_id:
		var item := shop_manager.get_item(item_id)
		_on_item_selected(0, item.category)


func _on_purchase_failed(reason: String) -> void:
	"""Handle failed purchase."""
	item_description.text += "\n\n[color=red]%s[/color]" % reason


func _input(event: InputEvent) -> void:
	if not visible:
		return

	if event.is_action_pressed("ui_cancel"):
		hide_shop()
		get_viewport().set_input_as_handled()
