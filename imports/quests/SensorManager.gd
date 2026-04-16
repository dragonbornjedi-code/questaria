extends Node
class_name SensorManager
## SensorManager - Detects available hardware and reports quest category availability
## Checks webcam, microphone, motion sensors (via HA), and other peripherals
## Reports to QuestManager which quest categories can run based on hardware

signal sensors_initialized()
signal sensor_status_changed(sensor_type: String, available: bool)
signal category_availability_changed(category: String, available: bool)
signal ha_sensors_updated(sensors: Array)

const SENSOR_CHECK_INTERVAL := 30.0  # Re-check sensors every 30 seconds

# Hardware availability status
var webcam_available := false
var microphone_available := false
var motion_sensors: Dictionary = {}  # sensor_id -> available
var ha_connected := false

# Category -> required hardware mapping
# Categories that need specific hardware to run their quests
var category_hardware_requirements: Dictionary = {
	"PF": ["motion_sensor"],  # Physical Fitness - motion verification
	"YM": ["motion_sensor"],  # Yoga & Mindfulness - pose detection
	"GM": ["motion_sensor"],  # Gross Motor Skills - movement tracking
	"ER": ["webcam"],  # Emotional Regulation - face expression detection
	"MP": ["microphone"],  # Music & Performing Arts - singing/rhythm
	"LC": ["microphone"],  # Language & Communication - speech
	"VA": ["webcam"],  # Visual Arts - show drawings to camera
}

# Which categories are currently available based on hardware
var available_categories: Dictionary = {}

var _check_timer: Timer
var _ha_connector: Node  # Reference to HAConnector


func _ready() -> void:
	_initialize_categories()
	_setup_check_timer()

	# Find HAConnector if available
	call_deferred("_connect_to_ha")

	# Initial sensor check
	call_deferred("check_all_sensors")
	print("[SensorManager] Ready")


func _initialize_categories() -> void:
	# All 20 categories from the quest system
	var all_categories := [
		"L", "M", "S", "T", "H", "LC",
		"PF", "YM", "GM", "FM",
		"ER", "SS", "SC", "MM",
		"HS", "SA", "MR", "TM",
		"VA", "MP"
	]

	# Start with all categories available (will be disabled if hardware missing)
	for cat in all_categories:
		available_categories[cat] = true


func _setup_check_timer() -> void:
	_check_timer = Timer.new()
	_check_timer.wait_time = SENSOR_CHECK_INTERVAL
	_check_timer.autostart = true
	_check_timer.timeout.connect(_on_check_timer_timeout)
	add_child(_check_timer)


func _connect_to_ha() -> void:
	# Try to find HAConnector in the scene tree
	_ha_connector = _find_ha_connector()

	if _ha_connector:
		if _ha_connector.has_signal("ha_connected"):
			_ha_connector.ha_connected.connect(_on_ha_connected)
		if _ha_connector.has_signal("ha_disconnected"):
			_ha_connector.ha_disconnected.connect(_on_ha_disconnected)
		if _ha_connector.has_signal("motion_detected"):
			_ha_connector.motion_detected.connect(_on_motion_detected)

		ha_connected = _ha_connector.get("is_connected") if _ha_connector.get("is_connected") != null else false
		print("[SensorManager] Connected to HAConnector")
	else:
		print("[SensorManager] HAConnector not found - motion sensors unavailable")


func _find_ha_connector() -> Node:
	# Check autoloads first
	if has_node("/root/HAConnector"):
		return get_node("/root/HAConnector")

	# Search scene tree
	var root := get_tree().root
	return _find_node_by_class(root, "HAConnector")


func _find_node_by_class(node: Node, class_name_str: String) -> Node:
	if node.get_class() == class_name_str or (node.has_method("get_class") and node.get_script() and node.get_script().get_global_name() == class_name_str):
		return node
	for child in node.get_children():
		var found := _find_node_by_class(child, class_name_str)
		if found:
			return found
	return null


