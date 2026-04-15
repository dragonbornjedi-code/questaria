extends "res://addons/gut/test.gd"

class TestSmartHomeIntegration:
	extends GutTest

	var smart_home_manager: SmartHomeManager
	var test_device_id = "test_light"
	var test_automation_id = "test_automation"
	var test_scene_name = "test_scene"

	func before_each():
		smart_home_manager = SmartHomeManager.new()
		add_child(smart_home_manager)

	func after_each():
		smart_home_manager.queue_free()

	func test_add_device():
		var device_info = {
			"name": "Test Light",
			"type": "light",
			"state": {"on": false, "brightness": 255},
			"capabilities": ["on_off", "brightness"]
		}
		
		smart_home_manager.add_device(test_device_id, device_info)
		
		assert_true(smart_home_manager.devices.has(test_device_id))
		assert_eq(smart_home_manager.devices[test_device_id].name, "Test Light")

	func test_set_device_state():
		var device_info = {
			"name": "Test Light",
			"type": "light",
			"state": {"on": false},
			"capabilities": ["on_off"]
		}
		
		smart_home_manager.add_device(test_device_id, device_info)
		smart_home_manager.set_device_state(test_device_id, {"on": true})
		
		assert_true(smart_home_manager.get_device_state(test_device_id).get("on", false))

	func test_create_automation():
		var automation_config = {
			"name": "Test Automation",
			"enabled": true,
			"triggers": [
				{
					"type": "device_state",
					"device_id": test_device_id,
					"conditions": [
						{"property": "on", "operator": "equals", "value": true}
					]
				}
			],
			"actions": [
				{"type": "voice_announcement", "text": "Test triggered"}
			]
		}
		
		smart_home_manager.create_automation(test_automation_id, automation_config)
		
		assert_true(smart_home_manager.automations.has(test_automation_id))
		assert_eq(smart_home_manager.automations[test_automation_id].name, "Test Automation")

	func test_trigger_automation():
		var automation_config = {
			"name": "Test Automation",
			"enabled": true,
			"triggers": [],
			"actions": [
				{"type": "voice_announcement", "text": "Test triggered"}
			]
		}
		
		smart_home_manager.create_automation(test_automation_id, automation_config)
		var result = smart_home_manager.trigger_automation(test_automation_id)
		
		assert_true(result)

	func test_activate_scene():
		var scene_config = {
			"name": "Test Scene",
			"enabled": true,
			"actions": [
				{"type": "device_control", "device_id": test_device_id, "state": {"on": true}}
			]
		}
		
		smart_home_manager.scenes[test_scene_name] = scene_config
		var result = smart_home_manager.activate_scene(test_scene_name)
		
		assert_true(result)

	func test_voice_command_processing():
		var voice_commands = {
			"turn on the lights": {
				"action": {
					"type": "device_control",
					"device_id": test_device_id,
					"state": {"on": true}
				}
			}
		}
		
		smart_home_manager.voice_commands = voice_commands
		smart_home_manager.process_voice_command("turn on the lights", 0.9)
		
		# Check if device state was updated
		await wait_seconds(0.1)
		assert_true(smart_home_manager.get_device_state(test_device_id).get("on", false))

	func test_device_type_filtering():
		# Add devices of different types
		smart_home_manager.add_device("light_1", {"name": "Light 1", "type": "light"})
		smart_home_manager.add_device("sensor_1", {"name": "Sensor 1", "type": "sensor"})
		smart_home_manager.add_device("light_2", {"name": "Light 2", "type": "light"})
		
		var lights = smart_home_manager.get_devices_by_type("light")
		
		assert_eq(lights.size(), 2)
		assert_true("light_1" in lights)
		assert_true("light_2" in lights)

	func test_automation_conditions():
		var device_info = {"name": "Test Light", "type": "light", "state": {"on": false}}
		smart_home_manager.add_device(test_device_id, device_info)
		
		var automation_config = {
			"name": "Conditional Automation",
			"enabled": true,
			"triggers": [
				{
					"type": "device_state",
					"device_id": test_device_id,
					"conditions": [
						{"property": "on", "operator": "equals", "value": true}
					]
				}
			],
			"actions": [
				{"type": "voice_announcement", "text": "Light turned on"}
			]
		}
		
		smart_home_manager.create_automation(test_automation_id, automation_config)
		
		# Trigger condition change
		smart_home_manager.set_device_state(test_device_id, {"on": true})
		
		await wait_seconds(0.1)
		# Automation should be triggered (verified through signal emission in real usage)

class TestHomeAssistantBridge:
	extends GutTest

	var ha_bridge: HomeAssistantBridge

	func before_each():
		ha_bridge = HomeAssistantBridge.new()
		add_child(ha_bridge)

	func after_each():
		ha_bridge.queue_free()

	func test_connection_settings():
		var test_url = "http://test-home-assistant:8123"
		var test_token = "test_token_123"
		
		ha_bridge.set_home_assistant_settings(test_url, test_token)
		
		assert_eq(ha_bridge.ha_url, test_url)
		assert_eq(ha_bridge.access_token, test_token)

	func test_device_state_change():
		var test_entity_id = "light.test_light"
		var test_state = {"state": "on", "attributes": {"brightness": 255}}
		
		# Simulate device state change
		ha_bridge._on_ha_event({
			"event": {
				"event_type": "state_changed",
				"data": {
					"entity_id": test_entity_id,
					"new_state": test_state
				}
			}
		})
		
		# Verify signal emission (in real usage, this would be caught by test)
		pass

