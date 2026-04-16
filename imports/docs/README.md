# Wii Integration for Ezra's Quest

Physical exercise tracking using Nintendo Wii hardware.

## Hardware Mapping

| Hardware | Exercise Types | Quest Categories |
|----------|---------------|------------------|
| **Wiimote** | Jumping jacks, arm raises, squats | PF (Physical Fitness), GM (Gross Motor) |
| **Nunchuk** | Dual-hand exercises | PF, GM |
| **Balance Board** | Yoga poses, balance challenges | YM (Yoga & Mindful Movement) |

## Quick Start

### 1. Test Mock Mode (No Hardware)
```bash
cd ~/repos/phoenix-forge-ecosystem/1_EzrasQuest/Wii_Integration/src
python3 quest_integration.py
```

### 2. Connect Real Hardware

**Wiimote:**
```bash
# Install cwiid (Ubuntu/Debian)
sudo apt-get install python3-cwiid bluetooth

# Put Wiimote in sync mode (press 1+2)
python3 wii_tracker.py
```

**Balance Board:**
```bash
# Same library, press sync button inside battery compartment
python3 balance_tracker.py
```

## Physical Quests

### Wiimote Quests (Active Exercises)
| Quest ID | Title | Reps | XP | Gold |
|----------|-------|------|-----|------|
| PF001 | Jumping Jacks | 20 | 20 | 10 |
| PF002 | High Knees | 15 | 15 | 8 |
| PF003 | Arm Raises | 10 | 10 | 5 |
| PF004 | Squat Challenge | 10 | 25 | 12 |
| CAR011 | Sunday Strength Test | 15 | 40 | 20 |
| CAR012 | Tuesday Cardio Test | 30 | 40 | 20 |

### Balance Board Quests (Yoga/Balance)
| Quest ID | Title | Duration | XP | Gold |
|----------|-------|----------|-----|------|
| YM001 | Mountain Pose | 30s | 15 | 8 |
| YM002 | Tree Pose | 20s | 20 | 10 |
| YM003 | Weight Shift Dance | 4 dirs | 18 | 10 |
| YM004 | Stillness Challenge | 60s | 30 | 15 |

## API Usage

```python
from wii_integration import WiiQuestRunner

# Create runner
runner = WiiQuestRunner()

# Connect hardware
runner.connect_wiimote(mock=False)  # Real hardware
# or
runner.connect_balance_board(mock=False)

# Set callbacks
runner.set_callbacks(
    on_progress=lambda c, t: print(f"{c}/{t}"),
    on_feedback=lambda msg: speak(msg),  # TTS
    on_quest_complete=lambda result: save_result(result)
)

# Start quest
runner.start_quest('PF001')

# Main loop
while runner.is_active:
    result = runner.update()
    time.sleep(0.033)  # ~30 Hz

# Cleanup
runner.disconnect_all()
```

## Files

```
Wii_Integration/
├── README.md                    # This file
├── sensor_bar_physical_activity.md  # Original design doc
├── wii_setup_guide.md          # Hardware setup guide
├── loading_screen.py           # Animated loading screen
└── src/
    ├── __init__.py             # Module exports
    ├── wii_tracker.py          # Wiimote connection & accelerometer
    ├── exercise_counter.py     # Jumping jack/squat counting
    ├── balance_tracker.py      # Balance Board tracking
    ├── quest_integration.py    # Quest system integration
    └── requirements.txt        # Python dependencies
```

## Bluetooth Pairing Tips

### Wiimote
1. Put in discoverable mode: **Press 1+2 simultaneously**
2. LEDs will flash rapidly
3. Run connection script within ~10 seconds
4. LEDs will stop on LED1 when connected

### Balance Board
1. Open battery compartment
2. Press **red sync button**
3. Blue LED will flash
4. Run connection script within ~10 seconds

### Troubleshooting
```bash
# Check Bluetooth is on
sudo systemctl start bluetooth
bluetoothctl power on

# Scan for devices
bluetoothctl scan on
# Look for "Nintendo RVL-CNT-01" (Wiimote) or "Nintendo RVL-WBC-01" (Board)

# If cwiid fails, try xwiimote:
sudo apt-get install xwiimote-tools
xwiishow
```

## Integration with Quest System

Results are saved to:
- Local JSON: `data/results/{quest_id}_{timestamp}.json`
- Google Sheets: Via Apps Script webhook
- Home Assistant: Quest completion celebration

Example result:
```json
{
    "quest_id": "PF001",
    "quest_title": "Jumping Jacks (20x)",
    "category": "PF",
    "actual_count": 20,
    "target_count": 20,
    "xp_earned": 24,
    "gold_earned": 12,
    "form_score": 0.95,
    "hardware_used": "wiimote",
    "success": true
}
```

## Form Scoring

The system tracks exercise form:
- **Timing**: Consistent rep speed scores higher
- **Intensity**: Strong movements score higher
- **Completion**: Finishing all reps gives 20% bonus

Formula:
```
XP = base_xp * completion_rate * form_score * (1.2 if complete)
```

## Future Enhancements

- [ ] Nunchuk dual-hand tracking
- [ ] Balance Board weight measurement
- [ ] Exercise history and streaks
- [ ] Real-time form feedback via TTS
- [ ] Integration with Godot game
