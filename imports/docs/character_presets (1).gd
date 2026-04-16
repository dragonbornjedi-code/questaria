extends Node
class_name CharacterPresets

## Character visual presets for tint and aura shaders
## Apply to any textured model (baby dragons, NPCs, etc.)

# =============================================================================
# TINT PRESETS (for character_tint.gdshader)
# =============================================================================
const TINT_PRESETS = {
	# === ELEMENTAL DRAGONS ===
	"fire_dragon": {
		"tint_color": Color(1.0, 0.4, 0.1),      # Orange-red
		"tint_strength": 0.6,
		"brightness": 1.1,
		"saturation": 1.3,
		"contrast": 1.1,
		"enable_rim": true,
		"rim_color": Color(1.0, 0.6, 0.0),
		"rim_power": 3.0,
		"rim_intensity": 0.7,
		"enable_emission": true,
		"emission_color": Color(1.0, 0.3, 0.0),
		"emission_strength": 0.3,
		"pulse_speed": 2.0,
		"pulse_amount": 0.1
	},
	"ice_dragon": {
		"tint_color": Color(0.6, 0.9, 1.0),      # Cyan-white
		"tint_strength": 0.5,
		"brightness": 1.2,
		"saturation": 0.8,
		"contrast": 1.0,
		"enable_rim": true,
		"rim_color": Color(0.8, 1.0, 1.0),
		"rim_power": 2.5,
		"rim_intensity": 0.8,
		"enable_emission": true,
		"emission_color": Color(0.5, 0.8, 1.0),
		"emission_strength": 0.2,
		"pulse_speed": 1.0,
		"pulse_amount": 0.05
	},
	"shadow_dragon": {
		"tint_color": Color(0.2, 0.1, 0.3),      # Dark purple
		"tint_strength": 0.7,
		"brightness": 0.7,
		"saturation": 0.6,
		"contrast": 1.3,
		"enable_rim": true,
		"rim_color": Color(0.5, 0.0, 0.8),
		"rim_power": 4.0,
		"rim_intensity": 0.6,
		"enable_emission": true,
		"emission_color": Color(0.3, 0.0, 0.5),
		"emission_strength": 0.4,
		"pulse_speed": 0.5,
		"pulse_amount": 0.15
	},
	"nature_dragon": {
		"tint_color": Color(0.3, 0.8, 0.2),      # Green
		"tint_strength": 0.5,
		"brightness": 1.0,
		"saturation": 1.2,
		"contrast": 1.0,
		"enable_rim": true,
		"rim_color": Color(0.5, 1.0, 0.3),
		"rim_power": 3.0,
		"rim_intensity": 0.5,
		"enable_emission": false,
		"emission_color": Color(0.3, 0.8, 0.2),
		"emission_strength": 0.0,
		"pulse_speed": 0.0,
		"pulse_amount": 0.0
	},
	"storm_dragon": {
		"tint_color": Color(0.4, 0.5, 0.9),      # Blue-purple
		"tint_strength": 0.5,
		"brightness": 1.1,
		"saturation": 1.1,
		"contrast": 1.2,
		"enable_rim": true,
		"rim_color": Color(0.7, 0.8, 1.0),
		"rim_power": 2.0,
		"rim_intensity": 0.9,
		"enable_emission": true,
		"emission_color": Color(0.6, 0.7, 1.0),
		"emission_strength": 0.5,
		"pulse_speed": 4.0,
		"pulse_amount": 0.2
	},
	"gold_dragon": {
		"tint_color": Color(1.0, 0.85, 0.3),     # Gold
		"tint_strength": 0.6,
		"brightness": 1.2,
		"saturation": 1.4,
		"contrast": 1.1,
		"enable_rim": true,
		"rim_color": Color(1.0, 0.9, 0.5),
		"rim_power": 3.0,
		"rim_intensity": 0.8,
		"enable_emission": true,
		"emission_color": Color(1.0, 0.8, 0.2),
		"emission_strength": 0.3,
		"pulse_speed": 1.5,
		"pulse_amount": 0.1
	},
	"crystal_dragon": {
		"tint_color": Color(0.9, 0.7, 1.0),      # Pink-purple
		"tint_strength": 0.4,
		"brightness": 1.3,
		"saturation": 0.9,
		"contrast": 1.2,
		"enable_rim": true,
		"rim_color": Color(1.0, 1.0, 1.0),
		"rim_power": 2.0,
		"rim_intensity": 1.0,
		"enable_emission": true,
		"emission_color": Color(0.8, 0.6, 1.0),
		"emission_strength": 0.4,
		"pulse_speed": 2.0,
		"pulse_amount": 0.15
	},
	"blood_dragon": {
		"tint_color": Color(0.6, 0.0, 0.1),      # Dark red
		"tint_strength": 0.7,
		"brightness": 0.9,
		"saturation": 1.5,
		"contrast": 1.3,
		"enable_rim": true,
		"rim_color": Color(0.8, 0.0, 0.0),
		"rim_power": 3.5,
		"rim_intensity": 0.6,
		"enable_emission": true,
		"emission_color": Color(0.5, 0.0, 0.0),
		"emission_strength": 0.3,
		"pulse_speed": 1.0,
		"pulse_amount": 0.1
	},
	"celestial_dragon": {
		"tint_color": Color(1.0, 1.0, 0.9),      # White-gold
		"tint_strength": 0.3,
		"brightness": 1.4,
		"saturation": 0.7,
		"contrast": 1.0,
		"enable_rim": true,
		"rim_color": Color(1.0, 1.0, 0.8),
		"rim_power": 2.0,
		"rim_intensity": 1.2,
		"enable_emission": true,
		"emission_color": Color(1.0, 1.0, 0.8),
		"emission_strength": 0.5,
		"pulse_speed": 0.5,
		"pulse_amount": 0.1
	},
	"void_dragon": {
		"tint_color": Color(0.05, 0.0, 0.1),     # Near black
		"tint_strength": 0.8,
		"brightness": 0.5,
		"saturation": 0.5,
		"contrast": 1.5,
		"enable_rim": true,
		"rim_color": Color(0.3, 0.0, 0.5),
		"rim_power": 5.0,
		"rim_intensity": 0.8,
		"enable_emission": true,
		"emission_color": Color(0.2, 0.0, 0.3),
		"emission_strength": 0.6,
		"pulse_speed": 0.3,
		"pulse_amount": 0.2
	},

	# === NPC VARIANTS ===
	"wizard_arcane": {
		"tint_color": Color(0.5, 0.3, 0.8),
		"tint_strength": 0.4,
		"brightness": 1.0,
		"saturation": 1.2,
		"contrast": 1.0,
		"enable_rim": true,
		"rim_color": Color(0.7, 0.5, 1.0),
		"rim_power": 3.0,
		"rim_intensity": 0.5,
		"enable_emission": true,
		"emission_color": Color(0.5, 0.3, 0.8),
		"emission_strength": 0.2,
		"pulse_speed": 1.0,
		"pulse_amount": 0.05
	},
	"warrior_battle": {
		"tint_color": Color(0.7, 0.3, 0.2),
		"tint_strength": 0.3,
		"brightness": 1.0,
		"saturation": 1.1,
		"contrast": 1.2,
		"enable_rim": true,
		"rim_color": Color(0.8, 0.4, 0.2),
		"rim_power": 4.0,
		"rim_intensity": 0.3,
		"enable_emission": false,
		"emission_color": Color(1.0, 1.0, 1.0),
		"emission_strength": 0.0,
		"pulse_speed": 0.0,
		"pulse_amount": 0.0
	},
	"healer_holy": {
		"tint_color": Color(0.9, 1.0, 0.8),
		"tint_strength": 0.3,
		"brightness": 1.2,
		"saturation": 0.8,
		"contrast": 1.0,
		"enable_rim": true,
		"rim_color": Color(1.0, 1.0, 0.9),
		"rim_power": 2.0,
		"rim_intensity": 0.8,
		"enable_emission": true,
		"emission_color": Color(1.0, 1.0, 0.8),
		"emission_strength": 0.3,
		"pulse_speed": 0.5,
		"pulse_amount": 0.1
	},
	"rogue_shadow": {
		"tint_color": Color(0.2, 0.2, 0.25),
		"tint_strength": 0.5,
		"brightness": 0.8,
		"saturation": 0.7,
		"contrast": 1.3,
		"enable_rim": true,
		"rim_color": Color(0.3, 0.3, 0.4),
		"rim_power": 4.0,
		"rim_intensity": 0.4,
		"enable_emission": false,
		"emission_color": Color(1.0, 1.0, 1.0),
		"emission_strength": 0.0,
		"pulse_speed": 0.0,
		"pulse_amount": 0.0
	},

	# === SPECIAL EFFECTS ===
	"corrupted": {
		"tint_color": Color(0.4, 0.1, 0.5),
		"tint_strength": 0.6,
		"brightness": 0.9,
		"saturation": 1.5,
		"contrast": 1.4,
		"enable_rim": true,
		"rim_color": Color(0.8, 0.0, 1.0),
		"rim_power": 2.5,
		"rim_intensity": 0.9,
		"enable_emission": true,
		"emission_color": Color(0.6, 0.0, 0.8),
		"emission_strength": 0.5,
		"pulse_speed": 3.0,
		"pulse_amount": 0.2
	},
	"blessed": {
		"tint_color": Color(1.0, 0.95, 0.7),
		"tint_strength": 0.4,
		"brightness": 1.3,
		"saturation": 0.9,
		"contrast": 1.0,
		"enable_rim": true,
		"rim_color": Color(1.0, 1.0, 1.0),
		"rim_power": 2.0,
		"rim_intensity": 1.0,
		"enable_emission": true,
		"emission_color": Color(1.0, 0.95, 0.7),
		"emission_strength": 0.4,
		"pulse_speed": 1.0,
		"pulse_amount": 0.1
	},
	"ghostly": {
		"tint_color": Color(0.7, 0.8, 0.9),
		"tint_strength": 0.5,
		"brightness": 1.1,
		"saturation": 0.3,
		"contrast": 0.9,
		"enable_rim": true,
		"rim_color": Color(0.8, 0.9, 1.0),
		"rim_power": 1.5,
		"rim_intensity": 1.2,
		"enable_emission": true,
		"emission_color": Color(0.7, 0.8, 0.9),
		"emission_strength": 0.6,
		"pulse_speed": 0.3,
		"pulse_amount": 0.15
	},
	"enraged": {
		"tint_color": Color(1.0, 0.2, 0.1),
		"tint_strength": 0.5,
		"brightness": 1.1,
		"saturation": 1.6,
		"contrast": 1.3,
		"enable_rim": true,
		"rim_color": Color(1.0, 0.3, 0.0),
		"rim_power": 2.0,
		"rim_intensity": 1.0,
		"enable_emission": true,
		"emission_color": Color(1.0, 0.1, 0.0),
		"emission_strength": 0.7,
		"pulse_speed": 5.0,
		"pulse_amount": 0.3
	},
}

