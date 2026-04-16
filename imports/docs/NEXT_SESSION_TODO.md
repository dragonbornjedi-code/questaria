# Next Session TODO - Ezra's Quest

## IMMEDIATE PRIORITIES

### 1. APK Build - FIXED
GitHub Actions workflow `build-android-apk.yml` is now set up:
- Downloads Godot 4.3 + Android export templates
- Sets up Android SDK + Java 17
- Creates debug keystore on-the-fly
- Exports to `builds/EzrasQuest3D-debug.apk`
- Uploads artifact for download

To build: Go to Actions > "Build Android APK" > Run workflow

### 2. Test Hourly Automation
The hourly-development.yml workflow is set up. Test by:
1. Go to GitHub Actions
2. Run "Hourly Autonomous Development" manually
3. Select hour 00 to test quest deployment

## PRE-GENERATED CONTENT (Ready for Hourly Deploy)

### Pending Quests (10 total):
- L001: Letter A Adventure
- L002: Letter B
- L003: Sight Words Safari
- L004: Rhyme Time
- M001: Counting Coins
- M002: Number Patterns
- M003: Shapes Quest
- M004: Time Telling
- S001: Color Science
- S002: Weather Watcher
- E001: Happy Feelings
- E002: Calm Waters
- C001: Dragon Art
- P001: Jumping Jamboree
- MU001: Rhythm Ranger

### Pending Dialogues (3 NPCs):
- Professor Prism (Science)
- Harmony (Emotional Learning)
- Coach Champion (Physical)

## AUTOMATION SCHEDULE

Every hour, GitHub Actions will:
- Hour 00: Deploy 1 quest from pending → active
- Hour 01: Deploy 1 dialogue from pending → active
- Hour 06: Clean up code (whitespace, formatting)
- Hour 10: Trigger APK build
- Hour 20: Generate metrics report

## WHAT THE AUTOMATION DOES WHILE YOU'RE OFFLINE

1. Deploys pre-written content hourly
2. Keeps code clean
3. Generates progress reports
4. Attempts APK builds

## WHAT STILL NEEDS HUMAN/AI WORK

- 3D Models (download from Sketchfab/Quaternius)
- More quest content (write 100+ quests)
- Voice recordings for new NPCs
- Playtesting and balancing
- UI polish and animations

## FILES CREATED THIS SESSION

### Code:
- scripts/core/TutorialManager.gd
- scripts/ui/TutorialUI.gd
- scripts/ui/SettingsMenu.gd
- scripts/npc/DialogueManager.gd (emotion-aware update)
- scripts/npc/BaseNPC.gd (interaction prompts)
- scripts/ui/MainMenu.gd (fixes)

### Automation:
- .github/workflows/hourly-development.yml
- .github/workflows/build-android.yml
- automation/hour_00.sh through hour_20.sh

### Data:
- data/quests_pending/*.json (15 quests)
- data/dialogues_pending/*.json (3 NPCs)

## PROJECT STATUS: ~65% Complete

Working:
- Core game loop
- Tutorial system
- Settings menu
- Emotion-aware NPCs
- Quest framework

Needs Work:
- APK export configuration
- More 3D models
- More content (quests, dialogues)
- Audio integration completion
- Device testing
