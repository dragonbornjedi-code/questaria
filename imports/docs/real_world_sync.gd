extends Node
class_name RealWorldSync

## Real World Synchronization Manager
## Syncs game environment with player's REAL weather and night sky!
##
## Features:
## - Real-time weather (rain, snow, sun, clouds) from player's location
## - Realistic night sky showing actual stars, constellations, planets
## - Moon phases based on real lunar cycle
## - Educational: "Look up! That's Orion - you can see it tonight!"

signal weather_updated(weather_data: Dictionary)
signal sky_updated(sky_data: Dictionary)
signal location_set(lat: float, lon: float)

@export_group("Location Settings")
@export var latitude: float = 0.0
@export var longitude: float = 0.0
@export var timezone: String = "UTC"
@export var use_device_location: bool = true

@export_group("API Keys (Set in Environment)")
# Free tier APIs - no cost!
# OpenWeatherMap: 1000 calls/day free
# Astronomy APIs: Various free options

@export_group("Update Intervals")
@export var weather_update_interval: float = 600.0  # 10 minutes
@export var sky_update_interval: float = 60.0       # 1 minute (stars move!)

# Current state
var current_weather: Dictionary = {}
var current_sky: Dictionary = {}
var is_daytime: bool = true

# API endpoints
const OPENWEATHER_URL = "https://api.openweathermap.org/data/2.5/weather"
const ASTRONOMY_URL = "https://api.astronomyapi.com/api/v2"  # Alternative free APIs exist

# Weather type mapping
var weather_effects: Dictionary = {
	"Clear": {"particles": null, "sky_color": Color(0.4, 0.6, 1.0), "light_intensity": 1.0},
	"Clouds": {"particles": null, "sky_color": Color(0.6, 0.6, 0.7), "light_intensity": 0.7},
	"Rain": {"particles": "rain", "sky_color": Color(0.4, 0.4, 0.5), "light_intensity": 0.5},
	"Drizzle": {"particles": "light_rain", "sky_color": Color(0.5, 0.5, 0.6), "light_intensity": 0.6},
	"Thunderstorm": {"particles": "heavy_rain", "sky_color": Color(0.3, 0.3, 0.4), "light_intensity": 0.3},
	"Snow": {"particles": "snow", "sky_color": Color(0.8, 0.8, 0.9), "light_intensity": 0.6},
	"Mist": {"particles": "fog", "sky_color": Color(0.7, 0.7, 0.7), "light_intensity": 0.5},
	"Fog": {"particles": "heavy_fog", "sky_color": Color(0.6, 0.6, 0.6), "light_intensity": 0.4}
}

func _ready() -> void:
	add_to_group("managers")
	print("[RealWorld] Real World Sync Manager initialized!")
	print("[RealWorld] Weather + Night Sky synchronization ready")

	# Start update timers
	var weather_timer = Timer.new()
	weather_timer.wait_time = weather_update_interval
	weather_timer.timeout.connect(_on_weather_timer)
	weather_timer.autostart = true
	add_child(weather_timer)

	var sky_timer = Timer.new()
	sky_timer.wait_time = sky_update_interval
	sky_timer.timeout.connect(_on_sky_timer)
	sky_timer.autostart = true
	add_child(sky_timer)

	# Initial fetch
	call_deferred("_initial_fetch")

func _initial_fetch() -> void:
	if latitude != 0.0 and longitude != 0.0:
		fetch_weather()
		fetch_night_sky()

# ============================================================================
# LOCATION
# ============================================================================

func set_location(lat: float, lon: float, tz: String = "UTC") -> void:
	latitude = lat
	longitude = lon
	timezone = tz
	location_set.emit(lat, lon)
	print("[RealWorld] Location set: %.2f, %.2f (%s)" % [lat, lon, tz])

	# Fetch new data for this location
	fetch_weather()
	fetch_night_sky()

func set_location_by_city(city_name: String) -> void:
	# TODO: Geocode city name to lat/lon
	print("[RealWorld] City lookup: %s (geocoding needed)" % city_name)

# ============================================================================
# WEATHER SYSTEM
# ============================================================================

func fetch_weather() -> void:
	if latitude == 0.0 and longitude == 0.0:
		print("[RealWorld] No location set - using default weather")
		_apply_default_weather()
		return

	var api_key = OS.get_environment("OPENWEATHER_API_KEY")
	if api_key.is_empty():
		print("[RealWorld] No weather API key - using time-based weather")
		_apply_default_weather()
		return

	# Make HTTP request
	var url = "%s?lat=%s&lon=%s&appid=%s&units=metric" % [
		OPENWEATHER_URL, latitude, longitude, api_key
	]

	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_weather_response.bind(http))
	http.request(url)

