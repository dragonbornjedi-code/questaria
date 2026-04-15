extends Node
class_name EnergyMonitor
## Energy monitoring and optimization system for Questaria smart home

signal energy_consumption_updated(total_consumption: float, device_breakdown: Dictionary)
signal energy_optimization_suggestion(suggestion: Dictionary)
signal peak_usage_alert(current_usage: float, threshold: float)
signal energy_goal_progress(goal: String, current: float, target: float)

@export var monitoring_interval: float = 60.0  # seconds
@export var peak_threshold: float = 5000.0  # watts
@export var enable_optimization: bool = true
@export var enable_alerts: bool = true

var energy_data: Dictionary = {}
var device_power_ratings: Dictionary = {}
var consumption_history: Array[float] = []
var optimization_suggestions: Array[Dictionary] = []
var energy_goals: Dictionary = {}
var monitoring_timer: Timer

# Device power consumption estimates (watts)
const DEFAULT_POWER_RATINGS = {
	"light": 60.0,
	"climate": 3500.0,
	"media_player": 150.0,
	"switch": 5.0,
	"lock": 10.0,
	"camera": 20.0,
	"sensor": 5.0
}

func _ready() -> void:
	_load_energy_data()
	_setup_monitoring_timer()
	_connect_smart_home_signals()

func _load_energy_data() -> void:
	# Load device power ratings
	var power_file = FileAccess.open("res://data/device_power_ratings.json", FileAccess.READ)
	if power_file:
		var json_string = power_file.get_as_text()
		power_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			device_power_ratings = json.data
	
	# Load energy goals
	var goals_file = FileAccess.open("res://data/energy_goals.json", FileAccess.READ)
	if goals_file:
		var json_string = goals_file.get_as_text()
		goals_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			energy_goals = json.data
	
	# Merge with default ratings
	for device_type in DEFAULT_POWER_RATINGS:
		if not device_power_ratings.has(device_type):
			device_power_ratings[device_type] = DEFAULT_POWER_RATINGS[device_type]

func _setup_monitoring_timer() -> void:
	monitoring_timer = Timer.new()
	monitoring_timer.wait_time = monitoring_interval
	monitoring_timer.timeout.connect(_monitor_energy_consumption)
	add_child(monitoring_timer)
	monitoring_timer.start()

func _connect_smart_home_signals() -> void:
	if SmartHome.smart_home_manager:
		SmartHome.smart_home_manager.device_state_changed.connect(_on_device_state_changed)

func _monitor_energy_consumption() -> void:
	var total_consumption = 0.0
	var device_breakdown = {}
	
	# Calculate consumption for each device
	var devices = SmartHome.smart_home_manager.devices
	
	for device_id in devices:
		var device = devices[device_id]
		var consumption = _calculate_device_consumption(device_id, device)
		
		if consumption > 0:
			device_breakdown[device_id] = consumption
			total_consumption += consumption
	
	# Store energy data
	energy_data["current_consumption"] = total_consumption
	energy_data["device_breakdown"] = device_breakdown
	energy_data["timestamp"] = Time.get_unix_time_from_system()
	
	# Update consumption history
	consumption_history.append(total_consumption)
	if consumption_history.size() > 1440:  # Keep 24 hours of data (1-minute intervals)
		consumption_history.pop_front()
	
	# Emit update signal
	energy_consumption_updated.emit(total_consumption, device_breakdown)
	
	# Check for peak usage alerts
	if enable_alerts and total_consumption > peak_threshold:
		peak_usage_alert.emit(total_consumption, peak_threshold)
	
	# Generate optimization suggestions
	if enable_optimization:
		_generate_optimization_suggestions(total_consumption, device_breakdown)
	
	# Check energy goals
	_check_energy_goals()

func _calculate_device_consumption(device_id: String, device: Dictionary) -> float:
	var device_type = device.get("type", "")
	var state = device.get("state", {})
	var base_power = device_power_ratings.get(device_type, 0.0)
	
	# Check if device is on
	if not _is_device_on(device_type, state):
		return 0.0
	
	var consumption = base_power
	
	# Adjust based on device state
	match device_type:
		"light":
			var brightness = state.get("brightness", 255) / 255.0
			consumption *= brightness
		"climate":
			var target_temp = state.get("target_temperature", 72)
			var current_temp = state.get("temperature", 72)
			var temp_diff = abs(target_temp - current_temp)
			consumption *= (1.0 + temp_diff * 0.1)  # More power for larger temp differences
		"media_player":
			var volume = state.get("volume", 0.5)
			consumption *= (0.5 + volume)  # Volume affects power consumption
	
	return consumption

