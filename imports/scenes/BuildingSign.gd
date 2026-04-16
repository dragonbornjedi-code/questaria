extends Node3D
class_name BuildingSign
## Floating 3D sign above buildings showing the building name
## Creates a billboard-style label that always faces the camera

@export var sign_text := "Building"
@export var category_code := ""
@export var text_color := Color.WHITE
@export var outline_color := Color.BLACK
@export var sign_height := 8.0  # Height above building

var label_3d: Label3D
var camera: Camera3D


func _ready() -> void:
	_create_sign()

	# Find camera for billboard effect
	await get_tree().process_frame
	camera = get_viewport().get_camera_3d()


func _create_sign() -> void:
	# Create main label
	label_3d = Label3D.new()
	label_3d.name = "SignLabel"
	label_3d.text = sign_text
	label_3d.font_size = 72
	label_3d.pixel_size = 0.01
	label_3d.modulate = text_color
	label_3d.outline_modulate = outline_color
	label_3d.outline_size = 8
	label_3d.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label_3d.no_depth_test = true  # Always visible
	label_3d.position = Vector3(0, sign_height, 0)

	add_child(label_3d)

	# Add category code underneath if provided
	if not category_code.is_empty():
		var code_label := Label3D.new()
		code_label.name = "CategoryCode"
		code_label.text = "[%s]" % category_code
		code_label.font_size = 48
		code_label.pixel_size = 0.01
		code_label.modulate = Color(0.8, 0.8, 1.0, 0.8)
		code_label.outline_modulate = outline_color
		code_label.outline_size = 4
		code_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		code_label.no_depth_test = true
		code_label.position = Vector3(0, sign_height - 1.0, 0)

		add_child(code_label)


func set_sign_text(text: String) -> void:
	sign_text = text
	if label_3d:
		label_3d.text = text


func set_category(code: String) -> void:
	category_code = code


func set_text_color(color: Color) -> void:
	text_color = color
	if label_3d:
		label_3d.modulate = color