# =============================================================================
# AURA PRESETS (for magic_aura.gdshader)
# =============================================================================
const AURA_PRESETS = {
	"fire_aura": {
		"inner_color": Color(1.0, 0.6, 0.0, 0.8),
		"outer_color": Color(1.0, 0.2, 0.0, 0.3),
		"aura_intensity": 1.2,
		"aura_size": 0.15,
		"fresnel_power": 2.5,
		"pulse_speed": 3.0,
		"pulse_amount": 0.3,
		"wave_speed": 2.0,
		"wave_amount": 0.1,
		"enable_sparkles": true,
		"sparkle_amount": 0.4,
		"sparkle_speed": 6.0
	},
	"ice_aura": {
		"inner_color": Color(0.6, 0.9, 1.0, 0.7),
		"outer_color": Color(0.3, 0.6, 0.9, 0.2),
		"aura_intensity": 1.0,
		"aura_size": 0.12,
		"fresnel_power": 3.0,
		"pulse_speed": 1.0,
		"pulse_amount": 0.15,
		"wave_speed": 0.5,
		"wave_amount": 0.05,
		"enable_sparkles": true,
		"sparkle_amount": 0.6,
		"sparkle_speed": 3.0
	},
	"shadow_aura": {
		"inner_color": Color(0.2, 0.0, 0.3, 0.9),
		"outer_color": Color(0.1, 0.0, 0.15, 0.4),
		"aura_intensity": 1.5,
		"aura_size": 0.2,
		"fresnel_power": 4.0,
		"pulse_speed": 0.5,
		"pulse_amount": 0.2,
		"wave_speed": 1.0,
		"wave_amount": 0.15,
		"enable_sparkles": false,
		"sparkle_amount": 0.0,
		"sparkle_speed": 0.0
	},
	"holy_aura": {
		"inner_color": Color(1.0, 1.0, 0.8, 0.6),
		"outer_color": Color(1.0, 0.95, 0.6, 0.2),
		"aura_intensity": 1.3,
		"aura_size": 0.18,
		"fresnel_power": 2.0,
		"pulse_speed": 1.5,
		"pulse_amount": 0.2,
		"wave_speed": 0.3,
		"wave_amount": 0.05,
		"enable_sparkles": true,
		"sparkle_amount": 0.5,
		"sparkle_speed": 4.0
	},
	"storm_aura": {
		"inner_color": Color(0.5, 0.6, 1.0, 0.8),
		"outer_color": Color(0.3, 0.4, 0.8, 0.3),
		"aura_intensity": 1.4,
		"aura_size": 0.15,
		"fresnel_power": 2.5,
		"pulse_speed": 5.0,
		"pulse_amount": 0.4,
		"wave_speed": 3.0,
		"wave_amount": 0.12,
		"enable_sparkles": true,
		"sparkle_amount": 0.7,
		"sparkle_speed": 8.0
	},
	"nature_aura": {
		"inner_color": Color(0.3, 0.8, 0.2, 0.6),
		"outer_color": Color(0.2, 0.6, 0.1, 0.2),
		"aura_intensity": 0.8,
		"aura_size": 0.1,
		"fresnel_power": 3.0,
		"pulse_speed": 0.5,
		"pulse_amount": 0.1,
		"wave_speed": 0.5,
		"wave_amount": 0.08,
		"enable_sparkles": true,
		"sparkle_amount": 0.3,
		"sparkle_speed": 2.0
	},
	"void_aura": {
		"inner_color": Color(0.1, 0.0, 0.15, 1.0),
		"outer_color": Color(0.05, 0.0, 0.1, 0.5),
		"aura_intensity": 2.0,
		"aura_size": 0.25,
		"fresnel_power": 5.0,
		"pulse_speed": 0.3,
		"pulse_amount": 0.25,
		"wave_speed": 0.8,
		"wave_amount": 0.2,
		"enable_sparkles": false,
		"sparkle_amount": 0.0,
		"sparkle_speed": 0.0
	},
}

