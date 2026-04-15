extends Node
class_name MLAutomationEngine
## Machine Learning engine for smart home automation suggestions
## Learns user patterns and suggests optimal automations

signal automation_suggestion_generated(suggestion: Dictionary)
signal pattern_detected(pattern: Dictionary)
signal user_behavior_updated(behavior: Dictionary)
signal ml_model_updated(accuracy: float)

@export var learning_enabled: bool = true
@export var min_data_points: int = 50  # Minimum data points before making suggestions
@export var confidence_threshold: float = 0.7  # Minimum confidence for suggestions
@export var learning_interval: float = 300.0  # seconds between learning cycles

var user_patterns: Dictionary = {}
var device_usage_history: Array[Dictionary] = []
var automation_effectiveness: Dictionary = {}
var time_based_patterns: Dictionary = {}
var context_patterns: Dictionary = {}
var learning_timer: Timer
var ml_model: Dictionary = {}

# Pattern types
const PATTERN_TYPES = ["time_based", "device_correlation", "user_behavior", "environmental", "seasonal"]

func _ready() -> void:
	_load_ml_data()
	_setup_learning_timer()
	_connect_signals()

func _load_ml_data() -> void:
	# Load existing patterns and model data
	var patterns_file = FileAccess.open("res://data/ml_patterns.json", FileAccess.READ)
	if patterns_file:
		var json_string = patterns_file.get_as_text()
		patterns_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			user_patterns = json.data
	
	var model_file = FileAccess.open("res://data/ml_model.json", FileAccess.READ)
	if model_file:
		var json_string = model_file.get_as_text()
		model_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			ml_model = json.data

func _setup_learning_timer() -> void:
	learning_timer = Timer.new()
	learning_timer.wait_time = learning_interval
	learning_timer.timeout.connect(_learning_cycle)
	add_child(learning_timer)
	learning_timer.start()

func _connect_signals() -> void:
	if SmartHome.smart_home_manager:
		SmartHome.smart_home_manager.device_state_changed.connect(_on_device_state_changed)
		SmartHome.smart_home_manager.automation_triggered.connect(_on_automation_triggered)
		SmartHome.smart_home_manager.scene_activated.connect(_on_scene_activated)

func _learning_cycle() -> void:
	if not learning_enabled:
		return
	
	# Collect recent data
	_collect_usage_data()
	
	# Analyze patterns
	_analyze_time_patterns()
	_analyze_device_correlations()
	_analyze_user_behavior()
	_analyze_environmental_patterns()
	
	# Generate suggestions
	_generate_automation_suggestions()
	
	# Update ML model
	_update_ml_model()
	
	# Save learned data
	_save_ml_data()

func _collect_usage_data() -> void:
	var current_time = Time.get_datetime_dict_from_system()
	var devices = SmartHome.smart_home_manager.devices
	
	var data_point = {
		"timestamp": Time.get_unix_time_from_system(),
		"hour": current_time.hour,
		"day_of_week": current_time.weekday,
		"month": current_time.month,
		"season": _get_season(current_time.month),
		"devices": {},
		"temperature": _get_average_temperature(),
		"weather": _get_weather_condition(),
		"user_presence": _detect_user_presence()
	}
	
	# Collect device states
	for device_id in devices:
		var device = devices[device_id]
		data_point.devices[device_id] = {
			"type": device.get("type", ""),
			"state": device.get("state", {}),
			"power_consumption": _calculate_device_power(device_id, device)
		}
	
	device_usage_history.append(data_point)
	
	# Keep only last 30 days of data
	var cutoff_time = Time.get_unix_time_from_system() - (30 * 24 * 3600)
	device_usage_history = device_usage_history.filter(func(dp): return dp.timestamp > cutoff_time)

