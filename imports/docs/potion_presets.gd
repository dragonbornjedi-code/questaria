extends Node
class_name PotionPresets

## Potion visual presets for the liquid shader
## Apply these to ShaderMaterial using the potion_liquid.gdshader

# Preset definitions: [primary_color, secondary_color, accent_color, settings]
# Settings: {gradient, swirl_speed, swirl_intensity, glitter, glow, transparency}

const PRESETS = {
	# === SOLID WITH GRADIENT ===
	"health_gradient": {
		"primary": Color(0.8, 0.0, 0.0),      # Deep red
		"secondary": Color(1.0, 0.3, 0.3),     # Light red
		"accent": Color(1.0, 0.8, 0.8),        # Pink highlight
		"gradient": 0.7, "swirl_speed": 0.0, "swirl_intensity": 0.0,
		"glitter": 0.1, "glow": 0.4, "transparency": 0.1
	},
	"mana_gradient": {
		"primary": Color(0.0, 0.0, 0.6),
		"secondary": Color(0.3, 0.3, 1.0),
		"accent": Color(0.8, 0.8, 1.0),
		"gradient": 0.8, "swirl_speed": 0.0, "swirl_intensity": 0.0,
		"glitter": 0.15, "glow": 0.5, "transparency": 0.1
	},

	# === SWIRLING POTIONS ===
	"mystic_swirl": {
		"primary": Color(0.4, 0.0, 0.6),      # Purple
		"secondary": Color(0.0, 0.3, 0.8),     # Blue
		"accent": Color(1.0, 0.5, 1.0),        # Pink swirl
		"gradient": 0.5, "swirl_speed": 2.0, "swirl_intensity": 0.5,
		"glitter": 0.2, "glow": 0.6, "transparency": 0.15
	},
	"galaxy_swirl": {
		"primary": Color(0.05, 0.0, 0.15),    # Deep space
		"secondary": Color(0.2, 0.0, 0.4),     # Nebula
		"accent": Color(1.0, 1.0, 1.0),        # Stars
		"gradient": 0.6, "swirl_speed": 1.0, "swirl_intensity": 0.4,
		"glitter": 0.5, "glow": 0.3, "transparency": 0.05
	},
	"fire_swirl": {
		"primary": Color(0.8, 0.2, 0.0),      # Orange
		"secondary": Color(1.0, 0.8, 0.0),     # Yellow
		"accent": Color(1.0, 1.0, 0.8),        # White hot
		"gradient": 0.7, "swirl_speed": 3.0, "swirl_intensity": 0.6,
		"glitter": 0.1, "glow": 0.8, "transparency": 0.1
	},
	"poison_swirl": {
		"primary": Color(0.1, 0.4, 0.0),      # Dark green
		"secondary": Color(0.4, 0.8, 0.0),     # Bright green
		"accent": Color(0.8, 1.0, 0.0),        # Yellow bubbles
		"gradient": 0.5, "swirl_speed": 1.5, "swirl_intensity": 0.4,
		"glitter": 0.0, "glow": 0.5, "transparency": 0.2
	},

	# === GLITTERY POTIONS ===
	"fairy_dust": {
		"primary": Color(1.0, 0.7, 0.8),      # Pink
		"secondary": Color(0.8, 0.9, 1.0),     # Light blue
		"accent": Color(1.0, 1.0, 1.0),        # White sparkle
		"gradient": 0.6, "swirl_speed": 0.5, "swirl_intensity": 0.2,
		"glitter": 0.8, "glow": 0.4, "transparency": 0.2
	},
	"starlight": {
		"primary": Color(0.1, 0.1, 0.2),      # Dark blue
		"secondary": Color(0.2, 0.2, 0.4),
		"accent": Color(1.0, 1.0, 0.8),        # Gold stars
		"gradient": 0.3, "swirl_speed": 0.3, "swirl_intensity": 0.1,
		"glitter": 1.0, "glow": 0.2, "transparency": 0.1
	},
	"liquid_gold": {
		"primary": Color(0.7, 0.5, 0.0),
		"secondary": Color(1.0, 0.8, 0.2),
		"accent": Color(1.0, 1.0, 0.8),
		"gradient": 0.5, "swirl_speed": 0.5, "swirl_intensity": 0.2,
		"glitter": 0.6, "glow": 0.7, "transparency": 0.0
	},

	# === RAINBOW / MULTI-COLOR ===
	"rainbow_chaos": {
		"primary": Color(1.0, 0.0, 0.5),      # Magenta
		"secondary": Color(0.0, 1.0, 0.5),     # Cyan
		"accent": Color(1.0, 1.0, 0.0),        # Yellow
		"gradient": 0.8, "swirl_speed": 2.5, "swirl_intensity": 0.7,
		"glitter": 0.4, "glow": 0.6, "transparency": 0.15
	},
	"aurora": {
		"primary": Color(0.0, 0.8, 0.4),      # Green
		"secondary": Color(0.4, 0.0, 0.8),     # Purple
		"accent": Color(0.0, 0.8, 0.8),        # Cyan
		"gradient": 0.9, "swirl_speed": 1.0, "swirl_intensity": 0.5,
		"glitter": 0.3, "glow": 0.5, "transparency": 0.2
	},

	# === SPECIAL EFFECTS ===
	"void": {
		"primary": Color(0.0, 0.0, 0.0),
		"secondary": Color(0.1, 0.0, 0.1),
		"accent": Color(0.3, 0.0, 0.3),
		"gradient": 0.3, "swirl_speed": 0.5, "swirl_intensity": 0.8,
		"glitter": 0.2, "glow": 0.1, "transparency": 0.0
	},
	"holy_water": {
		"primary": Color(0.9, 0.95, 1.0),
		"secondary": Color(1.0, 1.0, 1.0),
		"accent": Color(1.0, 1.0, 0.8),
		"gradient": 0.4, "swirl_speed": 0.3, "swirl_intensity": 0.1,
		"glitter": 0.5, "glow": 1.0, "transparency": 0.3
	},
	"blood_moon": {
		"primary": Color(0.3, 0.0, 0.0),
		"secondary": Color(0.6, 0.0, 0.1),
		"accent": Color(0.8, 0.0, 0.0),
		"gradient": 0.6, "swirl_speed": 0.8, "swirl_intensity": 0.3,
		"glitter": 0.1, "glow": 0.4, "transparency": 0.05
	},
	"ocean_depths": {
		"primary": Color(0.0, 0.1, 0.2),
		"secondary": Color(0.0, 0.3, 0.4),
		"accent": Color(0.5, 0.8, 1.0),
		"gradient": 0.7, "swirl_speed": 0.5, "swirl_intensity": 0.3,
		"glitter": 0.2, "glow": 0.3, "transparency": 0.15
	},
	"dragon_breath": {
		"primary": Color(0.6, 0.1, 0.0),
		"secondary": Color(1.0, 0.4, 0.0),
		"accent": Color(1.0, 0.9, 0.3),
		"gradient": 0.8, "swirl_speed": 4.0, "swirl_intensity": 0.6,
		"glitter": 0.15, "glow": 0.9, "transparency": 0.1
	},
	"ice_crystal": {
		"primary": Color(0.7, 0.9, 1.0),
		"secondary": Color(0.4, 0.7, 0.9),
		"accent": Color(1.0, 1.0, 1.0),
		"gradient": 0.5, "swirl_speed": 0.2, "swirl_intensity": 0.1,
		"glitter": 0.7, "glow": 0.3, "transparency": 0.25
	},
}

## Create a ShaderMaterial with the given preset
static func create_material(preset_name: String) -> ShaderMaterial:
	if not PRESETS.has(preset_name):
		push_error("Unknown potion preset: " + preset_name)
		return null

	var preset = PRESETS[preset_name]
	var shader = load("res://assets/shaders/potions/potion_liquid.gdshader")
	var mat = ShaderMaterial.new()
	mat.shader = shader

	mat.set_shader_parameter("color_primary", preset.primary)
	mat.set_shader_parameter("color_secondary", preset.secondary)
	mat.set_shader_parameter("color_accent", preset.accent)
	mat.set_shader_parameter("gradient_blend", preset.gradient)
	mat.set_shader_parameter("swirl_speed", preset.swirl_speed)
	mat.set_shader_parameter("swirl_intensity", preset.swirl_intensity)
	mat.set_shader_parameter("glitter_amount", preset.glitter)
	mat.set_shader_parameter("glow_strength", preset.glow)
	mat.set_shader_parameter("transparency", preset.transparency)

	return mat

## Get list of all preset names
static func get_preset_names() -> Array:
	return PRESETS.keys()

## Get preset count
static func get_preset_count() -> int:
	return PRESETS.size()
