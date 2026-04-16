# 🎮 Nintendo Wii → Ezra's Quest Gaming Console

## Overview
Transform your Nintendo Wii into a dedicated Ezra's Quest gaming console that boots directly into the quest system with a custom loading screen.

---

## 🎯 System Architecture

### Components:
1. **Nintendo Wii** - Gaming hardware
2. **Homebrew Channel** - Custom software loader
3. **Ezra's Quest Boot App** - Auto-launches on startup
4. **USB Key** - Parent dashboard access (like a physical admin key)
5. **Loading Screen** - Dual app interface with Ignavor animation

---

## 📋 Hardware Requirements

- ✅ Nintendo Wii console
- ✅ SD Card (2GB+ for homebrew)
- ✅ USB Flash Drive (for parent key)
- ✅ TV/Monitor with composite or HDMI input
- ✅ Wii Remote
- ✅ WiFi connection (for syncing with phone/laptop)

---

## 🛠️ Software Stack

### On Wii:
1. **LetterBomb** or **Bannerbomb** - Initial homebrew exploit
2. **Homebrew Channel** - App launcher
3. **Ezra's Quest Wii App** - Custom Python-based game (via WiiPython)
4. **USB Loader** - Detects parent USB key

### On Your Phone/Laptop:
1. **Tasker** (Android) - Controls Wii power via smart plug
2. **Quest Sync Service** - Syncs progress between Wii and phone
3. **Parent Dashboard** - Accessible when USB key inserted

---

## 🚀 Installation Steps

### Step 1: Install Homebrew Channel

```bash
# On your computer:
1. Download LetterBomb from please.hackmii.com
2. Enter Wii MAC address
3. Extract to SD card root
4. Insert SD card into Wii
5. Check Wii Message Board for letter
6. Launch → Install Homebrew Channel
```

### Step 2: Install WiiPython

```bash
# Download WiiPython to SD:/apps/wiipython/
1. Get WiiPython from wiibrew.org
2. Extract to SD card
3. Launch from Homebrew Channel
```

### Step 3: Install Ezra's Quest

```bash
# Copy quest system to Wii
SD:/apps/ezrasquest/
├── boot.dol (compiled Wii app)
├── icon.png (Ignavor dragon icon)
├── meta.xml (app metadata)
├── quest_system.py (main game)
├── loading_screen.py (dual interface loader)
└── assets/
    ├── ignavor_idle.gif
    ├── ignavor_roar.gif
    ├── backgrounds/
    └── sounds/
```

---

## 🎨 Loading Screen Design

### Dual App Interface
When Wii boots, show:

```
┌─────────────────────────────────────────┐
│                                         │
│         🔥 EZRA'S QUEST 🔥             │
│                                         │
│     ⠀⠀⠀🐉 IGNAVOR AWAKENS...          │
│                                         │
│  [████████████░░░░░░░░] 75%            │
│                                         │
│  Loading Quest Realm...                │
│                                         │
│                                         │
│  Press B for Parent Dashboard          │
│  (USB Key Required)                    │
│                                         │
└─────────────────────────────────────────┘
```

### Animation Sequence:
1. **0-2 seconds**: Ignavor egg cracks
2. **2-4 seconds**: Dragon emerges, stretches wings
3. **4-6 seconds**: Breathes fire (loading bar fills)
4. **6-8 seconds**: Roars (sound effect)
5. **8 seconds**: Game launches OR parent dashboard if USB detected

---

## 💻 Code Implementation

### File 1: Loading Screen (`loading_screen.py`)

Created in next section...

### File 2: Boot Configuration (`boot.py`)

Created in next section...

### File 3: USB Key Detection (`usb_check.py`)

Created in next section...

---

## 🔐 Parent Dashboard Access

### USB Key System:
1. **No USB**: Normal game boots
2. **USB Inserted**: Parent dashboard launches
3. **USB Contains**: Config file with password

### Parent Dashboard Features:
- View all quest conversations
- Modify quest difficulty
- Add custom quests
- Export progress data
- Update game settings
- Sync with phone/laptop

---

## 🔄 Tasker Integration

### Auto-Power On:
```javascript
Profile: Ezra Wakes Up
  Time: 7:00 AM

  Task: Launch Ezra's Quest
    1. Smart Plug → Turn ON (Wii)
    2. Wait 30 seconds
    3. Notification: "Ezra's Quest is ready!"
```

### Auto-Sync:
```javascript
Profile: Wii Quest Completed
  Event: HTTP Request from Wii

  Task: Sync Progress
    1. Receive quest data
    2. Update ezra_stats.txt
    3. Sync to GitHub
    4. Send parent notification
```

