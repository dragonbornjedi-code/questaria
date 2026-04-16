extends Node3D
class_name PlaceholderCharacter
## Placeholder character with customizable colors
## Use until real 3D models are available

@export var body_color := Color(0.3, 0.5, 0.8)  # Blue default
@export var head_color := Color(1.0, 0.85, 0.7)  # Skin tone
@export var eye_color := Color(0.1, 0.1, 0.1)  # Dark eyes
@export var limb_color := Color(0.3, 0.5, 0.8)  # Match body

@export_group("Character Type Colors")
@export var use_preset := false
@export_enum("Player", "Literacy", "Math", "Science", "Technology", "History",
	"Language", "Fitness", "Yoga", "GrossMotor", "FineMotor", "Emotional",
	"Social", "SelfCare", "Meditation", "Household", "Safety", "Money",
	"Time", "Arts", "Music", "Shopkeeper") var character_preset := 0

# Category color presets matching NPC themes
const CATEGORY_COLORS := {
	0: Color(0.2, 0.6, 1.0),    # Player - Blue
	1: Color(0.8, 0.2, 0.1),    # Literacy - Red (Ignavarr Dragon)
	2: Color(0.5, 0.2, 0.8),    # Math - Purple (Numerius Wizard)
	3: Color(0.2, 0.8, 0.3),    # Science - Green (Nova Explorer)
	4: Color(0.6, 0.6, 0.7),    # Technology - Silver (Circuit Robot)
	5: Color(0.6, 0.4, 0.2),    # History - Brown (Elder Chronos)
	6: Color(0.2, 0.8, 0.8),    # Language - Cyan (Echo Parrot)
	7: Color(1.0, 0.5, 0.0),    # Fitness - Orange (Titan Champion)
	8: Color(0.9, 0.7, 0.9),    # Yoga - Pink (Lotus Monk)
	9: Color(0.9, 0.4, 0.1),    # Gross Motor - Orange-Red (Rex Athlete)
	10: Color(0.7, 0.5, 0.3),   # Fine Motor - Tan (Patches Tailor)
	11: Color(1.0, 0.8, 0.2),   # Emotional - Yellow (Harmony Counselor)
	12: Color(0.4, 0.7, 1.0),   # Social - Light Blue (Buddy Friend)
	13: Color(0.8, 0.9, 1.0),   # Self-Care - White-Blue (Sparkle Hygienist)
	14: Color(0.6, 0.3, 0.6),   # Meditation - Deep Purple (Zen Master)
	15: Color(0.5, 0.7, 0.4),   # Household - Sage Green (Home Helper)
	16: Color(0.8, 0.1, 0.1),   # Safety - Red (Guardian Shield)
	17: Color(1.0, 0.84, 0.0),  # Money - Gold (Goldsworth Treasurer)
	18: Color(0.3, 0.3, 0.5),   # Time - Navy (Clocksworth)
	19: Color(1.0, 0.4, 0.6),   # Arts - Pink (Palette Artist)
	20: Color(0.9, 0.3, 0.9),   # Music - Magenta (Melody Musician)
	21: Color(0.8, 0.6, 0.2),   # Shopkeeper - Bronze
}


func _ready() -> void:
	if use_preset:
		_apply_preset()
	else:
		_apply_colors()


func _apply_preset() -> void:
	if character_preset in CATEGORY_COLORS:
		body_color = CATEGORY_COLORS[character_preset]
		limb_color = body_color.darkened(0.2)
	_apply_colors()


func _apply_colors() -> void:
	var body := get_node_or_null("Root/Body")
	var head := get_node_or_null("Root/Head")
	var left_eye := get_node_or_null("Root/Head/LeftEye")
	var right_eye := get_node_or_null("Root/Head/RightEye")
	var left_arm := get_node_or_null("Root/LeftArm")
	var right_arm := get_node_or_null("Root/RightArm")
	var left_leg := get_node_or_null("Root/LeftLeg")
	var right_leg := get_node_or_null("Root/RightLeg")

	_set_mesh_color(body, body_color)
	_set_mesh_color(head, head_color)
	_set_mesh_color(left_eye, eye_color)
	_set_mesh_color(right_eye, eye_color)
	_set_mesh_color(left_arm, limb_color)
	_set_mesh_color(right_arm, limb_color)
	_set_mesh_color(left_leg, limb_color)
	_set_mesh_color(right_leg, limb_color)


func _set_mesh_color(mesh_instance: MeshInstance3D, color: Color) -> void:
	if not mesh_instance:
		return

	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_instance.material_override = mat


## Set all colors at once
func set_character_colors(body: Color, head: Color = Color(-1, -1, -1), limbs: Color = Color(-1, -1, -1)) -> void:
	body_color = body
	if head.r >= 0:
		head_color = head
	if limbs.r >= 0:
		limb_color = limbs
	else:
		limb_color = body.darkened(0.2)
	_apply_colors()


## Set from category code (L, M, S, etc.)
func set_from_category(category_code: String) -> void:
	var preset_map := {
		"L": 1, "M": 2, "S": 3, "T": 4, "H": 5, "LC": 6,
		"PF": 7, "YM": 8, "GM": 9, "FM": 10, "ER": 11, "SS": 12,
		"SC": 13, "MM": 14, "HS": 15, "SA": 16, "MR": 17, "TM": 18,
		"VA": 19, "MP": 20
	}
	if category_code in preset_map:
		character_preset = preset_map[category_code]
		use_preset = true
		_apply_preset()
