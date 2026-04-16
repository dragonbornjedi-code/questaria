extends Control
class_name AvatarCreator
## Avatar customization screen - let Ezra design his character!

signal avatar_created(avatar_data: AvatarData)
signal cancelled

@onready var color_grid: GridContainer = $Panel/HBox/LeftPanel/ColorGrid
@onready var hair_options: HBoxContainer = $Panel/HBox/LeftPanel/HairOptions
@onready var preview_viewport: SubViewport = $Panel/HBox/RightPanel/PreviewViewport
@onready var preview_mesh: MeshInstance3D
@onready var color_label: Label = $Panel/HBox/LeftPanel/ColorLabel
@onready var hair_label: Label = $Panel/HBox/LeftPanel/HairLabel
@onready var done_button: Button = $Panel/HBox/RightPanel/DoneButton
@onready var randomize_button: Button = $Panel/HBox/RightPanel/RandomButton

var current_avatar := AvatarData.new()
var color_buttons: Array[Button] = []


func _ready() -> void:
	_setup_color_buttons()
	_setup_hair_buttons()

	if done_button:
		done_button.pressed.connect(_on_done_pressed)

	if randomize_button:
		randomize_button.pressed.connect(_on_randomize_pressed)

	# Initial preview
	_update_preview()


func _setup_color_buttons() -> void:
	"""Create color selection buttons."""
	if not color_grid:
		return

	# Clear existing
	for child in color_grid.get_children():
		child.queue_free()

	# Create button for each color
	for i in range(AvatarData.BodyColor.size()):
		var color_enum: AvatarData.BodyColor = i
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(60, 60)
		btn.text = ""

		# Set button color
		var color := AvatarData.get_body_color_value(color_enum)
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(8)
		btn.add_theme_stylebox_override("normal", style)

		# Pressed style
		var pressed_style := StyleBoxFlat.new()
		pressed_style.bg_color = color.lightened(0.2)
		pressed_style.set_corner_radius_all(8)
		pressed_style.border_width_bottom = 4
		pressed_style.border_width_top = 4
		pressed_style.border_width_left = 4
		pressed_style.border_width_right = 4
		pressed_style.border_color = Color.WHITE
		btn.add_theme_stylebox_override("pressed", pressed_style)
		btn.add_theme_stylebox_override("focus", pressed_style)

		btn.pressed.connect(_on_color_selected.bind(color_enum))
		color_grid.add_child(btn)
		color_buttons.append(btn)


func _setup_hair_buttons() -> void:
	"""Create hair style buttons."""
	if not hair_options:
		return

	for child in hair_options.get_children():
		child.queue_free()

	for i in range(AvatarData.HairStyle.size()):
		var hair_enum: AvatarData.HairStyle = i
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(80, 50)
		btn.text = AvatarData.get_hair_name(hair_enum)
		btn.pressed.connect(_on_hair_selected.bind(hair_enum))
		hair_options.add_child(btn)


func _on_color_selected(color: AvatarData.BodyColor) -> void:
	current_avatar.body_color = color
	if color_label:
		color_label.text = "Color: " + AvatarData.get_body_color_name(color)
	_update_preview()
	# Play sound
	if AudioManager:
		AudioManager.play_sfx("button_click")


func _on_hair_selected(hair: AvatarData.HairStyle) -> void:
	current_avatar.hair_style = hair
	if hair_label:
		hair_label.text = "Hair: " + AvatarData.get_hair_name(hair)
	_update_preview()
	if AudioManager:
		AudioManager.play_sfx("button_click")


func _update_preview() -> void:
	"""Update the 3D preview of the avatar."""
	if preview_mesh:
		var mat := preview_mesh.get_surface_override_material(0)
		if mat is StandardMaterial3D:
			mat.albedo_color = AvatarData.get_body_color_value(current_avatar.body_color)

	# TODO: Update hair mesh visibility based on hair_style


func _on_randomize_pressed() -> void:
	"""Pick random options - fun for kids!"""
	current_avatar.body_color = randi() % AvatarData.BodyColor.size()
	current_avatar.hair_style = randi() % AvatarData.HairStyle.size()

	if color_label:
		color_label.text = "Color: " + AvatarData.get_body_color_name(current_avatar.body_color)
	if hair_label:
		hair_label.text = "Hair: " + AvatarData.get_hair_name(current_avatar.hair_style)

	_update_preview()

	if AudioManager:
		AudioManager.play_sfx("teleport")


func _on_done_pressed() -> void:
	"""Save avatar and continue."""
	print("[AvatarCreator] Avatar created: %s" % AvatarData.get_body_color_name(current_avatar.body_color))

	# Save to GameManager
	if GameManager:
		GameManager.player_data.avatar = current_avatar.to_dict()

	avatar_created.emit(current_avatar)

	if AudioManager:
		AudioManager.play_sfx("quest_complete")


func _on_back_pressed() -> void:
	cancelled.emit()


func set_avatar_data(data: AvatarData) -> void:
	"""Load existing avatar data for editing."""
	current_avatar = data
	_update_preview()
	if color_label:
		color_label.text = "Color: " + AvatarData.get_body_color_name(current_avatar.body_color)
	if hair_label:
		hair_label.text = "Hair: " + AvatarData.get_hair_name(current_avatar.hair_style)