## Apply tint preset to a ShaderMaterial
static func apply_tint_preset(material: ShaderMaterial, preset_name: String) -> bool:
	if not TINT_PRESETS.has(preset_name):
		push_error("Unknown tint preset: " + preset_name)
		return false

	var preset = TINT_PRESETS[preset_name]

	material.set_shader_parameter("tint_color", preset.tint_color)
	material.set_shader_parameter("tint_strength", preset.tint_strength)
	material.set_shader_parameter("brightness", preset.brightness)
	material.set_shader_parameter("saturation", preset.saturation)
	material.set_shader_parameter("contrast", preset.contrast)
	material.set_shader_parameter("enable_rim", preset.enable_rim)
	material.set_shader_parameter("rim_color", preset.rim_color)
	material.set_shader_parameter("rim_power", preset.rim_power)
	material.set_shader_parameter("rim_intensity", preset.rim_intensity)
	material.set_shader_parameter("enable_emission", preset.enable_emission)
	material.set_shader_parameter("emission_color", preset.emission_color)
	material.set_shader_parameter("emission_strength", preset.emission_strength)
	material.set_shader_parameter("pulse_speed", preset.pulse_speed)
	material.set_shader_parameter("pulse_amount", preset.pulse_amount)

	return true

## Apply aura preset to a ShaderMaterial
static func apply_aura_preset(material: ShaderMaterial, preset_name: String) -> bool:
	if not AURA_PRESETS.has(preset_name):
		push_error("Unknown aura preset: " + preset_name)
		return false

	var preset = AURA_PRESETS[preset_name]

	material.set_shader_parameter("inner_color", preset.inner_color)
	material.set_shader_parameter("outer_color", preset.outer_color)
	material.set_shader_parameter("aura_intensity", preset.aura_intensity)
	material.set_shader_parameter("aura_size", preset.aura_size)
	material.set_shader_parameter("fresnel_power", preset.fresnel_power)
	material.set_shader_parameter("pulse_speed", preset.pulse_speed)
	material.set_shader_parameter("pulse_amount", preset.pulse_amount)
	material.set_shader_parameter("wave_speed", preset.wave_speed)
	material.set_shader_parameter("wave_amount", preset.wave_amount)
	material.set_shader_parameter("enable_sparkles", preset.enable_sparkles)
	material.set_shader_parameter("sparkle_amount", preset.sparkle_amount)
	material.set_shader_parameter("sparkle_speed", preset.sparkle_speed)

	return true

## Create a tint material with preset
static func create_tint_material(preset_name: String) -> ShaderMaterial:
	var shader = load("res://assets/shaders/characters/character_tint.gdshader")
	var mat = ShaderMaterial.new()
	mat.shader = shader
	apply_tint_preset(mat, preset_name)
	return mat

## Create an aura material with preset
static func create_aura_material(preset_name: String) -> ShaderMaterial:
	var shader = load("res://assets/shaders/characters/magic_aura.gdshader")
	var mat = ShaderMaterial.new()
	mat.shader = shader
	apply_aura_preset(mat, preset_name)
	return mat

## Get list of all tint preset names
static func get_tint_preset_names() -> Array:
	return TINT_PRESETS.keys()

## Get list of all aura preset names
static func get_aura_preset_names() -> Array:
	return AURA_PRESETS.keys()

## Get preset counts
static func get_tint_preset_count() -> int:
	return TINT_PRESETS.size()

static func get_aura_preset_count() -> int:
	return AURA_PRESETS.size()
