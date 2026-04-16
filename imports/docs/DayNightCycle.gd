extends Node3D
## Day/Night cycle controller
## Attach to the main scene root and assign the DirectionalLight3D

@export var sun_light: DirectionalLight3D
@export var cycle_speed := 0.00167  # Full cycle in 10 minutes (10 real min = 1 game day)
@export var time_of_day := 0.25  # 0.0 = midnight, 0.25 = sunrise, 0.5 = noon, 0.75 = sunset

# Colors for different times
var sunrise_color := Color(1.0, 0.7, 0.4)
var noon_color := Color(1.0, 0.98, 0.9)
var sunset_color := Color(1.0, 0.5, 0.3)
var night_color := Color(0.2, 0.2, 0.4)

# Light intensities
var day_intensity := 1.2
var night_intensity := 0.1

func _ready() -> void:
	if not sun_light:
		# Try to find it automatically
		sun_light = get_node_or_null("DirectionalLight3D")
		if not sun_light:
			sun_light = get_tree().get_first_node_in_group("sun")

func _process(delta: float) -> void:
	if not sun_light:
		return

	# Advance time
	time_of_day += cycle_speed * delta
	if time_of_day >= 1.0:
		time_of_day -= 1.0

	# Calculate sun angle (rotates around X axis)
	var sun_angle := time_of_day * TAU  # Full rotation
	sun_light.rotation.x = sun_angle - PI / 2  # Offset so noon is overhead

	# Calculate light color and intensity based on time
	var light_color: Color
	var intensity: float

	if time_of_day < 0.25:
		# Night to sunrise (midnight to 6am)
		var t := time_of_day / 0.25
		light_color = night_color.lerp(sunrise_color, t)
		intensity = lerpf(night_intensity, day_intensity * 0.5, t)
	elif time_of_day < 0.5:
		# Sunrise to noon (6am to noon)
		var t := (time_of_day - 0.25) / 0.25
		light_color = sunrise_color.lerp(noon_color, t)
		intensity = lerpf(day_intensity * 0.5, day_intensity, t)
	elif time_of_day < 0.75:
		# Noon to sunset (noon to 6pm)
		var t := (time_of_day - 0.5) / 0.25
		light_color = noon_color.lerp(sunset_color, t)
		intensity = lerpf(day_intensity, day_intensity * 0.5, t)
	else:
		# Sunset to night (6pm to midnight)
		var t := (time_of_day - 0.75) / 0.25
		light_color = sunset_color.lerp(night_color, t)
		intensity = lerpf(day_intensity * 0.5, night_intensity, t)

	sun_light.light_color = light_color
	sun_light.light_energy = intensity

func get_time_string() -> String:
	var hours := int(time_of_day * 24)
	var minutes := int((time_of_day * 24 - hours) * 60)
	return "%02d:%02d" % [hours, minutes]

func is_daytime() -> bool:
	return time_of_day > 0.25 and time_of_day < 0.75