func _on_weather_response(result: int, code: int, headers: PackedStringArray, body: PackedByteArray, http: HTTPRequest) -> void:
	http.queue_free()

	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		print("[RealWorld] Weather fetch failed")
		return

	var json = JSON.parse_string(body.get_string_from_utf8())
	if json == null:
		return

	current_weather = {
		"condition": json.get("weather", [{}])[0].get("main", "Clear"),
		"description": json.get("weather", [{}])[0].get("description", ""),
		"temperature": json.get("main", {}).get("temp", 20),
		"humidity": json.get("main", {}).get("humidity", 50),
		"wind_speed": json.get("wind", {}).get("speed", 0),
		"clouds": json.get("clouds", {}).get("all", 0),
		"sunrise": json.get("sys", {}).get("sunrise", 0),
		"sunset": json.get("sys", {}).get("sunset", 0)
	}

	print("[RealWorld] Weather: %s (%.1f°C)" % [current_weather.condition, current_weather.temperature])
	weather_updated.emit(current_weather)
	_apply_weather_effects()

func _apply_default_weather() -> void:
	# Simple time-based weather simulation
	var hour = Time.get_time_dict_from_system()["hour"]

	current_weather = {
		"condition": "Clear",
		"temperature": 20,
		"humidity": 50,
		"is_day": hour >= 6 and hour < 20
	}

	weather_updated.emit(current_weather)

func _apply_weather_effects() -> void:
	var condition = current_weather.get("condition", "Clear")
	var effects = weather_effects.get(condition, weather_effects["Clear"])

	# Apply to game environment
	# These would connect to your actual weather system
	print("[RealWorld] Applying weather: %s" % condition)

	# Check if day or night
	var current_time = Time.get_unix_time_from_system()
	var sunrise = current_weather.get("sunrise", 0)
	var sunset = current_weather.get("sunset", 0)

	if sunrise > 0 and sunset > 0:
		is_daytime = current_time >= sunrise and current_time < sunset
	else:
		var hour = Time.get_time_dict_from_system()["hour"]
		is_daytime = hour >= 6 and hour < 20

func get_weather_for_npc_dialogue() -> String:
	"""Get weather description for NPC dialogue"""
	var condition = current_weather.get("condition", "Clear")
	var temp = current_weather.get("temperature", 20)

	match condition:
		"Clear":
			if is_daytime:
				return "What a beautiful sunny day!"
			else:
				return "Clear skies tonight - perfect for stargazing!"
		"Clouds":
			return "It's a bit cloudy today."
		"Rain":
			return "It's raining! Perfect weather for indoor learning!"
		"Snow":
			return "Look at the snow! Winter wonderland!"
		"Thunderstorm":
			return "There's a storm outside! We're safe and cozy in here."
		_:
			return "Nice weather we're having!"

# ============================================================================
# NIGHT SKY SYSTEM
# ============================================================================

func fetch_night_sky() -> void:
	if latitude == 0.0 and longitude == 0.0:
		print("[RealWorld] No location for night sky")
		return

	# Calculate visible celestial objects
	_calculate_night_sky()

func _calculate_night_sky() -> void:
	"""Calculate what's visible in the night sky right now"""
	var now = Time.get_datetime_dict_from_system()

	# Basic astronomical calculations
	# (In production, use a proper astronomy library or API)

	current_sky = {
		"moon_phase": _calculate_moon_phase(),
		"visible_planets": _get_visible_planets(),
		"constellations": _get_visible_constellations(),
		"special_events": _check_special_events()
	}

	sky_updated.emit(current_sky)
	print("[RealWorld] Night sky updated - Moon: %s" % current_sky.moon_phase)

func _calculate_moon_phase() -> String:
	"""Calculate current moon phase"""
	# Simplified moon phase calculation
	var now = Time.get_unix_time_from_system()
	var lunar_cycle = 29.53059  # days
	var known_new_moon = 1704067200  # Jan 1, 2024 new moon (Unix timestamp)

	var days_since = (now - known_new_moon) / 86400.0
	var phase = fmod(days_since, lunar_cycle) / lunar_cycle

	if phase < 0.03 or phase > 0.97:
		return "New Moon"
	elif phase < 0.22:
		return "Waxing Crescent"
	elif phase < 0.28:
		return "First Quarter"
	elif phase < 0.47:
		return "Waxing Gibbous"
	elif phase < 0.53:
		return "Full Moon"
	elif phase < 0.72:
		return "Waning Gibbous"
	elif phase < 0.78:
		return "Last Quarter"
	else:
		return "Waning Crescent"

func _get_visible_planets() -> Array[String]:
	"""Get planets visible tonight (simplified)"""
	# In production, calculate based on orbital positions
	var month = Time.get_date_dict_from_system()["month"]

	# Simplified: different planets visible in different seasons
	match month:
		1, 2, 3:
			return ["Mars", "Jupiter"]
		4, 5, 6:
			return ["Venus", "Saturn"]
		7, 8, 9:
			return ["Jupiter", "Saturn"]
		10, 11, 12:
			return ["Venus", "Mars", "Jupiter"]
		_:
			return ["Jupiter"]

