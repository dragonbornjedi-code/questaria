extends Control
class_name CraftingUI
## Crafting UI - Visual recipe book with educational elements
## No confusing grids - just pick what you want to make!

signal recipe_selected(recipe_id: String)
signal craft_requested(recipe_id: String)
signal station_changed(station_type: int)

@export_category("Layout")
@export var recipe_list: VBoxContainer
@export var recipe_detail_panel: Control
@export var materials_list: VBoxContainer
@export var craft_button: Button
@export var progress_bar: ProgressBar

@export_category("Recipe Detail")
@export var recipe_icon: TextureRect
@export var recipe_name_label: Label
@export var recipe_description: RichTextLabel
@export var difficulty_stars: HBoxContainer
@export var craft_time_label: Label
@export var educational_tip_panel: Panel
@export var tip_label: RichTextLabel

@export_category("Station Tabs")
@export var station_tabs: TabContainer
@export var workbench_tab: Control
@export var forge_tab: Control
@export var alchemy_tab: Control
@export var kitchen_tab: Control

@export_category("Mini-Game")
@export var minigame_panel: Control
@export var minigame_area: Control

## Templates
@export var recipe_item_scene: PackedScene
@export var material_item_scene: PackedScene

## References
var crafting_system: CraftingSystem
var inventory: Dictionary = {}

## State
var current_station: CraftingSystem.StationType = CraftingSystem.StationType.WORKBENCH
var selected_recipe_id: String = ""
var is_crafting: bool = false


func _ready() -> void:
	# Get crafting system reference
	crafting_system = get_node_or_null("/root/CraftingSystem")

	# Connect signals
	if crafting_system:
		crafting_system.recipe_discovered.connect(_on_recipe_discovered)
		crafting_system.crafting_started.connect(_on_crafting_started)
		crafting_system.crafting_completed.connect(_on_crafting_completed)
		crafting_system.crafting_failed.connect(_on_crafting_failed)

	if craft_button:
		craft_button.pressed.connect(_on_craft_pressed)

	# Set up station tabs
	if station_tabs:
		station_tabs.tab_changed.connect(_on_station_tab_changed)

	# Initially hidden
	visible = false


## Open crafting UI for a specific station
func open(station: CraftingSystem.StationType) -> void:
	current_station = station
	visible = true

	# Get player inventory
	_refresh_inventory()

	# Switch to correct tab
	if station_tabs:
		station_tabs.current_tab = station

	# Populate recipe list
	_populate_recipes()

	# Clear detail panel
	_clear_detail()

	# Pause game
	get_tree().paused = true


## Close crafting UI
func close() -> void:
	visible = false
	get_tree().paused = false


func _refresh_inventory() -> void:
	# Get inventory from player/game manager
	inventory = GameManager.get_inventory()


func _populate_recipes() -> void:
	if not recipe_list or not crafting_system:
		return

	# Clear existing items
	for child in recipe_list.get_children():
		child.queue_free()

	# Get recipes for current station
	var recipes := crafting_system.get_discovered_recipes_for_station(current_station)

	# Create recipe items
	for recipe in recipes:
		var item := _create_recipe_item(recipe)
		recipe_list.add_child(item)


func _create_recipe_item(recipe: Dictionary) -> Control:
	var item: Control

	if recipe_item_scene:
		item = recipe_item_scene.instantiate()
	else:
		# Create simple item
		item = Button.new()
		item.text = recipe.name
		item.custom_minimum_size = Vector2(200, 50)

	# Set up item data
	item.set_meta("recipe_id", recipe.id)

	# Check if craftable
	var can_craft := crafting_system.can_craft(recipe.id, inventory)
	if can_craft.can_craft:
		item.modulate = Color.WHITE
	else:
		item.modulate = Color(0.6, 0.6, 0.6)  # Greyed out

	# Connect click
	if item is Button:
		item.pressed.connect(_on_recipe_item_pressed.bind(recipe.id))
	elif item.has_signal("gui_input"):
		item.gui_input.connect(_on_recipe_item_input.bind(recipe.id))

	return item


func _on_recipe_item_pressed(recipe_id: String) -> void:
	_select_recipe(recipe_id)


func _on_recipe_item_input(event: InputEvent, recipe_id: String) -> void:
	if event is InputEventMouseButton and event.pressed:
		_select_recipe(recipe_id)


func _select_recipe(recipe_id: String) -> void:
	selected_recipe_id = recipe_id
	emit_signal("recipe_selected", recipe_id)
	_show_recipe_detail(recipe_id)


func _show_recipe_detail(recipe_id: String) -> void:
	var recipe := crafting_system.get_recipe(recipe_id)
	if recipe.is_empty():
		return

	if recipe_detail_panel:
		recipe_detail_panel.visible = true

	# Name
	if recipe_name_label:
		recipe_name_label.text = recipe.name

	# Description
	if recipe_description:
		recipe_description.text = recipe.description

	# Difficulty stars
	if difficulty_stars:
		_show_difficulty(recipe.difficulty)

	# Craft time
	if craft_time_label:
		craft_time_label.text = "Time: %.1fs" % recipe.craft_time

	# Materials list
	_populate_materials(recipe)

	# Educational tip
	if educational_tip_panel and tip_label:
		if recipe.has("educational_tip"):
			educational_tip_panel.visible = true
			tip_label.text = "[color=yellow]" + recipe.educational_tip + "[/color]"
		else:
			educational_tip_panel.visible = false

	# Update craft button
	_update_craft_button(recipe_id)


