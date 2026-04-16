extends Node3D
class_name WeatherSystem
## Dynamic weather system with rain, snow, fog, and clear skies
## Integrates with Chaos Orb for random weather events

signal weather_changed(weather_type: String)
signal weather_intensity_changed(intensity: float)

enum WeatherType { CLEAR, CLOUDY, RAIN, STORM, SNOW, FOG }

@export_group("Weather Settings")
@export var current_weather := WeatherType.CLEAR
@export var transition_time := 5.0
@export var auto_change := true
@export var min_weather_duration := 60.0  # seconds
@export var max_weather_duration := 300.0

@export_group("Particle Systems")
@export var rain_particles: GPUParticles3D
@export var snow_particles: GPUParticles3D
@export var fog_volume: FogVolume

@export_group("Audio")
@export var rain_audio: AudioStreamPlayer
@export var wind_audio: AudioStreamPlayer
@export var thunder_audio: AudioStreamPlayer

var weather_intensity := 0.0
var target_intensity := 0.0
var _weather_timer := 0.0
var _next_weather_change := 0.0
var _is_transitioning := false


func _ready() -> void:
	_setup_particles()
	_schedule_next_weather()

	# Connect to EventBus for chaos orb influence
	if EventBus.has_signal("weather_override"):
		EventBus.weather_override.connect(_on_weather_override)


func _process(delta: float) -> void:
	# Handle weather transitions
	if _is_transitioning:
		weather_intensity = move_toward(weather_intensity, target_intensity, delta / transition_time)
		_update_weather_effects()
		if is_equal_approx(weather_intensity, target_intensity):
			_is_transitioning = false

	# Auto weather changes
	if auto_change:
		_weather_timer += delta
		if _weather_timer >= _next_weather_change:
			_random_weather_change()


func _setup_particles() -> void:
	# Create rain particles if not assigned
	if not rain_particles:
		rain_particles = GPUParticles3D.new()
		rain_particles.name = "RainParticles"
		rain_particles.amount = 2000
		rain_particles.lifetime = 1.5
		rain_particles.visibility_aabb = AABB(Vector3(-20, -10, -20), Vector3(40, 30, 40))
		add_child(rain_particles)

		var material := ParticleProcessMaterial.new()
		material.direction = Vector3(0, -1, 0)
		material.spread = 5.0
		material.gravity = Vector3(0, -20, 0)
		material.initial_velocity_min = 10.0
		material.initial_velocity_max = 15.0
		rain_particles.process_material = material

		# Simple line mesh for rain drops
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.02, 0.3, 0.02)
		rain_particles.draw_pass_1 = mesh

	rain_particles.emitting = false

	# Create snow particles if not assigned
	if not snow_particles:
		snow_particles = GPUParticles3D.new()
		snow_particles.name = "SnowParticles"
		snow_particles.amount = 1000
		snow_particles.lifetime = 4.0
		snow_particles.visibility_aabb = AABB(Vector3(-20, -10, -20), Vector3(40, 30, 40))
		add_child(snow_particles)

		var material := ParticleProcessMaterial.new()
		material.direction = Vector3(0, -1, 0)
		material.spread = 30.0
		material.gravity = Vector3(0, -2, 0)
		material.initial_velocity_min = 1.0
		material.initial_velocity_max = 3.0
		snow_particles.process_material = material

		var mesh := SphereMesh.new()
		mesh.radius = 0.03
		mesh.height = 0.06
		snow_particles.draw_pass_1 = mesh

	snow_particles.emitting = false


func _update_weather_effects() -> void:
	match current_weather:
		WeatherType.CLEAR:
			_set_particles_active(false, false)
			_set_fog_density(0.0)

		WeatherType.CLOUDY:
			_set_particles_active(false, false)
			_set_fog_density(0.01 * weather_intensity)

		WeatherType.RAIN:
			_set_particles_active(true, false)
			rain_particles.amount_ratio = weather_intensity
			_set_fog_density(0.02 * weather_intensity)
			_update_rain_audio(weather_intensity)

		WeatherType.STORM:
			_set_particles_active(true, false)
			rain_particles.amount_ratio = weather_intensity
			_set_fog_density(0.05 * weather_intensity)
			_update_rain_audio(weather_intensity * 1.5)
			_maybe_thunder()

		WeatherType.SNOW:
			_set_particles_active(false, true)
			snow_particles.amount_ratio = weather_intensity
			_set_fog_density(0.03 * weather_intensity)

		WeatherType.FOG:
			_set_particles_active(false, false)
			_set_fog_density(0.1 * weather_intensity)


func _set_particles_active(rain: bool, snow: bool) -> void:
	if rain_particles:
		rain_particles.emitting = rain
	if snow_particles:
		snow_particles.emitting = snow


func _set_fog_density(density: float) -> void:
	if fog_volume:
		# Fog volume density adjustment
		pass  # Implement based on fog setup


func _update_rain_audio(volume: float) -> void:
	if rain_audio:
		rain_audio.volume_db = linear_to_db(clampf(volume, 0.0, 1.0))
		if volume > 0.1 and not rain_audio.playing:
			rain_audio.play()
		elif volume <= 0.1 and rain_audio.playing:
			rain_audio.stop()


func _maybe_thunder() -> void:
	if current_weather != WeatherType.STORM:
		return

	# Random thunder during storms
	if randf() < 0.001:  # Small chance per frame
		if thunder_audio and not thunder_audio.playing:
			thunder_audio.play()
			# TODO: Flash lighting effect


func _random_weather_change() -> void:
	_weather_timer = 0.0
	_schedule_next_weather()

	# Weight weather probabilities
	var weights := {
		WeatherType.CLEAR: 40,
		WeatherType.CLOUDY: 25,
		WeatherType.RAIN: 15,
		WeatherType.STORM: 5,
		WeatherType.SNOW: 10,
		WeatherType.FOG: 5
	}

	var total := 0
	for w in weights.values():
		total += w

	var roll := randi() % total
	var cumulative := 0

	for weather_type in weights:
		cumulative += weights[weather_type]
		if roll < cumulative:
			set_weather(weather_type)
			break


func _schedule_next_weather() -> void:
	_next_weather_change = randf_range(min_weather_duration, max_weather_duration)


func _on_weather_override(weather_name: String) -> void:
	match weather_name.to_lower():
		"clear": set_weather(WeatherType.CLEAR)
		"cloudy": set_weather(WeatherType.CLOUDY)
		"rain": set_weather(WeatherType.RAIN)
		"storm": set_weather(WeatherType.STORM)
		"snow": set_weather(WeatherType.SNOW)
		"fog": set_weather(WeatherType.FOG)


## Public API
func set_weather(weather_type: WeatherType, instant := false) -> void:
	if weather_type == current_weather:
		return

	current_weather = weather_type
	target_intensity = 1.0 if weather_type != WeatherType.CLEAR else 0.0

	if instant:
		weather_intensity = target_intensity
		_update_weather_effects()
	else:
		_is_transitioning = true

	var weather_name: String = WeatherType.keys()[weather_type]
	emit_signal("weather_changed", weather_name)
	EventBus.emit_signal("weather_changed", weather_name)


func get_weather_name() -> String:
	return WeatherType.keys()[current_weather]


func set_intensity(intensity: float) -> void:
	target_intensity = clampf(intensity, 0.0, 1.0)
	_is_transitioning = true
	emit_signal("weather_intensity_changed", target_intensity)