func _get_visible_constellations() -> Array[Dictionary]:
	"""Get constellations visible from player's location"""
	var month = Time.get_date_dict_from_system()["month"]
	var hour = Time.get_time_dict_from_system()["hour"]

	# Northern hemisphere winter constellations
	var winter_constellations = [
		{"name": "Orion", "description": "The Hunter - look for the three stars in a row (his belt)!"},
		{"name": "Taurus", "description": "The Bull - find the bright red star Aldebaran!"},
		{"name": "Gemini", "description": "The Twins - two bright stars side by side!"}
	]

	# Summer constellations
	var summer_constellations = [
		{"name": "Scorpius", "description": "The Scorpion - look for the curved tail!"},
		{"name": "Sagittarius", "description": "The Archer - shaped like a teapot!"},
		{"name": "Cygnus", "description": "The Swan - also called the Northern Cross!"}
	]

	# Always visible (circumpolar from mid-latitudes)
	var always_visible = [
		{"name": "Ursa Major", "description": "The Great Bear - contains the Big Dipper!"},
		{"name": "Ursa Minor", "description": "The Little Bear - the North Star is at the end of its tail!"},
		{"name": "Cassiopeia", "description": "The Queen - shaped like a W or M!"}
	]

	var visible: Array[Dictionary] = []
	visible.append_array(always_visible)

	if month in [11, 12, 1, 2, 3]:
		visible.append_array(winter_constellations)
	else:
		visible.append_array(summer_constellations)

	return visible

func _check_special_events() -> Array[Dictionary]:
	"""Check for meteor showers, eclipses, etc."""
	var now = Time.get_date_dict_from_system()
	var month = now["month"]
	var day = now["day"]

	var events: Array[Dictionary] = []

	# Major meteor showers
	if month == 8 and day >= 10 and day <= 14:
		events.append({
			"name": "Perseid Meteor Shower",
			"description": "Look for shooting stars! Make a wish!"
		})
	elif month == 12 and day >= 12 and day <= 16:
		events.append({
			"name": "Geminid Meteor Shower",
			"description": "One of the best meteor showers of the year!"
		})

	return events

func get_stargazing_dialogue() -> String:
	"""Get educational dialogue about tonight's sky"""
	if is_daytime:
		return "The stars are still there during the day - the Sun is just too bright to see them!"

	var moon = current_sky.get("moon_phase", "Unknown")
	var constellations = current_sky.get("constellations", [])
	var planets = current_sky.get("visible_planets", [])
	var events = current_sky.get("special_events", [])

	var dialogue = "Tonight's sky is beautiful!\n\n"
	dialogue += "🌙 Moon Phase: %s\n\n" % moon

	if planets.size() > 0:
		dialogue += "🪐 Visible Planets: %s\n\n" % ", ".join(planets)

	if constellations.size() > 0:
		dialogue += "⭐ Look for these constellations:\n"
		for constellation in constellations.slice(0, 3):  # Show top 3
			dialogue += "  • %s - %s\n" % [constellation.name, constellation.description]

	if events.size() > 0:
		dialogue += "\n🌟 SPECIAL EVENT: %s\n%s" % [events[0].name, events[0].description]

	return dialogue

# ============================================================================
# TIMERS
# ============================================================================

func _on_weather_timer() -> void:
	fetch_weather()

func _on_sky_timer() -> void:
	if not is_daytime:
		fetch_night_sky()

# ============================================================================
# EDUCATIONAL FEATURES
# ============================================================================

func get_weather_quest() -> Dictionary:
	"""Generate a quest based on current weather"""
	var condition = current_weather.get("condition", "Clear")

	match condition:
		"Rain":
			return {
				"id": "WEATHER001",
				"name": "Rainy Day Science",
				"description": "It's raining outside! Let's learn about the water cycle!",
				"xp": 25,
				"gold": 15
			}
		"Snow":
			return {
				"id": "WEATHER002",
				"name": "Snowflake Wonder",
				"description": "It's snowing! Did you know every snowflake is unique?",
				"xp": 25,
				"gold": 15
			}
		"Clear":
			if not is_daytime:
				return {
					"id": "WEATHER003",
					"name": "Stargazer Quest",
					"description": "Clear skies tonight! Let's learn about the stars!",
					"xp": 30,
					"gold": 20
				}
		_:
			pass

	return {}

func get_astronomy_fact() -> String:
	"""Get a random astronomy fact"""
	var facts = [
		"The Sun is so big that about 1.3 million Earths could fit inside it!",
		"A day on Venus is longer than a year on Venus!",
		"The footprints on the Moon will stay there for millions of years!",
		"Jupiter's Great Red Spot is a storm that's been raging for over 300 years!",
		"Saturn's rings are mostly made of ice and rock!",
		"There are more stars in the universe than grains of sand on Earth!",
		"Light from the Sun takes about 8 minutes to reach Earth!",
		"The North Star (Polaris) has been used for navigation for thousands of years!"
	]
	return facts[randi() % facts.size()]