func _show_difficulty(difficulty: CraftingSystem.Difficulty) -> void:
	if not difficulty_stars:
		return

	var star_count := difficulty + 1  # 1-4 stars

	for i in difficulty_stars.get_child_count():
		var star := difficulty_stars.get_child(i) as TextureRect
		if star:
			star.modulate = Color.GOLD if i < star_count else Color.GRAY


func _populate_materials(recipe: Dictionary) -> void:
	if not materials_list:
		return

	# Clear existing
	for child in materials_list.get_children():
		child.queue_free()

	# Add materials
	for material_id in recipe.materials.keys():
		var required: int = recipe.materials[material_id]
		var have: int = inventory.get(material_id, 0)

		var item := _create_material_item(material_id, have, required)
		materials_list.add_child(item)


func _create_material_item(material_id: String, have: int, required: int) -> Control:
	var item: Control

	if material_item_scene:
		item = material_item_scene.instantiate()
		# Set data on item
		if item.has_method("setup"):
			item.setup(material_id, have, required)
	else:
		# Simple label
		var hbox := HBoxContainer.new()

		var name_label := Label.new()
		name_label.text = material_id.replace("_", " ").capitalize()
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(name_label)

		var count_label := Label.new()
		count_label.text = "%d/%d" % [have, required]
		count_label.modulate = Color.GREEN if have >= required else Color.RED
		hbox.add_child(count_label)

		item = hbox

	return item


func _update_craft_button(recipe_id: String) -> void:
	if not craft_button:
		return

	var can_craft := crafting_system.can_craft(recipe_id, inventory)

	craft_button.disabled = not can_craft.can_craft or is_crafting

	if can_craft.can_craft:
		craft_button.text = "CRAFT!"
	else:
		craft_button.text = can_craft.reason


func _clear_detail() -> void:
	selected_recipe_id = ""

	if recipe_detail_panel:
		recipe_detail_panel.visible = false


func _on_craft_pressed() -> void:
	if selected_recipe_id.is_empty() or is_crafting:
		return

	emit_signal("craft_requested", selected_recipe_id)

	# Start crafting through system
	crafting_system.start_crafting(selected_recipe_id, inventory)


func _on_crafting_started(recipe_id: String) -> void:
	if recipe_id != selected_recipe_id:
		return

	is_crafting = true

	if craft_button:
		craft_button.text = "Crafting..."
		craft_button.disabled = true

	# Show progress bar
	if progress_bar:
		progress_bar.visible = true
		_start_progress_update()

	# Show mini-game if applicable
	_maybe_start_minigame(recipe_id)


func _start_progress_update() -> void:
	while is_crafting and crafting_system:
		var progress := crafting_system.get_crafting_progress(selected_recipe_id)
		if progress_bar:
			progress_bar.value = progress * 100

		await get_tree().create_timer(0.05).timeout


func _on_crafting_completed(recipe_id: String) -> void:
	is_crafting = false

	if progress_bar:
		progress_bar.visible = false

	# Refresh inventory and UI
	_refresh_inventory()
	_populate_recipes()

	if recipe_id == selected_recipe_id:
		_show_recipe_detail(recipe_id)

	# Show success animation
	_show_craft_success()


func _on_crafting_failed(recipe_id: String, reason: String) -> void:
	is_crafting = false

	if progress_bar:
		progress_bar.visible = false

	# Show error
	EventBus.emit_signal("notification", reason, "error")

	_update_craft_button(selected_recipe_id)


func _show_craft_success() -> void:
	# Play success animation/sound
	EventBus.emit_signal("sfx_requested", "craft_success", Vector3.ZERO)

	# Flash the craft button green
	if craft_button:
		var original_color := craft_button.modulate
		craft_button.modulate = Color.GREEN
		await get_tree().create_timer(0.3).timeout
		craft_button.modulate = original_color


func _on_station_tab_changed(tab_index: int) -> void:
	current_station = tab_index as CraftingSystem.StationType
	emit_signal("station_changed", current_station)
	_populate_recipes()
	_clear_detail()


func _on_recipe_discovered(recipe_id: String) -> void:
	# Refresh if viewing the station for this recipe
	var recipe := crafting_system.get_recipe(recipe_id)
	if recipe.station == current_station:
		_populate_recipes()


## Optional mini-game for crafting (Fine Motor skill practice)
func _maybe_start_minigame(recipe_id: String) -> void:
	var recipe := crafting_system.get_recipe(recipe_id)

	# Only show mini-game for harder recipes
	if recipe.difficulty < CraftingSystem.Difficulty.MEDIUM:
		return

	if minigame_panel:
		minigame_panel.visible = true
		# Start appropriate mini-game based on station
		match recipe.station:
			CraftingSystem.StationType.FORGE:
				_start_hammer_minigame()
			CraftingSystem.StationType.ALCHEMY:
				_start_mixing_minigame()
			CraftingSystem.StationType.TAILORING:
				_start_tracing_minigame()


func _start_hammer_minigame() -> void:
	# Tap at right time - rhythm game
	pass  # TODO: Implement


func _start_mixing_minigame() -> void:
	# Stir in circles - drawing game
	pass  # TODO: Implement


func _start_tracing_minigame() -> void:
	# Trace a pattern - fine motor
	pass  # TODO: Implement


func _input(event: InputEvent) -> void:
	if not visible:
		return

	# Close on escape/back
	if event.is_action_pressed("ui_cancel"):
		close()
