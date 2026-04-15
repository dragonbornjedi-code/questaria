# Questaria Smart Home Integration

## Overview

Questaria now includes comprehensive smart home automation capabilities, connecting your game world with real-world smart home devices and services. This integration provides seamless control over your home environment through voice commands, game events, and automated routines.

## Features

### **Core Integrations**
- **Home Assistant**: Full HA integration for device control and automation
- **MQTT**: Lightweight messaging protocol for real-time device communication  
- **Node-RED**: Visual programming for complex automation flows
- **Voice Control**: Local neural TTS (Piper) and STT (Faster Whisper)
- **Wyoming Protocol**: Voice assistant service integration
- **PS5 Bridge**: PlayStation 5 controller and service integration

### **Smart Home Capabilities**
- Device discovery and management
- Multi-trigger automation system
- Scene-based environment control
- Natural language voice commands
- Game event-driven automations
- Cross-platform device support

## Quick Start

### 1. Enable Smart Home System
The SmartHome autoload is automatically available in your project:

```gdscript
# Access from anywhere in your code
SmartHome.set_device_state("living_room_light", {"on": true})
SmartHome.trigger_automation("welcome_home")
SmartHome.activate_scene("movie_time")
```

### 2. Configure Basic Devices
```gdscript
# Add a smart light
SmartHome.add_device("living_room_light", {
    "name": "Living Room Light",
    "type": "light", 
    "state": {"on": false, "brightness": 255},
    "capabilities": ["on_off", "brightness"]
})
```

### 3. Create Voice Commands
Voice commands are configured in `data/voice_commands.json`:

```json
{
  "turn on the lights": {
    "action": {
      "type": "device_control",
      "device_id": "living_room_light", 
      "state": {"on": true}
    }
  }
}
```

### 4. Setup Automations
Define automations in `data/smart_home_automations.json`:

```json
{
  "welcome_home": {
    "name": "Welcome Home",
    "triggers": [{"type": "device_state", "device_id": "front_door"}],
    "actions": [
      {"type": "device_control", "device_id": "living_room_light"},
      {"type": "voice_announcement", "text": "Welcome home!"}
    ]
  }
}
```

## Voice Control Setup

### Piper TTS (Text-to-Speech)
```gdscript
var piper = SmartHome.get_piper_tts()
piper.piper_binary_path = "/path/to/piper"
piper.model_path = "res://data/piper_models/"
piper.synthesize("Hello Questaria!")
```

### Faster Whisper (Speech-to-Text)
```gdscript
var whisper = SmartHome.get_faster_whisper()
whisper.whisper_binary_path = "/path/to/whisper"
whisper.transcribe_file("user://audio.wav")
```

## Home Assistant Integration

```gdscript
var ha = SmartHome.get_home_assistant()
ha.set_home_assistant_settings("http://localhost:8123", "your_token")
ha.connect_to_home_assistant()
```

## Node-RED Integration

```gdscript
var node_red = SmartHome.get_node_red_bridge()
node_red.trigger_flow("welcome_home_flow", {"user": "player"})
node_red.send_game_event("quest_completed", {"quest_id": "main_quest"})
```

## PS5 Controller Support

```gdscript
var ps5 = SmartHome.get_ps5_bridge()
ps5.enable_ps5_service(9090)

# Handle controller events
ps5.button_pressed.connect(func(controller_id, button):
    if button == "ps":
        SmartHome.activate_scene("gaming_mode")
)
```

## Pre-configured Scenes

- **Relax Evening**: Warm dim lighting, soft music
- **Party Mode**: Colorful lights, upbeat music  
- **Study Session**: Bright white lights, quiet environment
- **Movie Time**: Dim lighting, optimized audio
- **Energy Saver**: All devices off, efficient temperature
- **Wake Up**: Gradual light increase, morning music

## Voice Commands

### Device Control
- "Turn on/off the lights"
- "Set temperature to 72"
- "Lock/unlock the door"
- "Start/stop music"
- "Volume up/down"

### Scene Activation  
- "Activate movie mode"
- "Set up study mode"
- "Party time"
- "Good morning"
- "Good night"

### Natural Language
The system understands natural language commands like:
- "I'm home" (triggers welcome automation)
- "Time for bed" (activates goodnight routine)
- "Let's watch a movie" (enables movie scene)

## Game Event Integration

Trigger automations based on game events:

```gdscript
# Quest completion
SmartHome.trigger_automation("quest_complete", {
    "quest_name": "Dragon Slayer",
    "player_level": 25
})

# Combat events
SmartHome.send_game_event("combat_victory", {
    "enemy": "Dragon",
    "player_health": 85
})
```

## Configuration Files

- `data/smart_home_devices.json` - Device definitions
- `data/smart_home_automations.json` - Automation rules  
- `data/smart_home_scenes.json` - Scene configurations
- `data/voice_commands.json` - Voice command patterns

## Testing

Run the comprehensive test suite:

```bash
# Run smart home integration tests
godot --headless --script tests/test_smart_home_integration.gd
```

## API Reference

### Global Access (SmartHome autoload)
```gdscript
SmartHome.get_device_state(device_id)
SmartHome.set_device_state(device_id, state)
SmartHome.trigger_automation(automation_id, data)
SmartHome.activate_scene(scene_name)
SmartHome.speak_text(text)
SmartHome.process_voice_command(text, confidence)
```

### Integration Access
```gdscript
SmartHome.get_home_assistant()
SmartHome.get_mqtt_client()
SmartHome.get_node_red_bridge()
SmartHome.get_piper_tts()
SmartHome.get_faster_whisper()
SmartHome.get_wyoming_protocol()
SmartHome.get_ps5_bridge()
```

## Security & Performance

- Local voice processing for privacy
- Encrypted MQTT connections
- Efficient device state caching
- Minimal resource usage
- Configurable update intervals

## Troubleshooting

**Common Issues:**
1. **Voice not working**: Check microphone permissions and audio hardware
2. **HA connection failed**: Verify URL and access token
3. **MQTT not connecting**: Check broker address and firewall
4. **Devices not responding**: Verify device configuration and network

**Debug Mode:**
```gdscript
# Enable verbose logging
SmartHome.get_mqtt_client().verbose_level = 2
```

## Future Enhancements

- Mobile app integration
- Cloud service connectivity
- Machine learning automation
- Additional device types
- Advanced voice processing

## Support

For detailed documentation and troubleshooting, see `docs/SMART_HOME_INTEGRATION.md`.

---

**Questaria Smart Home** - Where gaming meets home automation!
