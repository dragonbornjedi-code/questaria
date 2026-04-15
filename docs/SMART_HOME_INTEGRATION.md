# Questaria Smart Home Integration Guide

## Overview

Questaria provides comprehensive smart home integration capabilities, connecting your game world with real-world smart home devices and automation systems. This guide covers all available integrations and how to use them effectively.

## Supported Integrations

### 1. Home Assistant
- **Purpose**: Full Home Assistant integration for device control and automation
- **Features**: Device discovery, state monitoring, automation triggering
- **Setup**: Configure HA URL and access token in HomeAssistantBridge

### 2. MQTT
- **Purpose**: Lightweight messaging protocol for device communication
- **Features**: Real-time device state updates, cross-platform compatibility
- **Setup**: Configure MQTT broker address and port

### 3. Node-RED
- **Purpose**: Visual programming for complex automations
- **Features**: Flow creation, event processing, custom logic
- **Setup**: Configure Node-RED URL and MQTT connection

### 4. Voice Control
- **Piper TTS**: Local neural text-to-speech synthesis
- **Faster Whisper**: Fast speech-to-text recognition
- **Wyoming Protocol**: Voice assistant service integration

### 5. Gaming Integration
- **PS5 Bridge**: PlayStation 5 controller and service integration
- **Game Events**: Trigger automations based on game events

## Quick Start

### 1. Enable Smart Home Manager

```gdscript
# In your main scene or autoload
var smart_home = SmartHomeManager.new()
add_child(smart_home)
```

### 2. Configure Basic Settings

```gdscript
# Configure Home Assistant
smart_home.home_assistant.set_home_assistant_settings(
    "http://your-ha-instance:8123",
    "your_long_lived_access_token"
)

# Configure MQTT
smart_home.mqtt_client.connect_to_broker("tcp://your-mqtt-broker:1883")
```

### 3. Add Devices

```gdscript
# Add a smart light
smart_home.add_device("living_room_light", {
    "name": "Living Room Light",
    "type": "light",
    "state": {"on": false, "brightness": 255},
    "capabilities": ["on_off", "brightness"]
})
```

### 4. Create Automations

```gdscript
# Create a welcome home automation
smart_home.create_automation("welcome_home", {
    "name": "Welcome Home",
    "enabled": true,
    "triggers": [
        {
            "type": "device_state",
            "device_id": "front_door_lock",
            "conditions": [{"property": "locked", "operator": "equals", "value": false}]
        }
    ],
    "actions": [
        {"type": "device_control", "device_id": "living_room_light", "state": {"on": true}},
        {"type": "voice_announcement", "text": "Welcome home!"}
    ]
})
```

## Voice Control Setup

### Piper TTS Configuration

```gdscript
# Configure Piper TTS
var piper = smart_home.piper_tts
piper.piper_binary_path = "/path/to/piper"
piper.model_path = "res://data/piper_models/"
piper.default_voice = "en_US-lessac-medium"
```

### Faster Whisper Configuration

```gdscript
# Configure Faster Whisper
var whisper = smart_home.faster_whisper
whisper.whisper_binary_path = "/path/to/whisper"
whisper.model_path = "res://data/whisper_models/"
whisper.default_model = "base"
```

### Voice Commands

Voice commands are defined in `data/voice_commands.json`. Example commands:

- "Turn on the lights"
- "Set temperature to 72"
- "Activate movie mode"
- "Good night"

## Device Types

### Lights
```json
{
  "device_id": {
    "name": "Device Name",
    "type": "light",
    "state": {
      "on": true,
      "brightness": 255,
      "color": "#FFFFFF"
    },
    "capabilities": ["on_off", "brightness", "color"]
  }
}
```

### Climate Control
```json
{
  "device_id": {
    "name": "Thermostat",
    "type": "climate",
    "state": {
      "temperature": 72,
      "target_temperature": 70,
      "mode": "heat"
    },
    "capabilities": ["temperature", "target_temperature", "mode"]
  }
}
```

### Security
```json
{
  "device_id": {
    "name": "Front Door Lock",
    "type": "lock",
    "state": {"locked": true},
    "capabilities": ["lock"]
  }
}
```

## Automation Examples

### Welcome Home Routine
```json
{
  "welcome_home": {
    "name": "Welcome Home",
    "triggers": [{"type": "device_state", "device_id": "front_door_lock"}],
    "actions": [
      {"type": "device_control", "device_id": "living_room_light"},
      {"type": "voice_announcement", "text": "Welcome home!"}
    ]
  }
}
```