func _analyze_time_patterns() -> void:
	if device_usage_history.size() < min_data_points:
		return
	
	var time_patterns = {}
	
	for data_point in device_usage_history:
		var hour = data_point.hour
		var day_of_week = data_point.day_of_week
		
		if not time_patterns.has(hour):
			time_patterns[hour] = {
				"weekday": {},
				"weekend": {},
				"total_occurrences": 0
			}
		
		var is_weekend = day_of_week == 0 or day_of_week == 6
		var day_type = "weekend" if is_weekend else "weekday"
		
		for device_id in data_point.devices:
			var device_data = data_point.devices[device_id]
			if not time_patterns[hour][day_type].has(device_id):
				time_patterns[hour][day_type][device_id] = {
					"on_count": 0,
					"off_count": 0,
					"total_count": 0,
					"average_brightness": 0.0,
					"average_temperature": 0.0
				}
			
			var pattern = time_patterns[hour][day_type][device_id]
			pattern.total_count += 1
			time_patterns[hour].total_occurrences += 1
			
			var is_on = _is_device_on(device_data.type, device_data.state)
			if is_on:
				pattern.on_count += 1
			else:
				pattern.off_count += 1
			
			# Collect average values
			if device_data.type == "light":
				pattern.average_brightness += device_data.state.get("brightness", 255)
			elif device_data.type == "climate":
				pattern.average_temperature += device_data.state.get("target_temperature", 72)
	
	# Calculate probabilities and identify strong patterns
	for hour in time_patterns:
		for day_type in time_patterns[hour]:
			if day_type == "total_occurrences":
				continue
			
			for device_id in time_patterns[hour][day_type]:
				var pattern = time_patterns[hour][day_type][device_id]
				if pattern.total_count > 0:
					pattern.on_probability = float(pattern.on_count) / pattern.total_count
					pattern.average_brightness /= pattern.total_count
					pattern.average_temperature /= pattern.total_count
	
	time_based_patterns = time_patterns

func _analyze_device_correlations() -> void:
	if device_usage_history.size() < min_data_points:
		return
	
	var correlations = {}
	var device_states = {}
	
	# Track device state changes over time
	for data_point in device_usage_history:
		var timestamp = data_point.timestamp
		
		for device_id in data_point.devices:
			var device_data = data_point.devices[device_id]
			var state_hash = _hash_device_state(device_data.state)
			
			if not correlations.has(device_id):
				correlations[device_id] = {}
			
			# Check correlations with other devices
			for other_device_id in data_point.devices:
				if device_id == other_device_id:
					continue
				
				var other_device_data = data_point.devices[other_device_id]
				var other_state_hash = _hash_device_state(other_device_data.state)
				
				if not correlations[device_id].has(other_device_id):
					correlations[device_id][other_device_id] = {
						"co_occurrences": {},
						"total_occurrences": 0
					}
				
				var correlation = correlations[device_id][other_device_id]
				correlation.total_occurrences += 1
				
				var state_pair = str(state_hash) + "_" + str(other_state_hash)
				if not correlation.co_occurrences.has(state_pair):
					correlation.co_occurrences[state_pair] = 0
				correlation.co_occurrences[state_pair] += 1
	
	# Calculate correlation strengths
	for device_id in correlations:
		for other_device_id in correlations[device_id]:
			var correlation = correlations[device_id][other_device_id]
			
			for state_pair in correlation.co_occurrences:
				var count = correlation.co_occurrences[state_pair]
				var probability = float(count) / correlation.total_occurrences
				
				if probability > 0.8:  # Strong correlation
					_create_correlation_suggestion(device_id, other_device_id, state_pair, probability)

func _analyze_user_behavior() -> void:
	if device_usage_history.size() < min_data_points:
		return
	
	var behavior_patterns = {}
	
	# Analyze user presence and activity patterns
	for data_point in device_usage_history:
		var presence = data_point.user_presence
		var hour = data_point.hour
		var day_type = "weekend" if data_point.day_of_week == 0 or data_point.day_of_week == 6 else "weekday"
		
		if not behavior_patterns.has(presence):
			behavior_patterns[presence] = {}
		
		if not behavior_patterns[presence].has(day_type):
			behavior_patterns[presence][day_type] = {}
		
		if not behavior_patterns[presence][day_type].has(hour):
			behavior_patterns[presence][day_type][hour] = {
				"device_usage": {},
				"scene_activations": 0,
				"total_occurrences": 0
			}
		
		var pattern = behavior_patterns[presence][day_type][hour]
		pattern.total_occurrences += 1
		
		# Track device usage during presence
		for device_id in data_point.devices:
			var device_data = data_point.devices[device_id]
			if _is_device_on(device_data.type, device_data.state):
				if not pattern.device_usage.has(device_id):
					pattern.device_usage[device_id] = 0
				pattern.device_usage[device_id] += 1
	
	context_patterns["user_behavior"] = behavior_patterns

