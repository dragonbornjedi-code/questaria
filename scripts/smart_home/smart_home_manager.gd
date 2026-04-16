extends Node
## Smart Home Automation Manager for Questaria
## Central hub for managing all smart home integrations and automations

signal automation_triggered(automation_id: String, trigger_data: Dictionary)
signal device_state_changed(device_id: String, state: Dictionary)
signal scene_activated(scene_name: String)
signal voice_command_received(command: String, confidence: float)

@export var enable_voice_control: bool = true
@export var enable_automations: bool = true
@export var enable_scenes: bool = true
@export var auto_discover_devices: bool = true

# Integration references
var home_assistant: Node
var mqtt_client: Node
var node_red_bridge: Node
var piper_tts: Node
var faster_whisper: Node
var wyoming_protocol: Node
var ps5_bridge: Node

# Smart home data
var devices: Dictionary = {}
var automations: Dictionary = {}
var scenes: Dictionary = {}
var voice_commands: Dictionary = {}

func _ready() -> void:
	_initialize_integrations()
	_load_smart_home_data()
	
	if auto_discover_devices:
		_discover_devices()

func _initialize_integrations() -> void:
	# Initialize Home Assistant (connects to HA Green)
	home_assistant = preload("res://scripts/smart_home/home_assistant_bridge.gd").new()
	add_child(home_assistant)
	home_assistant.device_state_changed.connect(_on_device_state_changed)
	
	# Initialize HA Green proxy nodes for service compatibility
	_initialize_ha_green_proxies()
	
	print("[SmartHomeManager] HA Green integrations initialized")

func _initialize_ha_green_proxies() -> void:
	# Create proxy nodes that route to HA Green services
	# This maintains API compatibility while using HA Green backend
	
	# MQTT proxy - routes through HA Green's MQTT integration
	var mqtt_script = load("res://scripts/smart_home/ha_green_mqtt_proxy.gd")
	mqtt_client = mqtt_script.new()
	add_child(mqtt_client)
	
	# Node-RED proxy - routes through HA Green's Node-RED addon  
	var node_red_script = load("res://scripts/smart_home/ha_green_node_red_proxy.gd")
	node_red_bridge = node_red_script.new()
	add_child(node_red_bridge)
	
	# Voice service proxies - route through HA Green integrations
	if enable_voice_control:
		var piper_script = load("res://scripts/smart_home/ha_green_piper_proxy.gd")
		piper_tts = piper_script.new()
		add_child(piper_tts)
		
		var whisper_script = load("res://scripts/smart_home/ha_green_whisper_proxy.gd")
		faster_whisper = whisper_script.new()
		add_child(faster_whisper)
		
		var wyoming_script = load("res://scripts/smart_home/ha_green_wyoming_proxy.gd")
		wyoming_protocol = wyoming_script.new()
		add_child(wyoming_protocol)
	
	# PS5 Bridge - remains local controller interface
	if FileAccess.file_exists("res://addons/ps5_bridge/ps5_bridge.gd"):
		ps5_bridge = preload("res://addons/ps5_bridge/ps5_bridge.gd").new()
		add_child(ps5_bridge)
	else:
		print("[SmartHome] PS5 Bridge not found, skipping")

func _load_smart_home_data() -> void:
	# Load devices configuration
	var devices_file = FileAccess.open("res://data/smart_home_devices.json", FileAccess.READ)
	if devices_file:
		var json_string = devices_file.get_as_text()
		devices_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			devices = json.data
			print("[SmartHome] Loaded ", devices.size(), " devices")
	
	# Load automations configuration
	var automations_file = FileAccess.open("res://data/smart_home_automations.json", FileAccess.READ)
	if automations_file:
		var json_string = automations_file.get_as_text()
		automations_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			automations = json.data
			print("[SmartHome] Loaded ", automations.size(), " automations")
	
	# Load scenes configuration
	var scenes_file = FileAccess.open("res://data/smart_home_scenes.json", FileAccess.READ)
	if scenes_file:
		var json_string = scenes_file.get_as_text()
		scenes_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			scenes = json.data
			print("[SmartHome] Loaded ", scenes.size(), " scenes")
	
	# Load voice commands
	var voice_file = FileAccess.open("res://data/voice_commands.json", FileAccess.READ)
	if voice_file:
		var json_string = voice_file.get_as_text()
		voice_file.close()
		
		var json = JSON.new()
		if json.parse(json_string) == OK:
			voice_commands = json.data
			print("[SmartHome] Loaded ", voice_commands.size(), " voice commands")

