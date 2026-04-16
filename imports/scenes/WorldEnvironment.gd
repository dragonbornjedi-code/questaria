extends Node
class_name WorldEnvironmentManager
## Day/Night cycle system with smooth transitions
## Affects lighting, sky color, and ambient sounds

signal time_changed(hour: int, minute: int)
signal day_started()
signal night_started()
signal dawn_started()
signal dusk_started()

enum TimeOfDay { DAWN, DAY, DUSK, NIGHT }

@export_group("Time Settings")
@export var day_length_minutes := 20.0  # Real minutes for full day
@export var start_hour := 8  # 8 AM
@export var time_scale := 1.0  # Speed multiplier

@export_group("Light Colors")
@export var dawn_color := Color(1.0, 0.7, 0.5)
@export var day_color := Color(1.0, 0.95, 0.9)
@export var dusk_color := Color(1.0, 0.5, 0.3)
@export var night_color := Color(0.3, 0.4, 0.6)

@export_group("Sky Colors")
@export var dawn_sky := Color(0.8, 0.6, 0.5)
@export var day_sky := Color(0.4, 0.7, 1.0)
@export var dusk_sky := Color(0.9, 0.4, 0.3)
@export var night_sky := Color(0.1, 0.1, 0.2)

@export_group("References")
@export var sun_light: DirectionalLight3D
@export var world_environment: WorldEnvironment

var current_time := 0.0  # 0-24 hours
var current_time_of_day := TimeOfDay.DAY
var _seconds_per_hour: float


func _ready() -> void:
	current_time = start_hour
	_seconds_per_hour = (day_length_minutes * 60.0) / 24.0
	_update_environment(0)


func _process(delta: float) -> void:
	# Advance time
	current_time += (delta * time_scale) / _seconds_per_hour
	if current_time >= 24.0:
		current_time -= 24.0

	_update_environment(delta)

	# Emit time signal every game minute
	var hour := int(current_time)
	var minute := int((current_time - hour) * 60)
	emit_signal("time_changed", hour, minute)


func _update_environment(delta: float) -> void:
	var new_time_of_day := _get_time_of_day()

	# Check for time of day transitions
	if new_time_of_day != current_time_of_day:
		current_time_of_day = new_time_of_day
		match current_time_of_day:
			TimeOfDay.DAWN:
				emit_signal("dawn_started")
				EventBus.emit_signal("day_night_changed", false)
			TimeOfDay.DAY:
				emit_signal("day_started")
			TimeOfDay.DUSK:
				emit_signal("dusk_started")
			TimeOfDay.NIGHT:
				emit_signal("night_started")
				EventBus.emit_signal("day_night_changed", true)

	# Update sun position and colors
	_update_sun()
	_update_sky()


func _get_time_of_day() -> TimeOfDay:
	if current_time >= 5.0 and current_time < 7.0:
		return TimeOfDay.DAWN
	elif current_time >= 7.0 and current_time < 18.0:
		return TimeOfDay.DAY
	elif current_time >= 18.0 and current_time < 20.0:
		return TimeOfDay.DUSK
	else:
		return TimeOfDay.NIGHT


func _update_sun() -> void:
	if not sun_light:
		return

	# Rotate sun based on time (0 = midnight, 12 = noon)
	var sun_angle := (current_time - 6.0) * 15.0  # 15 degrees per hour
	sun_light.rotation_degrees.x = -sun_angle

	# Interpolate light color based on time of day
	var target_color: Color
	var t := _get_transition_factor()

	match current_time_of_day:
		TimeOfDay.DAWN:
			target_color = dawn_color.lerp(day_color, t)
		TimeOfDay.DAY:
			target_color = day_color
		TimeOfDay.DUSK:
			target_color = day_color.lerp(dusk_color, t)
		TimeOfDay.NIGHT:
			target_color = night_color

	sun_light.light_color = target_color

	# Adjust intensity
	var intensity := 1.0
	if current_time_of_day == TimeOfDay.NIGHT:
		intensity = 0.2
	elif current_time_of_day == TimeOfDay.DAWN or current_time_of_day == TimeOfDay.DUSK:
		intensity = 0.6
	sun_light.light_energy = intensity


func _update_sky() -> void:
	if not world_environment or not world_environment.environment:
		return

	var env := world_environment.environment
	var target_sky: Color
	var t := _get_transition_factor()

	match current_time_of_day:
		TimeOfDay.DAWN:
			target_sky = night_sky.lerp(dawn_sky, t)
		TimeOfDay.DAY:
			target_sky = day_sky
		TimeOfDay.DUSK:
			target_sky = day_sky.lerp(dusk_sky, t)
		TimeOfDay.NIGHT:
			target_sky = night_sky

	# Update background color
	env.background_color = target_sky
	env.ambient_light_color = target_sky


func _get_transition_factor() -> float:
	# Returns 0-1 based on progress through current time period
	match current_time_of_day:
		TimeOfDay.DAWN:
			return (current_time - 5.0) / 2.0
		TimeOfDay.DUSK:
			return (current_time - 18.0) / 2.0
		_:
			return 1.0


## Public API
func get_current_hour() -> int:
	return int(current_time)


func get_current_minute() -> int:
	return int((current_time - int(current_time)) * 60)


func get_formatted_time() -> String:
	var hour := get_current_hour()
	var minute := get_current_minute()
	var period := "AM" if hour < 12 else "PM"
	var display_hour := hour % 12
	if display_hour == 0:
		display_hour = 12
	return "%d:%02d %s" % [display_hour, minute, period]


func is_daytime() -> bool:
	return current_time_of_day == TimeOfDay.DAY


func is_nighttime() -> bool:
	return current_time_of_day == TimeOfDay.NIGHT


func set_time(hour: float) -> void:
	current_time = clampf(hour, 0.0, 24.0)
	_update_environment(0)