func _analyze_environmental_patterns() -> void:
	if device_usage_history.size() < min_data_points:
		return
	
	var env_patterns = {}
	
	for data_point in device_usage_history:
		var temperature = data_point.temperature
		var weather = data_point.weather
		var season = data_point.season
		
		if not env_patterns.has(season):
			env_patterns[season] = {}
		
		if not env_patterns[season].has(weather):
			env_patterns[season][weather] = {
				"temperature_ranges": {},
				"device_usage": {},
				"total_occurrences": 0
			}
		
		var pattern = env_patterns[season][weather]
		pattern.total_occurrences += 1
		
		# Categorize temperature ranges
		var temp_range = _get_temperature_range(temperature)
		if not pattern.temperature_ranges.has(temp_range):
			pattern.temperature_ranges[temp_range] = {}
		
		# Track device usage by temperature
		for device_id in data_point.devices:
			var device_data = data_point.devices[device_id]
			if _is_device_on(device_data.type, device_data.state):
				if not pattern.device_usage.has(device_id):
					pattern.device_usage[device_id] = 0
				pattern.device_usage[device_id] += 1
	
	context_patterns["environmental"] = env_patterns

func _generate_automation_suggestions() -> void:
	var suggestions = []
	
	# Generate time-based suggestions
	suggestions.append_array(_generate_time_suggestions())
	
	# Generate correlation-based suggestions
	suggestions.append_array(_generate_correlation_suggestions())
	
	# Generate behavior-based suggestions
	suggestions.append_array(_generate_behavior_suggestions())
	
	# Generate environmental suggestions
	suggestions.append_array(_generate_environmental_suggestions())
	
	# Filter by confidence and emit
	for suggestion in suggestions:
		var confidence = suggestion.get("confidence", 0.0)
		if confidence >= confidence_threshold:
			automation_suggestion_generated.emit(suggestion)

func _generate_time_suggestions() -> Array[Dictionary]:
	var suggestions = []
	var current_time = Time.get_datetime_dict_from_system()
	var current_hour = current_time.hour
	var day_type = "weekend" if current_time.weekday == 0 or current_time.weekday == 6 else "weekday"
	
	if not time_based_patterns.has(current_hour):
		return suggestions
	
	var hour_patterns = time_based_patterns[current_hour]
	if not hour_patterns.has(day_type):
		return suggestions
	
	for device_id in hour_patterns[day_type]:
		var pattern = hour_patterns[day_type][device_id]
		var on_probability = pattern.get("on_probability", 0.0)
		
		if on_probability > 0.8:  # Strong pattern
			var current_state = SmartHome.get_device_state(device_id)
			var is_currently_on = _is_device_on("", current_state)
			
			if not is_currently_on:
				suggestions.append({
					"type": "time_based",
					"device_id": device_id,
					"confidence": on_probability,
					"title": "Scheduled Device Activation",
					"description": "Based on patterns, " + device_id + " is usually turned on at this time",
					"action": "turn_on",
					"parameters": _get_optimal_parameters(device_id, pattern),
					"priority": "medium"
				})
	
	return suggestions

func _generate_correlation_suggestions() -> Array[Dictionary]:
	var suggestions = []
	
	# This would be based on the correlation analysis
	# For now, return empty array as correlation analysis is complex
	return suggestions

