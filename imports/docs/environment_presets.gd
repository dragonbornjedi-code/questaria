extends Node
class_name EnvironmentPresets

## Environment visual presets for buildings, towers, trees
## Use with environment_effects.gdshader

# =============================================================================
# ENVIRONMENT PRESETS
# =============================================================================
const PRESETS = {
	# === TIME OF DAY ===
	"morning": {
		"enable_time_tint": true,
		"time_of_day": 7.0,
		"day_tint": Color(1.0, 1.0, 1.0),
		"sunset_tint": Color(1.0, 0.7, 0.5),
		"night_tint": Color(0.4, 0.4, 0.6),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": false
	},
	"noon": {
		"enable_time_tint": true,
		"time_of_day": 12.0,
		"day_tint": Color(1.0, 1.0, 1.0),
		"sunset_tint": Color(1.0, 0.7, 0.5),
		"night_tint": Color(0.4, 0.4, 0.6),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": false
	},
	"sunset": {
		"enable_time_tint": true,
		"time_of_day": 18.5,
		"day_tint": Color(1.0, 1.0, 1.0),
		"sunset_tint": Color(1.0, 0.6, 0.4),
		"night_tint": Color(0.4, 0.4, 0.6),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(1.0, 0.9, 0.6),
		"window_threshold": 0.8
	},
	"night": {
		"enable_time_tint": true,
		"time_of_day": 22.0,
		"day_tint": Color(1.0, 1.0, 1.0),
		"sunset_tint": Color(1.0, 0.7, 0.5),
		"night_tint": Color(0.3, 0.3, 0.5),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(1.0, 0.85, 0.5),
		"window_threshold": 0.75
	},

	# === WEATHER ===
	"rainy": {
		"enable_time_tint": true,
		"time_of_day": 14.0,
		"day_tint": Color(0.7, 0.75, 0.8),
		"sunset_tint": Color(0.6, 0.5, 0.5),
		"night_tint": Color(0.25, 0.25, 0.35),
		"enable_rain_wet": true,
		"wetness": 0.7,
		"enable_snow": false,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(1.0, 0.9, 0.7),
		"window_threshold": 0.8
	},
	"snowy": {
		"enable_time_tint": true,
		"time_of_day": 12.0,
		"day_tint": Color(0.95, 0.97, 1.0),
		"sunset_tint": Color(1.0, 0.8, 0.7),
		"night_tint": Color(0.5, 0.55, 0.7),
		"enable_rain_wet": false,
		"enable_snow": true,
		"snow_amount": 0.6,
		"snow_height": 0.7,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(1.0, 0.95, 0.8),
		"window_threshold": 0.8
	},
	"blizzard": {
		"enable_time_tint": true,
		"time_of_day": 14.0,
		"day_tint": Color(0.8, 0.85, 0.95),
		"sunset_tint": Color(0.7, 0.65, 0.7),
		"night_tint": Color(0.4, 0.45, 0.6),
		"enable_rain_wet": false,
		"enable_snow": true,
		"snow_amount": 0.9,
		"snow_height": 0.5,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(1.0, 0.9, 0.7),
		"window_threshold": 0.75
	},

	# === MAGICAL ===
	"enchanted_tower": {
		"enable_time_tint": true,
		"time_of_day": 20.0,
		"day_tint": Color(1.0, 1.0, 1.0),
		"sunset_tint": Color(0.9, 0.7, 0.9),
		"night_tint": Color(0.3, 0.25, 0.5),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": true,
		"magic_color": Color(0.6, 0.3, 1.0),
		"magic_intensity": 0.8,
		"magic_pulse_speed": 2.0,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(0.8, 0.6, 1.0),
		"window_threshold": 0.75
	},
	"fairy_cottage": {
		"enable_time_tint": true,
		"time_of_day": 16.0,
		"day_tint": Color(1.0, 1.0, 0.95),
		"sunset_tint": Color(1.0, 0.8, 0.7),
		"night_tint": Color(0.5, 0.4, 0.6),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": true,
		"magic_color": Color(1.0, 0.7, 0.9),
		"magic_intensity": 0.5,
		"magic_pulse_speed": 1.0,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(1.0, 0.9, 0.8),
		"window_threshold": 0.8
	},
	"arcane_citadel": {
		"enable_time_tint": true,
		"time_of_day": 22.0,
		"day_tint": Color(0.9, 0.9, 1.0),
		"sunset_tint": Color(0.7, 0.5, 0.8),
		"night_tint": Color(0.2, 0.15, 0.35),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": true,
		"magic_color": Color(0.3, 0.5, 1.0),
		"magic_intensity": 1.2,
		"magic_pulse_speed": 3.0,
		"enable_holiday_lights": false,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(0.5, 0.7, 1.0),
		"window_threshold": 0.7
	},

	# === HOLIDAY ===
	"christmas": {
		"enable_time_tint": true,
		"time_of_day": 19.0,
		"day_tint": Color(1.0, 1.0, 1.0),
		"sunset_tint": Color(1.0, 0.8, 0.7),
		"night_tint": Color(0.4, 0.4, 0.55),
		"enable_rain_wet": false,
		"enable_snow": true,
		"snow_amount": 0.5,
		"snow_height": 0.75,
		"enable_magical": false,
		"enable_holiday_lights": true,
		"light_color_1": Color(1.0, 0.0, 0.0),
		"light_color_2": Color(0.0, 1.0, 0.0),
		"light_color_3": Color(1.0, 1.0, 0.0),
		"light_speed": 1.5,
		"enable_haunted": false,
		"enable_window_glow": true,
		"window_color": Color(1.0, 0.9, 0.6),
		"window_threshold": 0.8
	},
	"halloween": {
		"enable_time_tint": true,
		"time_of_day": 21.0,
		"day_tint": Color(0.9, 0.85, 0.8),
		"sunset_tint": Color(0.8, 0.5, 0.3),
		"night_tint": Color(0.2, 0.15, 0.25),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": false,
		"enable_holiday_lights": true,
		"light_color_1": Color(1.0, 0.5, 0.0),
		"light_color_2": Color(0.6, 0.0, 0.8),
		"light_color_3": Color(0.0, 1.0, 0.3),
		"light_speed": 2.0,
		"enable_haunted": true,
		"fog_amount": 0.4,
		"fog_color": Color(0.15, 0.2, 0.15),
		"enable_window_glow": true,
		"window_color": Color(1.0, 0.6, 0.2),
		"window_threshold": 0.75
	},

	# === SPOOKY ===
	"haunted_manor": {
		"enable_time_tint": true,
		"time_of_day": 23.0,
		"day_tint": Color(0.8, 0.8, 0.85),
		"sunset_tint": Color(0.6, 0.5, 0.55),
		"night_tint": Color(0.15, 0.15, 0.2),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": true,
		"fog_amount": 0.5,
		"fog_color": Color(0.2, 0.25, 0.2),
		"enable_window_glow": true,
		"window_color": Color(0.3, 0.8, 0.3),
		"window_threshold": 0.8
	},
	"abandoned": {
		"enable_time_tint": true,
		"time_of_day": 15.0,
		"day_tint": Color(0.75, 0.7, 0.65),
		"sunset_tint": Color(0.6, 0.5, 0.4),
		"night_tint": Color(0.2, 0.2, 0.25),
		"enable_rain_wet": false,
		"enable_snow": false,
		"enable_magical": false,
		"enable_holiday_lights": false,
		"enable_haunted": true,
		"fog_amount": 0.3,
		"fog_color": Color(0.3, 0.3, 0.25),
		"enable_window_glow": false
	},
}

