# Questaria Mobile Companion App

## Overview

The Questaria Mobile Companion App provides a comprehensive mobile interface for controlling your smart home system. It includes both a REST API for mobile app development and a ready-to-use web interface that works on mobile devices.

## Features

### **REST API**
- Full device control and monitoring
- Scene activation and management
- Automation triggering
- Voice command processing
- Energy monitoring data
- Real-time status updates

### **Web Interface**
- Responsive design for mobile devices
- Touch-optimized controls
- Voice recognition integration
- Real-time energy monitoring
- Scene quick actions
- Device status visualization

## API Documentation

### Base URL
```
http://localhost:8080/api/v1
```

### Authentication (Optional)
If authentication is enabled, include a Bearer token:
```
Authorization: Bearer <your_token>
```

### Endpoints

#### Devices
- `GET /devices` - List all devices
- `GET /devices/{id}` - Get specific device details
- `PUT /devices/{id}` - Update device state

#### Scenes
- `GET /scenes` - List all scenes
- `POST /scenes/{name}/activate` - Activate a scene

#### Automations
- `GET /automations` - List all automations
- `POST /automations/{id}/trigger` - Trigger an automation

#### Energy
- `GET /energy` - Get energy consumption data

#### Voice
- `GET /voice/commands` - List available voice commands
- `POST /voice/speak` - Process voice command

#### System
- `GET /status` - Get system status
- `POST /notifications` - Send notification

## API Usage Examples

### Get All Devices
```javascript
fetch('http://localhost:8080/api/v1/devices')
  .then(response => response.json())
  .then(data => console.log(data.devices));
```

### Control Device
```javascript
fetch('http://localhost:8080/api/v1/devices/living_room_light', {
  method: 'PUT',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    state: { on: true, brightness: 200 }
  })
})
.then(response => response.json())
.then(data => console.log(data));
```

### Activate Scene
```javascript
fetch('http://localhost:8080/api/v1/scenes/movie_time/activate', {
  method: 'POST'
})
.then(response => response.json())
.then(data => console.log(data));
```

## Mobile Web Interface

### Access
Open `mobile_app/mobile_app_interface.html` in any mobile browser or access it via the Questaria web server.

### Features

#### Device Control
- Tap device cards to toggle on/off
- Visual feedback for device states
- Real-time status updates

#### Scene Activation
- Quick scene buttons
- One-tap activation
- Visual confirmation

#### Voice Control
- Built-in speech recognition
- Tap-to-speak interface
- Command processing feedback

#### Energy Monitoring
- Real-time consumption display
- Daily and monthly statistics
- Cost estimates

### Responsive Design
- Works on all mobile devices
- Touch-optimized controls
- Progressive Web App ready
- Offline capability (cached)

## WebSocket Integration

For real-time updates, the mobile companion supports WebSocket connections:

```javascript
const ws = new WebSocket('ws://localhost:8081');

ws.onmessage = function(event) {
  const data = JSON.parse(event.data);
  handleRealTimeUpdate(data);
};
```

### WebSocket Message Types

#### Device State Updates
```json
{
  "type": "device_state_changed",
  "device_id": "living_room_light",
  "state": { "on": true, "brightness": 200 }
}
```

#### Scene Activations
```json
{
  "type": "scene_activated",
  "scene_name": "movie_time"
}
```

#### Energy Updates
```json
{
  "type": "energy_update",
  "current_consumption": 1250.5,
  "device_breakdown": { ... }
}
```

## Mobile App Development

### Native App Integration

For native mobile app development (iOS/Android), use the REST API as your backend:

#### iOS (Swift)
```swift
import Foundation

class QuestariaAPI {
    let baseURL = "http://your-server:8080/api/v1"
    
    func getDevices(completion: @escaping ([Device]) -> Void) {
        guard let url = URL(string: "\(baseURL)/devices") else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            // Handle response
        }.resume()
    }
}
```

#### Android (Kotlin)
```kotlin
class QuestariaAPI {
    private val baseURL = "http://your-server:8080/api/v1"
    
    fun getDevices(callback: (List<Device>) -> Unit) {
        val url = URL("$baseURL/devices")
        // Make HTTP request
    }
}
```

#### React Native
```javascript
import axios from 'axios';

const api = axios.create({
  baseURL: 'http://localhost:8080/api/v1',
});

export const getDevices = async () => {
  const response = await api.get('/devices');
  return response.data.devices;
};
```

### Push Notifications

Implement push notifications for real-time alerts:

```javascript
// Service Worker for PWA
self.addEventListener('push', function(event) {
  const data = event.data.json();
  
  const options = {
    body: data.message,
    icon: '/icon.png',
    badge: '/badge.png'
  };
  
  event.waitUntil(
    self.registration.showNotification(data.title, options)
  );
});
```

## Security Considerations

### API Security
- Enable authentication for production deployments
- Use HTTPS in production
- Implement rate limiting
- Validate all input data

### Mobile Security
- Store tokens securely
- Use certificate pinning
- Implement biometric authentication
- Encrypt sensitive data locally

## Performance Optimization

### Caching
- Cache device states locally
- Implement offline mode
- Use service workers for PWA
- Optimize image loading

### Network
- Implement request batching
- Use compression
- Optimize API responses
- Handle network failures gracefully

## Troubleshooting

### Common Issues

#### Connection Problems
- Check server URL and port
- Verify network connectivity
- Check firewall settings
- Ensure server is running

#### Authentication Issues
- Verify token validity
- Check token format
- Ensure proper headers
- Verify server configuration

#### Voice Recognition
- Check browser compatibility
- Verify microphone permissions
- Test with different accents
- Check network connectivity

### Debug Mode

Enable debug logging:
```javascript
// In mobile app interface
localStorage.setItem('debug', 'true');
```

## Deployment

### Production Setup
1. Configure secure server (HTTPS)
2. Enable authentication
3. Set up reverse proxy
4. Configure firewall rules
5. Set up monitoring

### Mobile App Distribution

#### Web App
- Host on secure server
- Configure PWA manifest
- Set up service worker
- Test on various devices

#### Native Apps
- Submit to app stores
- Configure deep linking
- Set up crash reporting
- Implement analytics

## Support

For technical support and documentation:
- Check the API documentation
- Review the web interface source code
- Test with the provided examples
- Check server logs for errors

## Future Enhancements

- Biometric authentication
- Geofencing features
- Advanced analytics
- Multi-user support
- Widget support
- Apple Watch/Android Wear integration