### Movie Mode
```json
{
  "movie_mode": {
    "name": "Movie Time",
    "triggers": [{"type": "voice_command", "patterns": ["movie time"]}],
    "actions": [
      {"type": "device_control", "device_id": "living_room_light", "state": {"brightness": 30}},
      {"type": "device_control", "device_id": "speaker", "state": {"volume": 0.7}}
    ]
  }
}
```

## Scenes

Scenes are predefined sets of device states for quick activation:

- **Relax Evening**: Dim warm lights, soft music
- **Party Mode**: Colorful lights, loud music
- **Study Session**: Bright white lights, quiet environment
- **Movie Time**: Dim lights, optimized audio
- **Energy Saver**: All devices off, efficient temperature

## Node-RED Integration

### Setting up Node-RED Flows

1. Install Node-RED with MQTT nodes
2. Configure MQTT broker connection
3. Create flows using Questaria topics:

**Topics:**
- `questaria/devices/+/state` - Device state updates
- `questaria/events/+` - Game events
- `questaria/automation/+` - Automation triggers
- `questaria/player` - Player data

### Example Flow

```json
[
  {
    "id": "questaria_light_control",
    "type": "switch",
    "name": "Questaria Light Control",
    "wires": [
      [
        {
          "id": "mqtt_out",
          "type": "mqtt out",
          "topic": "questaria/devices/living_room_light/state"
        }
      ]
    ]
  }
]
```

## PS5 Integration

### Controller Support
- Automatic DualSense controller detection
- Button and axis mapping
- Haptic feedback support
- LED control

### Remote Play Features
- TCP service for remote control
- Real-time input streaming
- Vibration commands
- Status monitoring

```gdscript
# Configure PS5 Bridge
var ps5 = PS5Bridge.new()
ps5.enable_ps5_service(9090)

# Handle controller events
ps5.button_pressed.connect(func(controller_id, button):
    print("Button pressed: ", button, " on controller: ", controller_id)
)
```

## Troubleshooting

### Common Issues

1. **Home Assistant Connection Failed**
   - Check HA URL and access token
   - Verify network connectivity
   - Ensure HA is running

2. **MQTT Connection Issues**
   - Verify broker address and port
   - Check firewall settings
   - Ensure broker is running

3. **Voice Recognition Problems**
   - Check microphone permissions
   - Verify audio hardware
   - Ensure voice models are downloaded

4. **Device Not Responding**
   - Check device configuration
   - Verify device is online
   - Check MQTT topic subscriptions

### Debug Mode

Enable debug logging:

```gdscript
# Enable verbose logging for MQTT
smart_home.mqtt_client.verbose_level = 2

# Monitor all smart home events
smart_home.automation_triggered.connect(func(id, data):
    print("Automation triggered: ", id, " with data: ", data)
)
```

## Configuration Files

- `data/smart_home_devices.json` - Device definitions
- `data/smart_home_automations.json` - Automation rules
- `data/smart_home_scenes.json` - Scene configurations
- `data/voice_commands.json` - Voice command patterns

## API Reference

### SmartHomeManager

**Methods:**
- `add_device(device_id, device_info)` - Add a new device
- `set_device_state(device_id, state)` - Update device state
- `trigger_automation(automation_id, data)` - Trigger automation
- `activate_scene(scene_name)` - Activate a scene
- `process_voice_command(text, confidence)` - Process voice input

**Signals:**
- `automation_triggered(automation_id, trigger_data)`
- `device_state_changed(device_id, state)`
- `scene_activated(scene_name)`
- `voice_command_received(command, confidence)`

### HomeAssistantBridge

**Methods:**
- `connect_to_home_assistant()` - Connect to HA instance
- `set_device_state(entity_id, state)` - Update HA device
- `trigger_automation(automation_id, variables)` - Trigger HA automation

**Signals:**
- `device_state_changed(device_id, state)`
- `automation_triggered(automation_id, data)`
- `ha_connected()`
- `ha_disconnected()`

## Security Considerations

1. **Access Tokens**: Store Home Assistant tokens securely
2. **Network Security**: Use encrypted connections where possible
3. **Device Authentication**: Implement proper device authentication
4. **Voice Privacy**: Consider local processing for sensitive voice data

## Performance Tips

1. **Batch Updates**: Group device state updates
2. **Event Filtering**: Filter unnecessary MQTT messages
3. **Model Caching**: Cache voice models locally
4. **Connection Pooling**: Reuse connections where possible

## Future Enhancements

- Additional device type support
- Machine learning for automation optimization
- Mobile app integration
- Cloud service integration
- Advanced voice processing

## Support

For issues and feature requests, please refer to the Questaria documentation or create an issue in the project repository.
