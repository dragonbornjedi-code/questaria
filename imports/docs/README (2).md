# EZRA QUEST ECOSYSTEM
## Phoenix Forge 5.0

A comprehensive gamified life-management and emotional intelligence system for children, integrating home automation, LED feedback, and adaptive quest systems.

---

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                      EZRA QUEST ECOSYSTEM                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │  Google      │◄──►│  Cloud Run   │◄──►│    Home      │       │
│  │  Sheets      │    │  API         │    │  Assistant   │       │
│  │  (Data)      │    │  (Process)   │    │  (Control)   │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│         ▲                   ▲                   ▲                │
│         │                   │                   │                │
│         ▼                   ▼                   ▼                │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │  Apps Script │    │  Web App     │    │  ESP32       │       │
│  │  (Triggers)  │    │  (UI)        │    │  (Edge)      │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│                             │                   │                │
│                             ▼                   ▼                │
│                      ┌──────────────┐    ┌──────────────┐       │
│                      │  React       │    │  LED Strips  │       │
│                      │  Dashboard   │    │  Rhasspy TTS │       │
│                      └──────────────┘    └──────────────┘       │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📁 Project Structure

```
ezra-quest-ecosystem/
├── apps-script/
│   └── Code.gs                    # Google Apps Script main file
├── home-assistant/
│   ├── packages/
│   │   └── emotion_engine_rules.yaml  # 20 behavioral rules
│   └── automations/
│       └── emotion_led.yaml       # LED automation configs
├── web-app/
│   ├── src/
│   │   ├── components/
│   │   │   └── EmotionIndicator.tsx
│   │   ├── lib/
│   │   │   └── api.ts             # API client + React hooks
│   │   └── types/
│   │       └── index.ts           # TypeScript definitions
│   └── public/
│       └── emotion-icon.png
├── esp32/
│   └── emotion_sensor.ino         # Edge device firmware
└── docs/
    └── setup.md
```

---

## 🧠 Emotion Vector Schema

The system uses a 4-dimensional emotion vector plus context:

| Dimension | Range | Description |
|-----------|-------|-------------|
| **Valence** | -1.0 to +1.0 | Negative ↔ Positive |
| **Arousal** | 0.0 to 1.0 | Low energy ↔ High energy |
| **Confidence** | 0.0 to 1.0 | Self-doubt ↔ Self-assured |
| **Persistence** | 0.0 to 1.0 | Giving up ↔ Determined |

### Contexts
- `home_alone` - Child unsupervised
- `home_with_parent` - Parent present
- `school` - At school
- `social_event` - Social gathering
- `therapy` - Therapy session
- `transition` - Activity transitions

### Derived States
Based on vector values, the system calculates these states:

| State | Trigger Condition |
|-------|-------------------|
| `distressed` | Valence < -0.5 AND Arousal > 0.7 |
| `peak_performance` | Valence > 0.7 AND Arousal > 0.6 |
| `frustrated` | Valence < -0.3 AND Arousal > 0.5 AND Confidence < 0.4 |
| `withdrawn` | Valence < -0.3 AND Arousal < 0.3 |
| `low_energy` | Arousal < 0.2 |
| `struggling_but_trying` | Confidence < 0.3 AND Persistence > 0.5 |
| `thriving` | Valence > 0.3 AND Confidence > 0.6 |
| `stable` | Default state |

---

## 🎮 Quest System

### Quest Categories
- **Emotion** - Emotional regulation tasks
- **Physical** - Movement and exercise
- **Cognitive** - Learning and problem-solving
- **Social** - Interaction and communication
- **Creative** - Art, music, building
- **Daily** - Routine tasks (hygiene, chores)

### XP Calculation
```
finalXP = baseXP * emotionMultiplier * difficultyMultiplier

Emotion Multipliers:
- High Confidence (>0.7): ×1.20
- High Persistence (>0.7): ×1.15
- Positive Valence (>0.5): ×1.10

Difficulty Multiplier:
- +10% per difficulty level above 5
```