---

## 📡 WiFi Sync Setup

### Wii → Phone Communication:

```python
# On Wii (quest_system.py)
import socket

def sync_progress():
    """Send quest completion to phone"""
    phone_ip = "192.168.1.100"  # Your phone's IP
    data = {
        "quest": "Morning Reading",
        "xp": 50,
        "gold": 25,
        "timestamp": time.time()
    }

    sock = socket.socket()
    sock.connect((phone_ip, 8080))
    sock.send(json.dumps(data).encode())
    sock.close()
```

```python
# On Phone (Tasker/Python)
from http.server import BaseHTTPRequestHandler, HTTPServer

class QuestSyncHandler(BaseHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers['Content-Length'])
        data = json.loads(self.rfile.read(length))

        # Update stats
        update_ezra_stats(data)

        # Send notification
        send_notification(f"Quest completed! +{data['xp']} XP")

        self.send_response(200)
        self.end_headers()

# Run server
server = HTTPServer(('0.0.0.0', 8080), QuestSyncHandler)
server.serve_forever()
```

---

## 🎮 Wii Remote Controls

### In-Game:
- **A Button**: Select/Confirm
- **B Button**: Back/Cancel
- **D-Pad**: Navigate menus
- **+**: Pause menu
- **Home**: Return to Homebrew Channel
- **1**: Chat with Ignavor
- **2**: View stats

### Parent Dashboard:
- **B (hold 3 sec)**: Enter if USB present
- **A + B**: Screenshot quest for review
- **+ and -**: Quick export data

---

## 📊 Progress Tracking

### Data Stored On:
1. **Wii SD Card**: Local quest progress
2. **Phone**: Synced via WiFi
3. **GitHub**: Daily auto-backup
4. **Parent Laptop**: Full conversation logs

### Sync Flow:
```
Wii Quest Complete
    ↓
WiFi Sync → Phone (Tasker)
    ↓
Update ezra_stats.txt
    ↓
GitHub Auto-Commit
    ↓
Parent Notification
```

---

## 🛡️ Safety Features

### Parent Controls:
- ✅ All conversations logged
- ✅ Screen time limits (Tasker-controlled)
- ✅ Age-appropriate content only
- ✅ Emotional flags for parent review
- ✅ Physical USB key for admin access
- ✅ Power controlled by smart plug + Tasker

### Privacy:
- ✅ No internet required for gameplay
- ✅ Local-only by default
- ✅ Parent decides if/when to sync
- ✅ Full data ownership

---

## 🎨 Visual Design

### Color Scheme:
- **Primary**: Deep Purple (#3A1C4A)
- **Secondary**: Fire Orange (#FF6B35)
- **Accent**: Dragon Gold (#FFD700)
- **Background**: Dark Gray (#1E1E1E)
- **Text**: White (#FFFFFF)

### Fonts:
- **Title**: Bebas Neue (Bold)
- **Body**: Courier New (Monospace for retro feel)
- **Dialogue**: Comic Sans (Kid-friendly, readable)

---

## 📝 Next Steps

1. ✅ Install Homebrew Channel on Wii
2. ✅ Set up WiiPython environment
3. ✅ Create loading screen (see LOADING_SCREEN_CODE.py)
4. ✅ Implement USB key detection
5. ✅ Configure Tasker automation
6. ✅ Test WiFi sync
7. ✅ Create parent dashboard
8. ✅ Design physical USB key label

---

## 🔧 Troubleshooting

### Wii won't boot Homebrew:
- Check SD card formatting (FAT32)
- Verify LetterBomb files in root
- Try different exploit (Bannerbomb, str2hax)

### Loading screen black:
- Check WiiPython installation
- Verify asset files present
- Test with simpler Python script first

### WiFi sync fails:
- Confirm phone and Wii on same network
- Check firewall settings
- Verify IP address correct
- Test with ping first

### USB key not detected:
- Format as FAT32
- Create empty file: `EZRA_PARENT_KEY.txt`
- Check USB port (use port 0)

---

## 💡 Future Enhancements

- Voice commands via Wii Remote speaker
- Multiplayer quests (siblings/friends)
- Physical reward printer (via USB)
- AR dragons using Wii camera
- Export quest book as PDF
- Leaderboards (family only)

---

**Status**: Ready for implementation
**Estimated Setup Time**: 2-3 hours
**Kid-Friendly**: ✅ Yes
**Parent-Approved**: ✅ Full control via USB key

🔥 **Let's turn that Wii into Ezra's personal quest console!** 🐉