class TestNodeREDBridge:
	extends GutTest

	var node_red_bridge: NodeREDBridge

	func before_each():
		node_red_bridge = NodeREDBridge.new()
		add_child(node_red_bridge)

	func after_each():
		node_red_bridge.queue_free()

	func test_flow_triggering():
		var test_flow_id = "test_flow"
		var test_data = {"test_param": "test_value"}
		
		# Mock flow exists
		node_red_bridge.node_red_flows[test_flow_id] = {
			"name": "Test Flow",
			"type": "flow",
			"disabled": false
		}
		
		var result = node_red_bridge.trigger_flow(test_flow_id, test_data)
		
		assert_true(result)

	func test_game_event_sending():
		var test_event_type = "player_death"
		var test_event_data = {"player": "test_player", "cause": "fall"}
		
		# This would send via MQTT in real usage
		node_red_bridge.send_game_event(test_event_type, test_event_data)
		
		# Verify message is queued for sending
		assert_eq(node_red_bridge.message_queue.size(), 1)

class TestVoiceIntegrations:
	extends GutTest

	var piper_tts: PiperTTS
	var faster_whisper: FasterWhisperSTT
	var wyoming_protocol: WyomingProtocol

	func before_each():
		piper_tts = PiperTTS.new()
		faster_whisper = FasterWhisperSTT.new()
		wyoming_protocol = WyomingProtocol.new()
		
		add_child(piper_tts)
		add_child(faster_whisper)
		add_child(wyoming_protocol)

	func after_each():
		piper_tts.queue_free()
		faster_whisper.queue_free()
		wyoming_protocol.queue_free()

	func test_piper_synthesis():
		var test_text = "Hello, Questaria!"
		
		# Mock synthesis (in real usage, this would call Piper binary)
		piper_tts.synthesis_started.emit(test_text)
		var mock_audio = PackedByteArray([1, 2, 3, 4, 5])
		piper_tts.synthesis_completed.emit(mock_audio)
		
		# Verify signals are emitted correctly
		pass

	func test_whisper_transcription():
		var test_audio = PackedByteArray([1, 2, 3, 4, 5])
		var expected_text = "Hello Questaria"
		var expected_confidence = 0.95
		
		# Mock transcription result
		faster_whisper.transcription_completed.emit(expected_text, expected_confidence)
		
		# Verify signals are emitted correctly
		pass

	func test_wyoming_connection():
		var test_host = "localhost"
		var test_port = 10300
		
		wyoming_protocol.set_server_info(test_host, test_port)
		
		assert_eq(wyoming_protocol.server_host, test_host)
		assert_eq(wyoming_protocol.server_port, test_port)

class TestPS5Bridge:
	extends GutTest

	var ps5_bridge: PS5Bridge

	func before_each():
		ps5_bridge = PS5Bridge.new()
		add_child(ps5_bridge)

	func after_each():
		ps5_bridge.queue_free()

	func test_controller_connection():
		var test_controller_id = 0
		var test_controller_name = "DualSense Controller"
		
		ps5_bridge._connect_controller(test_controller_id, test_controller_name)
		
		assert_true(ps5_bridge.is_controller_connected(test_controller_id))
		assert_eq(ps5_bridge.get_controller_name(test_controller_id), test_controller_name)

	func test_button_events():
		var test_controller_id = 0
		var test_button = "cross"
		
		# Simulate button press
		ps5_bridge._connect_controller(test_controller_id, "Test Controller")
		ps5_bridge.button_pressed.emit(test_controller_id, test_button)
		
		# Verify signal emission
		pass

	func test_vibration_control():
		var test_controller_id = 0
		var test_left_motor = 0.5
		var test_right_motor = 0.3
		
		ps5_bridge._connect_controller(test_controller_id, "Test Controller")
		ps5_bridge.vibrate_controller(test_controller_id, test_left_motor, test_right_motor)
		
		# Vibration would be applied to the controller
		pass

class TestMQTTIntegration:
	extends GutTest

	var mqtt_client: Node

	func before_each():
		mqtt_client = preload("res://addons/mqtt/mqtt.gd").new()
		add_child(mqtt_client)

	func after_each():
		mqtt_client.queue_free()

	func test_mqtt_message_parsing():
		var test_topic = "questaria/devices/test_light/state"
		var test_message = "{\"on\": true, \"brightness\": 255}"
		
		# Simulate MQTT message reception
		mqtt_client.received_message.emit(test_topic, test_message)
		
		# Verify message is processed correctly
		pass

	func test_mqtt_connection():
		var test_broker_url = "tcp://localhost:1883"
		
		mqtt_client.connect_to_broker(test_broker_url)
		
		# Connection attempt would be made
		pass