func _is_device_on(device_type: String, state: Dictionary) -> bool:
	match device_type:
		"light", "media_player", "switch":
			return state.get("on", false)
		"climate":
			var mode = state.get("mode", "off")
			return mode != "off"
		"lock":
			return true  # Locks consume power when locked or unlocked
		"camera":
			return state.get("recording", false) or state.get("motion_detected", false)
		"sensor":
			return true  # Sensors always consume some power
		_:
			return state.get("on", false)

func _generate_optimization_suggestions(total_consumption: float, device_breakdown: Dictionary) -> void:
	optimization_suggestions.clear()
	
	# Find high-consumption devices
	var sorted_devices = []
	for device_id in device_breakdown:
		sorted_devices.append([device_id, device_breakdown[device_id]])
	
	sorted_devices.sort_custom(func(a, b): return a[1] > b[1])
	
	# Generate suggestions for top consumers
	for i in range(min(3, sorted_devices.size())):
		var device_id = sorted_devices[i][0]
		var consumption = sorted_devices[i][1]
		var device = SmartHome.smart_home_manager.devices.get(device_id, {})
		var device_type = device.get("type", "")
		
		var suggestion = _create_optimization_suggestion(device_id, device_type, consumption)
		if suggestion:
			optimization_suggestions.append(suggestion)
	
	# Time-based suggestions
	var current_hour = Time.get_datetime_dict_from_system().hour
	if current_hour >= 22 or current_hour <= 6:  # Night time
		optimization_suggestions.append({
			"type": "time_based",
			"priority": "medium",
			"title": "Night Energy Saving",
			"description": "Consider reducing lighting and entertainment during night hours",
			"potential_savings": 20.0,
			"action": "activate_energy_saver_scene"
		})
	
	# Emit suggestions
	for suggestion in optimization_suggestions:
		energy_optimization_suggestion.emit(suggestion)

func _create_optimization_suggestion(device_id: String, device_type: String, consumption: float) -> Dictionary:
	var device = SmartHome.smart_home_manager.devices.get(device_id, {})
	var device_name = device.get("name", device_id)
	
	match device_type:
		"light":
			if consumption > 100:
				return {
					"type": "device_optimization",
					"priority": "high",
					"title": "High Lighting Usage",
					"description": device_name + " is consuming significant power. Consider reducing brightness or using energy-efficient bulbs.",
					"device_id": device_id,
					"potential_savings": consumption * 0.3,
					"action": "adjust_brightness"
				}
		"climate":
			if consumption > 3000:
				return {
					"type": "device_optimization",
					"priority": "high",
					"title": "High Climate Control Usage",
					"description": device_name + " is using significant energy. Consider adjusting temperature by 2-3 degrees.",
					"device_id": device_id,
					"potential_savings": consumption * 0.15,
					"action": "adjust_temperature"
				}
		"media_player":
			if consumption > 200:
				return {
					"type": "device_optimization",
					"priority": "medium",
					"title": "High Media Consumption",
					"description": device_name + " is using significant power. Consider reducing volume or turning off when not in use.",
					"device_id": device_id,
					"potential_savings": consumption * 0.5,
					"action": "adjust_volume_or_power_off"
				}
	
	return {}

func _check_energy_goals() -> void:
	for goal_name in energy_goals:
		var goal = energy_goals[goal_name]
		var target = goal.get("target", 0.0)
		var period = goal.get("period", "daily")
		var current = _calculate_period_consumption(period)
		
		var progress = (current / target) * 100.0 if target > 0 else 0.0
		energy_goal_progress.emit(goal_name, current, target)
		
		# Alert if approaching limit
		if progress > 90 and enable_alerts:
			_energy_goal_alert(goal_name, progress)

func _calculate_period_consumption(period: String) -> float:
	var current_time = Time.get_unix_time_from_system()
	var period_start = current_time
	
	match period:
		"hourly":
			period_start = current_time - 3600
		"daily":
			period_start = current_time - 86400
		"weekly":
			period_start = current_time - 604800
		"monthly":
			period_start = current_time - 2592000
		_:
			period_start = current_time - 86400  # Default to daily
	
	# Calculate average consumption over the period
	var samples = int((current_time - period_start) / monitoring_interval)
	if samples > consumption_history.size():
		samples = consumption_history.size()
	
	if samples == 0:
		return 0.0
	
	var total = 0.0
	for i in range(consumption_history.size() - samples, consumption_history.size()):
		total += consumption_history[i]
	
	return total

func _energy_goal_alert(goal_name: String, progress: float) -> void:
	print("[EnergyMonitor] Goal '", goal_name, "' is ", str(progress), "% complete")