func _generate_behavior_suggestions() -> Array[Dictionary]:
	var suggestions = []
	
	if not context_patterns.has("user_behavior"):
		return suggestions
	
	var current_time = Time.get_datetime_dict_from_system()
	var current_hour = current_time.hour
	var day_type = "weekend" if current_time.weekday == 0 or current_time.weekday == 6 else "weekday"
	var presence = _detect_user_presence()
	
	var behavior_patterns = context_patterns.user_behavior
	if not behavior_patterns.has(presence) or not behavior_patterns[presence].has(day_type):
		return suggestions
	
	if not behavior_patterns[presence][day_type].has(current_hour):
		return suggestions
	
	var pattern = behavior_patterns[presence][day_type][current_hour]
	
	for device_id in pattern.device_usage:
		var usage_count = pattern.device_usage[device_id]
		var probability = float(usage_count) / pattern.total_occurrences
		
		if probability > 0.7:
			var current_state = SmartHome.get_device_state(device_id)
			var is_currently_on = _is_device_on("", current_state)
			
			if not is_currently_on and presence == "present":
				suggestions.append({
					"type": "behavior_based",
					"device_id": device_id,
					"confidence": probability,
					"title": "User Behavior Suggestion",
					"description": "Based on your patterns, you usually use " + device_id + " when you're home at this time",
					"action": "turn_on",
					"priority": "medium"
				})
	
	return suggestions

func _generate_environmental_suggestions() -> Array[Dictionary]:
	var suggestions = []
	
	if not context_patterns.has("environmental"):
		return suggestions
	
	var current_time = Time.get_datetime_dict_from_system()
	var current_season = _get_season(current_time.month)
	var current_weather = _get_weather_condition()
	var current_temp = _get_average_temperature()
	var temp_range = _get_temperature_range(current_temp)
	
	var env_patterns = context_patterns.environmental
	if not env_patterns.has(current_season) or not env_patterns[current_season].has(current_weather):
		return suggestions
	
	var pattern = env_patterns[current_season][current_weather]
	
	# Suggest climate adjustments based on environmental patterns
	var climate_devices = SmartHome.get_devices_by_type("climate")
	for device_id in climate_devices:
		var usage_count = pattern.device_usage.get(device_id, 0)
		if usage_count > 0:
			var probability = float(usage_count) / pattern.total_occurrences
			
			if probability > 0.6:
				var optimal_temp = _get_optimal_temperature_for_conditions(current_season, current_weather, temp_range)
				var current_state = SmartHome.get_device_state(device_id)
				var current_temp_setting = current_state.get("target_temperature", 72)
				
				if abs(current_temp_setting - optimal_temp) > 3:
					suggestions.append({
						"type": "environmental",
						"device_id": device_id,
						"confidence": probability,
						"title": "Environmental Optimization",
						"description": "Based on current weather conditions, optimal temperature would be " + str(optimal_temp) + "°F",
						"action": "adjust_temperature",
						"parameters": {"target_temperature": optimal_temp},
						"priority": "high"
					})
	
	return suggestions

func _update_ml_model() -> void:
	# Calculate model accuracy based on successful suggestions
	var total_suggestions = automation_effectiveness.size()
	var successful_suggestions = 0
	
	for suggestion_id in automation_effectiveness:
		var effectiveness = automation_effectiveness[suggestion_id]
		if effectiveness.get("accepted", false):
			successful_suggestions += 1
	
	var accuracy = float(successful_suggestions) / total_suggestions if total_suggestions > 0 else 0.0
	
	ml_model = {
		"version": "1.0",
		"last_updated": Time.get_unix_time_from_system(),
		"accuracy": accuracy,
		"data_points": device_usage_history.size(),
		"patterns_detected": user_patterns.size(),
		"learning_enabled": learning_enabled
	}
	
	ml_model_updated.emit(accuracy)

func _save_ml_data() -> void:
	# Save patterns
	var patterns_file = FileAccess.open("res://data/ml_patterns.json", FileAccess.WRITE)
	if patterns_file:
		patterns_file.store_string(JSON.stringify(user_patterns))
		patterns_file.close()
	
	# Save model
	var model_file = FileAccess.open("res://data/ml_model.json", FileAccess.WRITE)
	if model_file:
		model_file.store_string(JSON.stringify(ml_model))
		model_file.close()

# Helper functions
func _get_season(month: int) -> String:
	match month:
		12, 1, 2:
			return "winter"
		3, 4, 5:
			return "spring"
		6, 7, 8:
			return "summer"
		9, 10, 11:
			return "autumn"
		_:
			return "unknown"

func _get_average_temperature() -> float:
	# This would get actual temperature from sensors
	# For now, return a simulated value
	return 72.0