## Check all sensors and update availability
func check_all_sensors() -> void:
	var prev_webcam := webcam_available
	var prev_mic := microphone_available

	webcam_available = _detect_webcam()
	microphone_available = _detect_microphone()

	if prev_webcam != webcam_available:
		sensor_status_changed.emit("webcam", webcam_available)
	if prev_mic != microphone_available:
		sensor_status_changed.emit("microphone", microphone_available)

	# Check HA motion sensors if connected
	if ha_connected and _ha_connector:
		_request_ha_sensor_status()

	# Update category availability
	_update_category_availability()

	sensors_initialized.emit()
	print("[SensorManager] Sensors checked - Webcam: %s, Mic: %s, HA: %s" % [
		webcam_available, microphone_available, ha_connected
	])


func _detect_webcam() -> bool:
	# Godot 4 camera detection
	# Check if CameraFeed is available
	var feeds := CameraServer.feeds()
	if feeds.size() > 0:
		print("[SensorManager] Found %d camera feed(s)" % feeds.size())
		return true

	# Fallback: Check if we're on a platform that typically has cameras
	var os_name := OS.get_name()
	match os_name:
		"Android", "iOS":
			# Mobile devices typically have cameras
			# Actual permission may be needed
			return _check_camera_permission()
		"Windows", "macOS", "Linux":
			# Desktop - camera may or may not be available
			# Return false if no feeds detected
			return false
		_:
			return false


func _check_camera_permission() -> bool:
	# On Android, check if camera permission is granted
	if OS.get_name() == "Android":
		return OS.request_permissions()
	return true


func _detect_microphone() -> bool:
	# Check if audio input devices are available
	var input_devices := AudioServer.get_input_device_list()

	if input_devices.size() > 0:
		print("[SensorManager] Found %d audio input device(s): %s" % [
			input_devices.size(),
			", ".join(input_devices)
		])
		return true

	# Fallback for mobile
	var os_name := OS.get_name()
	if os_name in ["Android", "iOS"]:
		return _check_microphone_permission()

	return false


func _check_microphone_permission() -> bool:
	# On mobile, we assume mic exists but may need permission
	if OS.get_name() == "Android":
		return OS.request_permissions()
	return true


func _request_ha_sensor_status() -> void:
	# Request list of motion sensors from Home Assistant
	# This would typically be done via the HAConnector's websocket
	if not _ha_connector:
		return

	# The HAConnector should have a method to query available sensors
	# For now, we'll use the motion sensors we know about from config
	_query_known_motion_sensors()


func _query_known_motion_sensors() -> void:
	# Known motion sensors from HA setup
	var known_sensors := [
		"binary_sensor.bathroom_motion",
		"binary_sensor.bedroom_motion",
		"binary_sensor.living_room_motion",
		"binary_sensor.kitchen_motion"
	]

	# Mark all known sensors as potentially available when HA is connected
	for sensor_id in known_sensors:
		if not sensor_id in motion_sensors:
			motion_sensors[sensor_id] = ha_connected

	ha_sensors_updated.emit(motion_sensors.keys())


## Check if a specific motion sensor is available
func is_motion_sensor_available(sensor_id: String = "") -> bool:
	if not ha_connected:
		return false

	if sensor_id == "":
		# Any motion sensor available?
		return motion_sensors.size() > 0

	return motion_sensors.get(sensor_id, false)


## Update category availability based on hardware
func _update_category_availability() -> void:
	for category in category_hardware_requirements:
		var requirements: Array = category_hardware_requirements[category]
		var was_available: bool = available_categories.get(category, true)
		var is_available := _check_requirements_met(requirements)

		available_categories[category] = is_available

		if was_available != is_available:
			category_availability_changed.emit(category, is_available)
			print("[SensorManager] Category %s availability changed: %s" % [category, is_available])

	# Report to QuestManager if available
	_report_to_quest_manager()


func _check_requirements_met(requirements: Array) -> bool:
	for req in requirements:
		match req:
			"webcam":
				if not webcam_available:
					return false
			"microphone":
				if not microphone_available:
					return false
			"motion_sensor":
				if not is_motion_sensor_available():
					return false
			"wii":
				# Wii controller detection not yet implemented
				pass
	return true