func _on_device_state_changed(device_id: String, state: Dictionary) -> void:
	# Immediate recalculation when device state changes
	_monitor_energy_consumption()

# Public API
func get_current_consumption() -> float:
	return energy_data.get("current_consumption", 0.0)

func get_device_consumption(device_id: String) -> float:
	var breakdown = energy_data.get("device_breakdown", {})
	return breakdown.get(device_id, 0.0)

func get_consumption_history() -> Array[float]:
	return consumption_history.duplicate()

func get_optimization_suggestions() -> Array[Dictionary]:
	return optimization_suggestions.duplicate()

func apply_optimization_suggestion(suggestion: Dictionary) -> bool:
	var action = suggestion.get("action", "")
	
	match action:
		"adjust_brightness":
			var device_id = suggestion.get("device_id")
			if device_id:
				SmartHome.set_device_state(device_id, {"brightness": 128})
				return true
		"adjust_temperature":
			var device_id = suggestion.get("device_id")
			if device_id:
				var current_state = SmartHome.get_device_state(device_id)
				var current_temp = current_state.get("target_temperature", 72)
				var new_temp = current_temp + 2 if current_temp < 75 else current_temp - 2
				SmartHome.set_device_state(device_id, {"target_temperature": new_temp})
				return true
		"activate_energy_saver_scene":
			SmartHome.activate_scene("energy_saver")
			return true
		"adjust_volume_or_power_off":
			var device_id = suggestion.get("device_id")
			if device_id:
				SmartHome.set_device_state(device_id, {"on": false})
				return true
	
	return false

func set_energy_goal(goal_name: String, target: float, period: String = "daily") -> void:
	energy_goals[goal_name] = {
		"target": target,
		"period": period,
		"created": Time.get_unix_time_from_system()
	}
	_save_energy_goals()

func remove_energy_goal(goal_name: String) -> void:
	energy_goals.erase(goal_name)
	_save_energy_goals()

func get_energy_goals() -> Dictionary:
	return energy_goals.duplicate()

func _save_energy_goals() -> void:
	var goals_file = FileAccess.open("res://data/energy_goals.json", FileAccess.WRITE)
	if goals_file:
		goals_file.store_string(JSON.stringify(energy_goals))
		goals_file.close()

func get_energy_report() -> Dictionary:
	var report = {
		"current_consumption": get_current_consumption(),
		"device_breakdown": energy_data.get("device_breakdown", {}),
		"consumption_trend": _calculate_consumption_trend(),
		"peak_usage": _calculate_peak_usage(),
		"average_usage": _calculate_average_usage(),
		"estimated_monthly_cost": _estimate_monthly_cost(),
		"optimization_opportunities": optimization_suggestions.size()
	}
	
	return report

func _calculate_consumption_trend() -> String:
	if consumption_history.size() < 10:
		return "insufficient_data"
	
	var recent_avg = 0.0
	var older_avg = 0.0
	
	# Calculate recent average (last 10 samples)
	for i in range(max(0, consumption_history.size() - 10), consumption_history.size()):
		recent_avg += consumption_history[i]
	recent_avg /= 10.0
	
	# Calculate older average (previous 10 samples)
	for i in range(max(0, consumption_history.size() - 20), max(0, consumption_history.size() - 10)):
		older_avg += consumption_history[i]
	older_avg /= 10.0
	
	if recent_avg > older_avg * 1.1:
		return "increasing"
	elif recent_avg < older_avg * 0.9:
		return "decreasing"
	else:
		return "stable"

func _calculate_peak_usage() -> float:
	if consumption_history.is_empty():
		return 0.0
	
	var peak = 0.0
	for value in consumption_history:
		if value > peak:
			peak = value
	
	return peak

func _calculate_average_usage() -> float:
	if consumption_history.is_empty():
		return 0.0
	
	var total = 0.0
	for value in consumption_history:
		total += value
	
	return total / consumption_history.size()

func _estimate_monthly_cost() -> float:
	var daily_average = _calculate_average_usage()
	var monthly_kwh = (daily_average * 24 * 30) / 1000.0  # Convert to kWh
	var rate_per_kwh = 0.12  # Average electricity rate
	
	return monthly_kwh * rate_per_kwh

func start_monitoring() -> void:
	if not monitoring_timer.is_stopped():
		return
	
	monitoring_timer.start()
	print("[EnergyMonitor] Started energy monitoring")

func stop_monitoring() -> void:
	monitoring_timer.stop()
	print("[EnergyMonitor] Stopped energy monitoring")

func is_monitoring_active() -> bool:
	return not monitoring_timer.is_stopped()