func _get_weather_condition() -> String:
	# This would get actual weather from a weather API
	# For now, return a simulated value
	return "clear"

func _detect_user_presence() -> String:
	# This would detect user presence using various sensors
	# For now, return a simulated value
	return "present"

func _is_device_on(device_type: String, state: Dictionary) -> bool:
	match device_type:
		"light", "media_player", "switch":
			return state.get("on", false)
		"climate":
			return state.get("mode", "off") != "off"
		_:
			return state.get("on", false)

func _hash_device_state(state: Dictionary) -> int:
	var hash = 0
	for key in state:
		hash += hash * 31 + state.get(key, 0)
	return hash

func _calculate_device_power(device_id: String, device: Dictionary) -> float:
	# This would calculate actual power consumption
	# For now, return a simulated value
	return 100.0

func _get_temperature_range(temperature: float) -> String:
	if temperature < 50:
		return "cold"
	elif temperature < 70:
		return "cool"
	elif temperature < 80:
		return "warm"
	else:
		return "hot"

func _get_optimal_temperature_for_conditions(season: String, weather: String, temp_range: String) -> float:
	# This would return optimal temperature based on learned patterns
	# For now, return a reasonable default
	match season:
		"winter":
			return 70.0
		"summer":
			return 75.0
		_:
			return 72.0

func _get_optimal_parameters(device_id: String, pattern: Dictionary) -> Dictionary:
	var parameters = {}
	
	var device = SmartHome.smart_home_manager.devices.get(device_id, {})
	var device_type = device.get("type", "")
	
	match device_type:
		"light":
			if pattern.has("average_brightness"):
				parameters["brightness"] = int(pattern.average_brightness)
		"climate":
			if pattern.has("average_temperature"):
				parameters["target_temperature"] = int(pattern.average_temperature)
	
	return parameters

func _create_correlation_suggestion(device_id: String, other_device_id: String, state_pair: String, probability: float) -> void:
	var suggestion = {
		"type": "correlation",
		"device_id": device_id,
		"correlated_device": other_device_id,
		"confidence": probability,
		"title": "Device Correlation Detected",
		"description": device_id + " and " + other_device_id + " are often used together",
		"action": "correlated_activation",
		"priority": "low"
	}
	
	automation_suggestion_generated.emit(suggestion)

# Signal handlers
func _on_device_state_changed(device_id: String, state: Dictionary) -> void:
	# This will be handled in the next learning cycle
	pass

func _on_automation_triggered(automation_id: String, trigger_data: Dictionary) -> void:
	# Track automation effectiveness
	if not automation_effectiveness.has(automation_id):
		automation_effectiveness[automation_id] = {
			"trigger_count": 0,
			"accepted": false,
			"effectiveness_score": 0.0
		}
	
	automation_effectiveness[automation_id].trigger_count += 1

func _on_scene_activated(scene_name: String) -> void:
	# Track scene activation patterns
	pass

# Public API
func get_ml_insights() -> Dictionary:
	return {
		"patterns_detected": user_patterns.size(),
		"data_points": device_usage_history.size(),
		"model_accuracy": ml_model.get("accuracy", 0.0),
		"learning_enabled": learning_enabled,
		"suggestions_generated": automation_effectiveness.size()
	}

func enable_learning(enabled: bool) -> void:
	learning_enabled = enabled
	if enabled and learning_timer.is_stopped():
		learning_timer.start()
	elif not enabled and not learning_timer.is_stopped():
		learning_timer.stop()

func set_confidence_threshold(threshold: float) -> void:
	confidence_threshold = max(0.0, min(1.0, threshold))

func get_pattern_summary() -> Dictionary:
	return {
		"time_patterns": time_based_patterns.size(),
		"correlation_patterns": 0,  # Would be calculated
		"behavior_patterns": context_patterns.get("user_behavior", {}).size(),
		"environmental_patterns": context_patterns.get("environmental", {}).size()
	}

func reset_learning() -> void:
	user_patterns.clear()
	device_usage_history.clear()
	automation_effectiveness.clear()
	time_based_patterns.clear()
	context_patterns.clear()
	ml_model.clear()
	
	_save_ml_data()