func _discover_devices() -> void:
	print("[SmartHome] Discovering smart home devices...")
	
	# Discover Home Assistant devices (includes MQTT devices through HA Green)
	if home_assistant:
		home_assistant.discover_devices()
		print("[SmartHome] Device discovery through HA Green")

func add_device(device_id: String, device_info: Dictionary) -> void:
	devices[device_id] = device_info
	device_state_changed.emit(device_id, device_info.get("state", {}))
	print("[SmartHome] Added device: ", device_id)

func remove_device(device_id: String) -> void:
	if devices.has(device_id):
		devices.erase(device_id)
		print("[SmartHome] Removed device: ", device_id)

func get_device_state(device_id: String) -> Dictionary:
	if devices.has(device_id):
		return devices[device_id].get("state", {})
	return {}

func set_device_state(device_id: String, state: Dictionary) -> void:
	if not devices.has(device_id):
		return
	
	var device = devices[device_id]
	device.state = state
	
	# Send state change to Home Assistant (handles MQTT internally)
	if home_assistant:
		home_assistant.set_device_state(device_id, state)
		print("[SmartHome] State change sent via HA Green")
	
	device_state_changed.emit(device_id, state)
	
	# Check automations
	if enable_automations:
		_check_automations(device_id, state)

func create_automation(automation_id: String, config: Dictionary) -> void:
	automations[automation_id] = config
	print("[SmartHome] Created automation: ", automation_id)

func trigger_automation(automation_id: String, trigger_data: Dictionary = {}) -> bool:
	if not automations.has(automation_id):
		push_error("[SmartHome] Automation not found: ", automation_id)
		return false
	
	var automation = automations[automation_id]
	if automation.get("enabled", true) == false:
		print("[SmartHome] Automation is disabled: ", automation_id)
		return false
	
	print("[SmartHome] Triggering automation: ", automation_id)
	
	# Execute automation actions
	var actions = automation.get("actions", [])
	for action in actions:
		_execute_automation_action(action)
	
	automation_triggered.emit(automation_id, trigger_data)
	return true

func _execute_automation_action(action: Dictionary) -> void:
	var action_type = action.get("type", "")
	
	match action_type:
		"device_control":
			var device_id = action.get("device_id")
			var device_state = action.get("state", {})
			set_device_state(device_id, device_state)
		
		"scene":
			var scene_name = action.get("scene")
			activate_scene(scene_name)
		
		"notification":
			var message = action.get("message", "")
			send_notification(message)
		
		"voice_announcement":
			var text = action.get("text", "")
			speak_text(text)
		
		"delay":
			var delay = action.get("seconds", 0)
			await get_tree().create_timer(delay).timeout
		
		"node_red_flow":
			var flow_id = action.get("flow_id")
			var flow_data = action.get("data", {})
			# Node-RED flows triggered through HA Green integration
			if home_assistant:
				home_assistant.call_service("node_red", "trigger_flow", {"flow_id": flow_id, "data": flow_data})
		
		_:
			print("[SmartHome] Unknown automation action: ", action_type)

func activate_scene(scene_name: String) -> bool:
	if not scenes.has(scene_name):
		push_error("[SmartHome] Scene not found: ", scene_name)
		return false
	
	var scene = scenes[scene_name]
	if scene.get("enabled", true) == false:
		print("[SmartHome] Scene is disabled: ", scene_name)
		return false
	
	print("[SmartHome] Activating scene: ", scene_name)
	
	# Execute scene actions
	var actions = scene.get("actions", [])
	for action in actions:
		_execute_automation_action(action)
	
	scene_activated.emit(scene_name)
	return true

func _check_automations(device_id: String, device_state: Dictionary) -> void:
	for automation_id in automations:
		var automation = automations[automation_id]
		if not automation.get("enabled", true):
			continue
		
		var triggers = automation.get("triggers", [])
		for trigger in triggers:
			if _matches_trigger(trigger, device_id, device_state):
				trigger_automation(automation_id, {"device_id": device_id, "state": device_state})

func _matches_trigger(trigger: Dictionary, device_id: String, device_state: Dictionary) -> bool:
	var trigger_device = trigger.get("device_id", "")
	if trigger_device != device_id:
		return false
	
	var trigger_conditions = trigger.get("conditions", [])
	for condition in trigger_conditions:
		var property = condition.get("property", "")
		var operator = condition.get("operator", "equals")
		var expected_value = condition.get("value")
		var actual_value = device_state.get(property)
		
		if not _evaluate_condition(actual_value, operator, expected_value):
			return false
	
	return true

