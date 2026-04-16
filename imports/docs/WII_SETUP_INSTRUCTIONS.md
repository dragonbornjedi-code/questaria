# WII MOTION TRACKING - COMPLETE SETUP GUIDE
## For Ezra's Quest Physical Exercise Tracking
## OFFLINE INSTRUCTIONS - No WiFi Needed

---

# HARDWARE YOU NEED

## From Your Inventory:
- [ ] 1x Nintendo Wii Balance Board (the one you stand on)
- [ ] 1x Wiimote (white controller)
- [ ] 1x Nunchuk (optional, plugs into Wiimote)
- [ ] 1x Mini PC (Ubuntu) with Bluetooth
- [ ] Fresh AA batteries for Wiimote and Balance Board

## Connections:
```
[Wiimote] ----Bluetooth----> [Mini PC]
[Balance Board] --Bluetooth--> [Mini PC]

NO sensor bar needed for exercise tracking!
(Sensor bar is only for pointing at TV)
```

---

# MINI PC SETUP COMMANDS

## Step 1: Install Bluetooth & Wii Libraries
```bash
# Update system
sudo apt update

# Install Bluetooth
sudo apt install -y bluetooth bluez bluez-tools

# Install Wii libraries
sudo apt install -y python3-cwiid libcwiid1 wmgui

# Install Python dependencies
pip3 install requests
```

## Step 2: Enable Bluetooth
```bash
# Start Bluetooth service
sudo systemctl start bluetooth
sudo systemctl enable bluetooth

# Check Bluetooth is working
bluetoothctl power on
bluetoothctl agent on
```

## Step 3: Copy Code to Mini PC
```bash
# Option A: USB drive
# Copy from phone: ~/repos/phoenix-forge-ecosystem/1_EzrasQuest/Wii_Integration/

# Option B: Git (if you have internet later)
cd ~/
git clone https://github.com/DragonBornJedi-Code/phoenix-forge-ecosystem.git
cd phoenix-forge-ecosystem/1_EzrasQuest/Wii_Integration/src/
```

---

# PAIRING WIIMOTE

## Step 1: Put Wiimote in Sync Mode
```
Press 1+2 buttons simultaneously
LEDs will flash rapidly
```

## Step 2: Run Connection Script
```bash
cd ~/phoenix-forge-ecosystem/1_EzrasQuest/Wii_Integration/src/
python3 wii_tracker.py
```

## Step 3: Wait for Connection
```
You'll see: "Press 1+2 on Wiimote to sync..."
LEDs stop flashing = Connected!
Wiimote will vibrate briefly to confirm
```

## Troubleshooting:
```bash
# If connection fails, try:
sudo hcitool scan  # Find Wiimote MAC address
bluetoothctl
  > scan on
  > pair XX:XX:XX:XX:XX:XX  # Wiimote MAC
  > trust XX:XX:XX:XX:XX:XX
  > connect XX:XX:XX:XX:XX:XX
```

---

# PAIRING BALANCE BOARD

## Step 1: Open Battery Compartment
```
Bottom of the board, slide cover off
Find the RED sync button inside
```

## Step 2: Press Sync Button
```
Press the red button
Blue LED on board will flash
```

## Step 3: Run Connection Script
```bash
python3 balance_tracker.py
```

## Step 4: Step On When Prompted
```
Wait for "Connected!" message
Step onto the board
System will detect your weight
```

---

# RUNNING EXERCISES

## Test Everything Works (Mock Mode)
```bash
cd ~/phoenix-forge-ecosystem/1_EzrasQuest/Wii_Integration/src/
python3 quest_integration.py
```

## Run Real Exercises
```bash
# Start the quest runner
python3 -c "
from quest_integration import WiiQuestRunner

runner = WiiQuestRunner()
runner.connect_wiimote(mock=False)  # Real hardware!

# Pick a quest:
# PF001 = 20 Jumping Jacks
# PF002 = 15 High Knees
# PF003 = 10 Arm Raises
# PF004 = 10 Squats

runner.start_quest('PF001')

while runner.is_active:
    runner.update()
"
```

## Balance Board Exercises
```bash
python3 -c "
from quest_integration import WiiQuestRunner

runner = WiiQuestRunner()
runner.connect_balance_board(mock=False)

# Pick a quest:
# YM001 = 30 sec Mountain Pose
# YM002 = 20 sec Tree Pose
# YM003 = Weight Shift Dance
# YM004 = 60 sec Stillness

runner.start_quest('YM001')

while runner.is_active:
    runner.update()
"
```

---

# WHAT EACH FILE DOES

```
Wii_Integration/src/
├── wii_tracker.py       # Connects to Wiimote, reads accelerometer
├── exercise_counter.py  # Counts jumping jacks, squats, etc.
├── balance_tracker.py   # Reads Balance Board pressure sensors
├── quest_integration.py # Ties it all to Ezra's Quest
└── __init__.py          # Module loader
```

---

# EXERCISE → HARDWARE MAPPING

| Exercise | Hardware | How It Works |
|----------|----------|--------------|
| Jumping Jacks | Wiimote | Detects arm up/down motion |
| High Knees | Wiimote | Detects bouncing motion |
| Arm Raises | Wiimote | Detects Y-axis tilt |
| Squats | Wiimote | Detects Z-axis (vertical) |
| Yoga Poses | Balance Board | Detects stillness/stability |
| Weight Shifts | Balance Board | Detects lean direction |

---

# QUICK REFERENCE COMMANDS

```bash
# Install everything
sudo apt install -y bluetooth bluez python3-cwiid

# Start Bluetooth
sudo systemctl start bluetooth

# Test Wiimote (with GUI)
wmgui

# Run quest system
cd ~/phoenix-forge-ecosystem/1_EzrasQuest/Wii_Integration/src/
python3 quest_integration.py
```

---

# FILES ON YOUR PHONE

All code is at:
```
~/repos/phoenix-forge-ecosystem/1_EzrasQuest/Wii_Integration/src/
```

Copy to Mini PC via:
- USB drive
- Syncthing (when online)
- Direct file transfer

---

# NEXT SESSION TODO

1. [ ] Get Wiimote + Balance Board + batteries
2. [ ] Connect Mini PC to monitor
3. [ ] Run install commands above
4. [ ] Pair Wiimote (press 1+2)
5. [ ] Pair Balance Board (red sync button)
6. [ ] Test with mock mode first
7. [ ] Test with real hardware
8. [ ] Have Ezra try 10 jumping jacks!

---

*Created: December 28, 2025*
*For: Joshua (Phoenix Forge)*
*Location: /storage/emulated/0/Download/WII_SETUP_INSTRUCTIONS.md*
