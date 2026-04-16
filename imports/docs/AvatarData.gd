extends Resource
class_name AvatarData
## Stores all avatar customization options

## Body color presets (kid-friendly names)
enum BodyColor {
	SKY_BLUE,      # Default
	SUNSET_ORANGE,
	GRASS_GREEN,
	GRAPE_PURPLE,
	CHERRY_RED,
	SUNSHINE_YELLOW,
	BUBBLEGUM_PINK,
	OCEAN_TEAL,
	MIDNIGHT_BLUE,
	FOREST_GREEN,
}

## Hair/head styles
enum HairStyle {
	NONE,
	SPIKY,
	ROUND,
	MOHAWK,
	PIGTAILS,
	ANTENNA,
}

## Hat options (unlockable via shop)
enum HatType {
	NONE,
	CROWN,
	WIZARD_HAT,
	BASEBALL_CAP,
	NINJA_HEADBAND,
	VIKING_HELMET,
	BUNNY_EARS,
	DRAGON_HORNS,
}

## Face styles
enum FaceStyle {
	HAPPY,
	COOL,
	SLEEPY,
	EXCITED,
	DETERMINED,
}

## Saved customization
@export var body_color: BodyColor = BodyColor.SKY_BLUE
@export var hair_style: HairStyle = HairStyle.NONE
@export var hat_type: HatType = HatType.NONE
@export var face_style: FaceStyle = FaceStyle.HAPPY
@export var body_scale: float = 1.0  # 0.8 to 1.2
@export var accessory_color: Color = Color.WHITE


## Get actual color from enum
static func get_body_color_value(color: BodyColor) -> Color:
	match color:
		BodyColor.SKY_BLUE:
			return Color(0.2, 0.6, 1.0)
		BodyColor.SUNSET_ORANGE:
			return Color(1.0, 0.5, 0.2)
		BodyColor.GRASS_GREEN:
			return Color(0.3, 0.8, 0.3)
		BodyColor.GRAPE_PURPLE:
			return Color(0.6, 0.3, 0.8)
		BodyColor.CHERRY_RED:
			return Color(0.9, 0.2, 0.2)
		BodyColor.SUNSHINE_YELLOW:
			return Color(1.0, 0.9, 0.2)
		BodyColor.BUBBLEGUM_PINK:
			return Color(1.0, 0.5, 0.7)
		BodyColor.OCEAN_TEAL:
			return Color(0.2, 0.7, 0.7)
		BodyColor.MIDNIGHT_BLUE:
			return Color(0.1, 0.2, 0.5)
		BodyColor.FOREST_GREEN:
			return Color(0.1, 0.4, 0.2)
	return Color.WHITE


## Get friendly name for display
static func get_body_color_name(color: BodyColor) -> String:
	match color:
		BodyColor.SKY_BLUE: return "Sky Blue"
		BodyColor.SUNSET_ORANGE: return "Sunset Orange"
		BodyColor.GRASS_GREEN: return "Grass Green"
		BodyColor.GRAPE_PURPLE: return "Grape Purple"
		BodyColor.CHERRY_RED: return "Cherry Red"
		BodyColor.SUNSHINE_YELLOW: return "Sunshine Yellow"
		BodyColor.BUBBLEGUM_PINK: return "Bubblegum Pink"
		BodyColor.OCEAN_TEAL: return "Ocean Teal"
		BodyColor.MIDNIGHT_BLUE: return "Midnight Blue"
		BodyColor.FOREST_GREEN: return "Forest Green"
	return "Unknown"


static func get_hair_name(style: HairStyle) -> String:
	match style:
		HairStyle.NONE: return "None"
		HairStyle.SPIKY: return "Spiky"
		HairStyle.ROUND: return "Round"
		HairStyle.MOHAWK: return "Mohawk"
		HairStyle.PIGTAILS: return "Pigtails"
		HairStyle.ANTENNA: return "Antenna"
	return "Unknown"


static func get_hat_name(hat: HatType) -> String:
	match hat:
		HatType.NONE: return "None"
		HatType.CROWN: return "Crown"
		HatType.WIZARD_HAT: return "Wizard Hat"
		HatType.BASEBALL_CAP: return "Baseball Cap"
		HatType.NINJA_HEADBAND: return "Ninja Headband"
		HatType.VIKING_HELMET: return "Viking Helmet"
		HatType.BUNNY_EARS: return "Bunny Ears"
		HatType.DRAGON_HORNS: return "Dragon Horns"
	return "Unknown"


## Convert to dictionary for saving
func to_dict() -> Dictionary:
	return {
		"body_color": body_color,
		"hair_style": hair_style,
		"hat_type": hat_type,
		"face_style": face_style,
		"body_scale": body_scale,
		"accessory_color": {
			"r": accessory_color.r,
			"g": accessory_color.g,
			"b": accessory_color.b,
		}
	}


## Load from dictionary
func from_dict(data: Dictionary) -> void:
	if "body_color" in data:
		body_color = data.body_color
	if "hair_style" in data:
		hair_style = data.hair_style
	if "hat_type" in data:
		hat_type = data.hat_type
	if "face_style" in data:
		face_style = data.face_style
	if "body_scale" in data:
		body_scale = data.body_scale
	if "accessory_color" in data:
		var c = data.accessory_color
		accessory_color = Color(c.r, c.g, c.b)