## Apply preset to ShaderMaterial
static func apply_preset(material: ShaderMaterial, preset_name: String) -> bool:
	if not PRESETS.has(preset_name):
		push_error("Unknown environment preset: " + preset_name)
		return false

	var preset = PRESETS[preset_name]

	for key in preset.keys():
		material.set_shader_parameter(key, preset[key])

	return true

## Create material with preset
static func create_material(preset_name: String) -> ShaderMaterial:
	if not PRESETS.has(preset_name):
		push_error("Unknown environment preset: " + preset_name)
		return null

	var shader = load("res://assets/shaders/environment/environment_effects.gdshader")
	var mat = ShaderMaterial.new()
	mat.shader = shader
	apply_preset(mat, preset_name)
	return mat

## Get list of all preset names
static func get_preset_names() -> Array:
	return PRESETS.keys()

## Get preset count
static func get_preset_count() -> int:
	return PRESETS.size()

## Get presets by category
static func get_time_presets() -> Array:
	return ["morning", "noon", "sunset", "night"]

static func get_weather_presets() -> Array:
	return ["rainy", "snowy", "blizzard"]

static func get_magical_presets() -> Array:
	return ["enchanted_tower", "fairy_cottage", "arcane_citadel"]

static func get_holiday_presets() -> Array:
	return ["christmas", "halloween"]

static func get_spooky_presets() -> Array:
	return ["haunted_manor", "abandoned"]
