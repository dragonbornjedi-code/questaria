# Wii Sensor Bar - Physical Activity Tracking

## Overview

The Wii sensor bar + remote can track physical movement for PE quests:
- Jumping jacks
- Mountain climbers
- Dance moves
- Archery (bow and arrow aiming)
- Balance exercises

## How It Works

The Wii remote has:
1. **IR Camera**: Detects sensor bar for pointing
2. **Accelerometer**: Detects motion/movement
3. **Gyroscope**: Detects rotation

## Physical Activity Quest Examples

### Jumping Jacks Counter
```python
# Count rapid up-down motion
def count_jumping_jacks():
    motion_threshold = 2.0  # G-force threshold
    count = 0

    while count < 20:  # Quest: 20 jumping jacks
        accel = wiimote.get_acceleration()
        if accel.y > motion_threshold:
            count += 1
            speak(f"{count} jumping jacks!")
            time.sleep(1)  # Prevent double-counting

    award_quest_completion(xp=30, gold=15)
```

### Archery (Aim & Hold Steady)
```python
# Use IR pointing for archery game
def archery_quest():
    targets_hit = 0

    for round in range(5):
        target_x, target_y = spawn_target()

        # Player aims with Wii remote
        while True:
            ir_pos = wiimote.get_ir_position()

            if is_pointing_at_target(ir_pos, target_x, target_y):
                if wiimote.is_button_pressed('A'):
                    targets_hit += 1
                    speak("Bulls eye!")
                    break

    if targets_hit >= 3:
        award_quest_completion(xp=40, gold=20)
```

### Balance Exercise (Stand on One Foot)
```python
# Detect steady holding (minimal motion)
def balance_quest():
    speak("Stand on one foot and hold the Wii remote steady!")

    start_time = time.time()
    duration = 30  # Hold for 30 seconds

    while time.time() - start_time < duration:
        accel = wiimote.get_acceleration()

        # Check if too much movement
        if abs(accel.x) > 0.5 or abs(accel.y) > 0.5:
            speak("Wobbling! Try to stay still!")

        time.sleep(0.1)

    speak("Great balance!")
    award_quest_completion(xp=25, gold=10)
```

## Integration with Quest System

Add new quest categories to master_quest_system.csv:

```csv
Quest_ID,Quest_Name,Category,Difficulty,XP,Gold,Description
201,"20 Jumping Jacks","Physical Activity",3,30,15,"Complete 20 jumping jacks while holding Wii remote"
202,"Archery Practice","Physical Activity",5,40,20,"Hit 3 out of 5 targets with Wii remote aim"
203,"Balance Challenge","Physical Activity",4,25,10,"Stand on one foot for 30 seconds"
204,"Dance Party","Physical Activity",3,35,15,"Follow dance moves shown on screen"
205,"Obstacle Course","Physical Activity",7,50,25,"Complete timed obstacle course using motion controls"
```

## Tasker Integration

Tasker can:
1. Launch Wii automatically at PE time
2. Log physical activity completions
3. Send parent notification with activity summary
4. Track calories burned (estimate)

## Benefits

1. **Gamifies Exercise**: Makes PE fun
2. **Accurate Tracking**: Wii sensors are precise
3. **Immediate Feedback**: Real-time counting/scoring
4. **Variety**: Endless activity possibilities
5. **Progress Tracking**: See improvement over time

## Implementation Notes

- WiiPython has motion libraries built-in
- Sensor bar must be positioned correctly (above/below TV)
- Remote batteries should be fresh for best accuracy
- Can create custom activities easily

## Next Steps

1. Set up Wii with sensor bar
2. Install WiiPython motion libraries
3. Add physical activity quests to Baserow
4. Create 5-10 activity mini-games
5. Test with real jumping jacks/balance exercises

---

**Status**: Ready to implement
**Hardware Required**: Wii console, sensor bar, Wii remote (already have)
**Cost**: $0.00