---

## 🚀 Setup Instructions

### 1. Google Sheets Setup

1. Create a new Google Spreadsheet
2. Copy the spreadsheet ID from the URL
3. Open Apps Script (Extensions → Apps Script)
4. Paste contents of `apps-script/Code.gs`
5. Set script properties:
   - `SPREADSHEET_ID`: Your spreadsheet ID
   - `HA_WEBHOOK_URL`: Home Assistant webhook URL
   - `CLOUD_RUN_URL`: Cloud Run API URL (optional)
6. Run `initializeSpreadsheet()` to create sheets
7. Deploy as web app (Execute as: Me, Access: Anyone)

### 2. Home Assistant Setup

1. Copy `home-assistant/packages/emotion_engine_rules.yaml` to `/config/packages/`
2. Copy `home-assistant/automations/emotion_led.yaml` to `/config/automations/`
3. Add to `configuration.yaml`:
```yaml
homeassistant:
  packages: !include_dir_named packages

automation: !include_dir_merge_list automations
```
4. Create required entities:
   - `sensor.emotion_vector` (template sensor)
   - `sensor.ezra_emotion_*` (derived sensors)
5. Restart Home Assistant

### 3. ESP32 Setup

1. Install Arduino IDE with ESP32 board support
2. Install libraries:
   - ArduinoJson
   - PubSubClient
   - Adafruit NeoPixel
3. Configure WiFi and MQTT credentials in `esp32/emotion_sensor.ino`
4. Flash to ESP32
5. Connect LED strip to pin 5

### 4. Web App Setup (Optional)

```bash
cd web-app
npm install
cp .env.example .env.local
# Edit .env.local with your API URLs
npm run dev
```

---

## 🔗 API Reference

### Apps Script Endpoints

**GET Actions:**
- `?action=getActiveQuests` - List active quests
- `?action=getEmotionState` - Current emotion vector
- `?action=getXpTotal` - XP and level progress
- `?action=getSkillsMatrix` - All skills with levels
- `?action=getAchievements` - Earned achievements
- `?action=getDailySummary` - Today's summary

**POST Actions:**
```json
// Log Emotion
{
  "action": "logEmotion",
  "emotion": {
    "valence": 0.7,
    "arousal": 0.5,
    "confidence": 0.8,
    "persistence": 0.6,
    "context": "home_with_parent"
  }
}

// Complete Quest
{
  "action": "completeQuest",
  "questId": "uuid-here",
  "emotionState": { /* optional current emotion */ }
}

// Create Quest
{
  "action": "createQuest",
  "quest": {
    "title": "Clean Room",
    "description": "Tidy up bedroom",
    "category": "daily",
    "difficulty": 5,
    "xp_base": 15,
    "gold_reward": 10,
    "skill_tags": "organization,responsibility"
  }
}
```

---

## 📊 LED Response Mappings

| Emotion State | RGB Color | Effect | Brightness |
|---------------|-----------|--------|------------|
| Distressed | (0, 100, 255) | Pulse | 80% |
| Struggling | (255, 180, 0) | Solid | 90% |
| Low Energy | (255, 150, 50) | Fade | 70% |
| Peak | Rainbow | Rainbow | 100% |
| Frustrated | (100, 200, 255) | Breathe | 75% |
| Withdrawn | (150, 100, 200) | Solid | 50% |
| Thriving | (200, 255, 200) | Solid | 80% |
| Achievement | (255, 215, 0) | Sparkle | 100% |

---

## 🔮 Future Enhancements

- [ ] Dragon Companion animatronic integration
- [ ] Voice command via Rhasspy
- [ ] Heart rate sensor integration
- [ ] Mobile app (React Native)
- [ ] Parent dashboard
- [ ] Therapist portal
- [ ] Achievement badges with 3D-printed rewards
- [ ] Social quests with friends

---

## 📝 License

MIT License - Phoenix Forge Digital Empire

---

*Built with ❤️ for Ezra*
