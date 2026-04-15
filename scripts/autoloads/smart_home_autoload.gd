@tool
extends Node
## Smart Home Autoload for Questaria
## Provides global access to smart home functionality

var smart_home_manager: Node

func _ready() -> void:
	smart_home_manager = preload("res://scripts/smart_home/smart_home_manager.gd").new()
	add_child(smart_home_manager)
	
	# Initialize with default settings if not configured
	_initialize_default_settings()

func _initialize_default_settings() -> void:
	# Set up default device configurations if none exist
	if FileAccess.file_exists("res://data/smart_home_devices.json"):
		return
	
	# Create default smart home data directory
	var data_dir = DirAccess.open("res://data")
	if not data_dir:
		data_dir = DirAccess.open("res://")
		data_dir.make_dir("data")
	
	# Default devices will be created by the JSON files already created

# Global convenience methods
func get_device_state(device_id: String) -> Dictionary:
	return smart_home_manager.get_device_state(device_id)

func set_device_state(device_id: String, state: Dictionary) -> void:
	smart_home_manager.set_device_state(device_id, state)

func trigger_automation(automation_id: String, data: Dictionary = {}) -> bool:
	return smart_home_manager.trigger_automation(automation_id, data)

func activate_scene(scene_name: String) -> bool:
	return smart_home_manager.activate_scene(scene_name)

func speak_text(text: String) -> void:
	smart_home_manager.speak_text(text)

func process_voice_command(text: String, confidence: float) -> void:
	smart_home_manager.process_voice_command(text, confidence)

func send_notification(message: String) -> void:
	smart_home_manager.send_notification(message)

# Device management
func add_device(device_id: String, device_info: Dictionary) -> void:
	smart_home_manager.add_device(device_id, device_info)

func remove_device(device_id: String) -> void:
	smart_home_manager.remove_device(device_id)

func get_devices_by_type(device_type: String) -> Array:
	return smart_home_manager.get_devices_by_type(device_type)

# Integration access
func get_home_assistant() -> Node:
	return smart_home_manager.home_assistant

func get_mqtt_client() -> Node:
	return smart_home_manager.mqtt_client

func get_node_red_bridge() -> Node:
	return smart_home_manager.node_red_bridge

func get_piper_tts() -> Node:
	return smart_home_manager.piper_tts

func get_faster_whisper() -> Node:
	return smart_home_manager.faster_whisper

func get_wyoming_protocol() -> Node:
	return smart_home_manager.wyoming_protocol

func get_ps5_bridge() -> Node:
	return smart_home_manager.ps5_bridge

# Status methods
func get_device_count() -> int:
	return smart_home_manager.get_device_count()

func get_automation_count() -> int:
	return smart_home_manager.get_automation_count()

func get_scene_count() -> int:
	return smart_home_manager.get_scene_count()

func is_smart_home_ready() -> bool:
	return smart_home_manager != null and smart_home_manager.is_inside_tree()