func _evaluate_condition(actual_value, operator: String, expected_value) -> bool:
	match operator:
		"equals":
			return actual_value == expected_value
		"not_equals":
			return actual_value != expected_value
		"greater_than":
			return actual_value > expected_value
		"less_than":
			return actual_value < expected_value
		"contains":
			return str(actual_value).contains(str(expected_value))
		_:
			return false

func process_voice_command(text: String, confidence: float) -> void:
	print("[SmartHome] Processing voice command: ", text, " (confidence: ", confidence, ")")
	
	voice_command_received.emit(text, confidence)
	
	# Check for voice commands
	for command_pattern in voice_commands:
		var command_info = voice_commands[command_pattern]
		if text.to_lower().contains(command_pattern.to_lower()):
			var action = command_info.get("action", {})
			_execute_automation_action(action)
			print("[SmartHome] Executed voice command: ", command_pattern)
			return
	
	# Try to parse as natural language command
	_parse_natural_language_command(text)

func _parse_natural_language_command(text: String) -> void:
	var lower_text = text.to_lower()
	
	# Device control commands
	if "turn on" in lower_text or "turn on the" in lower_text:
		var device_name = _extract_device_name(lower_text, ["turn on", "turn on the"])
		if not device_name.is_empty():
			_control_device_by_name(device_name, {"on": true})
	
	elif "turn off" in lower_text or "turn off the" in lower_text:
		var device_name = _extract_device_name(lower_text, ["turn off", "turn off the"])
		if not device_name.is_empty():
			_control_device_by_name(device_name, {"on": false})
	
	# Scene activation commands
	elif "activate" in lower_text or "activate the" in lower_text:
		var scene_name = _extract_scene_name(lower_text, ["activate", "activate the"])
		if not scene_name.is_empty():
			activate_scene(scene_name)

func _extract_device_name(text: String, prefixes: Array) -> String:
	for prefix in prefixes:
		if prefix in text:
			var after_prefix = text.split(prefix)[1].strip_edges()
			var words = after_prefix.split(" ")
			return words[0] if words.size() > 0 else ""
	return ""

func _extract_scene_name(text: String, prefixes: Array) -> String:
	for prefix in prefixes:
		if prefix in text:
			var after_prefix = text.split(prefix)[1].strip_edges()
			return after_prefix
	return ""

func _control_device_by_name(device_name: String, state: Dictionary) -> void:
	for device_id in devices:
		var device = devices[device_id]
		if device.get("name", "").to_lower() == device_name.to_lower():
			set_device_state(device_id, state)
			return

func speak_text(text: String) -> void:
	# Use HA Green TTS service (tts.piper)
	if home_assistant:
		home_assistant.call_service("tts", "speak", {"entity_id": "tts.piper", "message": text})
		print("[SmartHome] TTS sent via HA Green")

func send_notification(message: String) -> void:
	# Send notification through HA Green
	if home_assistant:
		home_assistant.call_service("notify", "persistent_notification", {"message": message, "title": "Questaria"})
		print("[SmartHome] Notification sent via HA Green")

func _on_device_state_changed(device_id: String, state: Dictionary) -> void:
	if devices.has(device_id):
		devices[device_id].state = state
		device_state_changed.emit(device_id, state)

# Voice and MQTT services now handled through HA Green integrations
# No direct handlers needed - all go through Home Assistant bridge

func save_smart_home_data() -> void:
	# Save devices
	var devices_file = FileAccess.open("res://data/smart_home_devices.json", FileAccess.WRITE)
	if devices_file:
		devices_file.store_string(JSON.stringify(devices))
		devices_file.close()
	
	# Save automations
	var automations_file = FileAccess.open("res://data/smart_home_automations.json", FileAccess.WRITE)
	if automations_file:
		automations_file.store_string(JSON.stringify(automations))
		automations_file.close()
	
	# Save scenes
	var scenes_file = FileAccess.open("res://data/smart_home_scenes.json", FileAccess.WRITE)
	if scenes_file:
		scenes_file.store_string(JSON.stringify(scenes))
		scenes_file.close()

func get_device_count() -> int:
	return devices.size()

func get_automation_count() -> int:
	return automations.size()

func get_scene_count() -> int:
	return scenes.size()

func get_devices_by_type(device_type: String) -> Array:
	var matching_devices = []
	for device_id in devices:
		var device = devices[device_id]
		if device.get("type", "") == device_type:
			matching_devices.append(device_id)
	return matching_devices

func get_active_automations() -> Array[String]:
	var active_automations = []
	for automation_id in automations:
		var automation = automations[automation_id]
		if automation.get("enabled", true):
			active_automations.append(automation_id)
	return active_automations