func _report_to_quest_manager() -> void:
	# Find QuestManager and report availability
	var quest_manager: Node = null

	if has_node("/root/QuestManager"):
		quest_manager = get_node("/root/QuestManager")

	if quest_manager and quest_manager.has_method("set_category_hardware_status"):
		quest_manager.set_category_hardware_status(available_categories.duplicate())


## Get hardware status report for a category
func get_category_status(category: String) -> Dictionary:
	var status := {
		"category": category,
		"available": available_categories.get(category, true),
		"required_hardware": category_hardware_requirements.get(category, []),
		"missing_hardware": []
	}

	if category in category_hardware_requirements:
		for req in category_hardware_requirements[category]:
			match req:
				"webcam":
					if not webcam_available:
						status.missing_hardware.append("webcam")
				"microphone":
					if not microphone_available:
						status.missing_hardware.append("microphone")
				"motion_sensor":
					if not is_motion_sensor_available():
						status.missing_hardware.append("motion_sensor")

	return status


## Get full hardware report
func get_hardware_report() -> Dictionary:
	return {
		"webcam": webcam_available,
		"microphone": microphone_available,
		"ha_connected": ha_connected,
		"motion_sensors": motion_sensors.keys(),
		"available_categories": available_categories.duplicate(),
		"unavailable_categories": _get_unavailable_categories()
	}


func _get_unavailable_categories() -> Array:
	var unavailable: Array = []
	for category in available_categories:
		if not available_categories[category]:
			unavailable.append(category)
	return unavailable


## Check if a specific quest can run based on its hardware requirements
func can_quest_run(quest: Resource) -> Dictionary:
	var result := {
		"can_run": true,
		"missing_hardware": [],
		"warnings": []
	}

	if not quest:
		result.can_run = false
		return result

	# Check requires_hardware field from Quest resource
	var required: Array = quest.get("requires_hardware") if quest.get("requires_hardware") else []

	for req in required:
		match req:
			"webcam":
				if not webcam_available:
					result.can_run = false
					result.missing_hardware.append("webcam")
			"microphone":
				if not microphone_available:
					result.can_run = false
					result.missing_hardware.append("microphone")
			"motion_sensor":
				if not is_motion_sensor_available():
					result.can_run = false
					result.missing_hardware.append("motion_sensor")
			"wii":
				result.warnings.append("Wii controller support coming soon")

	# Check verification method
	var verification: String = quest.get("verification_method") if quest.get("verification_method") else "none"
	match verification:
		"motion":
			if not is_motion_sensor_available():
				result.warnings.append("Motion verification unavailable - parent verification will be used")
		"camera":
			if not webcam_available:
				result.warnings.append("Camera verification unavailable - parent verification will be used")
		"audio":
			if not microphone_available:
				result.warnings.append("Audio verification unavailable - parent verification will be used")

	return result


## Request specific permission (mobile platforms)
func request_permission(permission_type: String) -> bool:
	match permission_type:
		"camera":
			if OS.get_name() == "Android":
				return OS.request_permissions()
		"microphone":
			if OS.get_name() == "Android":
				return OS.request_permissions()
	return true


## Manual sensor refresh
func refresh_sensors() -> void:
	check_all_sensors()


# Signal handlers

func _on_ha_connected() -> void:
	ha_connected = true
	sensor_status_changed.emit("ha_connection", true)
	_query_known_motion_sensors()
	_update_category_availability()
	print("[SensorManager] Home Assistant connected")


func _on_ha_disconnected() -> void:
	ha_connected = false
	motion_sensors.clear()
	sensor_status_changed.emit("ha_connection", false)
	_update_category_availability()
	print("[SensorManager] Home Assistant disconnected")


func _on_motion_detected(sensor_id: String) -> void:
	# Mark sensor as confirmed working
	motion_sensors[sensor_id] = true
	print("[SensorManager] Motion confirmed on: %s" % sensor_id)


func _on_check_timer_timeout() -> void:
	check_all_sensors()
