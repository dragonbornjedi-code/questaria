# EZRA'S QUEST 3D - COMPLETE HOW-TO GUIDE

**Last Updated:** December 27, 2024
**Author:** Phoenix Forge Automation + Joshua

---

## TABLE OF CONTENTS

1. [Project Overview](#project-overview)
2. [File Locations](#file-locations)
3. [How to Generate 3D Models](#how-to-generate-3d-models)
4. [Automation System](#automation-system)
5. [NPC & Character Guide](#npc--character-guide)
6. [Quest System](#quest-system)
7. [Seasonal Content](#seasonal-content)
8. [Credit Tracking](#credit-tracking)
9. [GitHub Actions](#github-actions)
10. [Troubleshooting](#troubleshooting)

---

## PROJECT OVERVIEW

Ezra's Quest is a 3D gamified learning game for Ezra (age 6). Built with Godot 4.3.

### Tech Stack
- **Engine:** Godot 4.3 (GDScript)
- **3D Models:** GLB/GLTF format
- **AI Generation:** Tripo AI, TripoSR, Leonardo.ai
- **Automation:** GitHub Actions (hourly)
- **Version Control:** GitHub

### Core Features
- 20 learning categories (Literacy, Math, Physical Fitness, etc.)
- AI-generated 3D NPCs and companions
- Quest system with XP and Gold rewards
- Seasonal content (holidays)
- Emotion-aware teaching

---

## FILE LOCATIONS

### On Your Phone (Termux)
```
~/repos/phoenix-forge-ecosystem/1_EzrasQuest/EzrasQuest3D-Godot/
├── automation/                    # All automation scripts
│   ├── ai_3d_generator.py        # Tripo API 3D generation
│   ├── ai_code_generator.py      # GDScript code generation
│   ├── autonomous_3d_pipeline.py # Full autonomous pipeline
│   ├── concept_prompts.json      # AI image prompts for all characters
│   ├── credit_tracker.py         # API credit tracking
│   ├── triposr_generator.py      # TripoSR integration
│   ├── TripoSR_EzraQuest.ipynb   # Google Colab notebook
│   ├── hour_00.sh ... hour_23.sh # Hourly automation scripts
│   └── generation_progress.json  # Tracks what's been generated
│
├── assets/
│   ├── models/generated/         # 3D models go here
│   │   ├── npcs/                 # NPC models
│   │   ├── companions/           # Pet/companion models
│   │   ├── items/                # Collectible models
│   │   ├── environment/          # Trees, buildings, etc.
│   │   ├── seasonal/             # Holiday models
│   │   │   └── spiderman_christmas.glb  # Already here!
│   │   └── MANIFEST.json         # List of all models
│   │
│   └── audio/                    # Sound effects & music
│
├── scripts/
│   ├── npc/                      # NPC behavior scripts
│   │   ├── coach_dash.gd         # Sonic (Speed coach)
│   │   ├── coach_power.gd        # Knuckles (Strength coach)
│   │   ├── coach_flight.gd       # Tails (Gymnastics coach)
│   │   ├── pe_coach_manager.gd   # Routes to correct PE coach
│   │   └── seasonal/
│   │       └── spiderman_christmas.gd
│   │
│   ├── companions/               # Pet companion scripts
│   ├── minigames/               # Mini-game logic
│   └── managers/
│       └── seasonal_manager.gd   # Holiday content manager
│
└── scenes/                       # Godot scene files
```

### On GitHub
```
https://github.com/dragonbornjedi-code/phoenix-forge-ecosystem
└── 1_EzrasQuest/EzrasQuest3D-Godot/
```

### On Your Phone's Internal Storage
```
/storage/emulated/0/Download/
├── spiderman christmas 3d model.glb  # Downloaded models
└── [other downloads]

/storage/emulated/0/Ecosystem/
└── [Your ecosystem files]
```

---

## HOW TO GENERATE 3D MODELS

### Method 1: Tripo Website (Manual, Uses Credits)
1. Go to https://studio.tripo3d.ai
2. Enter a prompt from `concept_prompts.json`
3. Wait for generation (~2-5 min)
4. Download the GLB file
5. Copy to `assets/models/generated/[category]/`

### Method 2: TripoSR + Google Colab (FREE, Unlimited)

**Step 1: Generate a Concept Image**
1. Go to one of these FREE sites:
   - https://leonardo.ai (best quality)
   - https://www.bing.com/create (DALL-E 3)
   - https://playground.com
2. Copy a prompt from `concept_prompts.json`
3. Generate and download the image (PNG)

**Step 2: Convert to 3D with TripoSR**
1. Open Google Colab: https://colab.research.google.com
2. Upload the notebook: `automation/TripoSR_EzraQuest.ipynb`
3. Click **Runtime → Change runtime type → T4 GPU**
4. Run all cells in order
5. Upload your image when prompted
6. Download the GLB file

**Step 3: Add to Game**
1. Copy the GLB to your phone
2. Move to: `assets/models/generated/[category]/[name].glb`
3. Git add, commit, push

### Method 3: Autonomous Pipeline (Runs Itself)

The GitHub Actions workflow runs every hour and:
1. Checks what models are missing
2. Generates them using available APIs
3. Commits to the repository

**To trigger manually:**
```bash
gh workflow run hourly-development.yml
```

---

## AUTOMATION SYSTEM

### GitHub Actions Workflow
**File:** `.github/workflows/hourly-development.yml`

**Schedule:**
- Runs at :00 (main work) and :30 (polish) every hour
- Uses secrets: GROQ_API_KEY, TRIPO_API_KEY, MESHY_API_KEY

**What it does:**
- Runs hour-specific scripts (hour_00.sh, hour_10.sh, etc.)
- Generates GDScript code with AI
- Creates 3D models
- Commits changes automatically

### Hour Scripts
| Hour | Script | What It Does |
|------|--------|--------------|
| 00 | hour_00.sh | Daily reset, cleanup |
| 02 | hour_02.sh | Generate quests |
| 04 | hour_04.sh | Companion logic |
| 06 | hour_06.sh | Morning quests |
| 10 | hour_10.sh | **3D NPC Generation** |
| 12 | hour_12.sh | Mini-games |
| 14 | hour_14.sh | UI components |
| 16 | hour_16.sh | Sound system |
| 18 | hour_18.sh | Evening content |
| 20 | hour_20.sh | **3D Companions/Items + Metrics** |
| 22 | hour_22.sh | Polish and testing |

### Credit Tracker
**File:** `automation/credit_tracker.py`

**Commands:**
```bash
# Check status
python3 automation/credit_tracker.py status

# View remaining credits
python3 automation/credit_tracker.py remaining

# View history
python3 automation/credit_tracker.py history
```

**Features:**
- Tracks Tripo, Meshy, Groq usage
- Monthly auto-reset on the 1st
- Warns at 80% usage
- Blocks at 100% to prevent overage

---

## NPC & CHARACTER GUIDE

### Physical Education Coaches (Sonic Team)

| NPC | Character | Specialty | Quest Types |
|-----|-----------|-----------|-------------|
| Coach Dash | Sonic | Speed & Agility | Running, sprints, cardio |
| Coach Power | Knuckles | Strength | Push-ups, squats, planks |
| Coach Flight | Tails | Gymnastics | Stretching, balance, aerobics |

**The PE Coach Manager** (`pe_coach_manager.gd`) automatically routes quests:
- Speed quests → Coach Dash
- Strength quests → Coach Power
- Flexibility quests → Coach Flight

### Other NPCs
| NPC | Role | Category |
|-----|------|----------|
| Professor Wisdom | Literacy Teacher | L |
| Captain Calculate | Math Teacher | M |
| Explorer Emma | Science Teacher | S |
| Coach Champion | Team Sports | PF |
| Harmony Healer | Emotional Wellness | ER |
| Sage Storyteller | History/Culture | H |
| Melody Musician | Music/Arts | MP |

### Companions
| Companion | Type | Helper For |
|-----------|------|------------|
| Sparky | Fire Dragon | General encouragement |
| Whisper | Fairy | Magic & wonder |
| Echo | Parrot | Literacy/reading |
| Zen | Cloud Spirit | Meditation/calm |
| Digit | Robot | Math |

---

## QUEST SYSTEM

### Categories (20 total)
**Academic:** L, M, S, T, H, LC
**Physical:** PF, YM, GM, FM
**Emotional:** ER, SS, SC, MM
**Life:** HS, SA, MR, TM
**Creative:** VA, MP

### Quest Structure
```gdscript
{
    "id": "PF001",          # Category + 3 digits
    "name": "Jumping Jacks",
    "description": "Do 10 jumping jacks!",
    "type": "physical",
    "xp": 15,
    "gold": 8,
    "difficulty": 1         # 1-5
}
```

### Rewards
| Difficulty | XP | Gold |
|------------|-----|------|
| 1 | 10-20 | 5-10 |
| 2 | 20-40 | 10-20 |
| 3 | 40-60 | 20-30 |
| 4 | 60-80 | 30-40 |
| 5 | 80-100 | 40-50 |

---

## SEASONAL CONTENT

### How It Works
The `seasonal_manager.gd` automatically activates NPCs based on month:

| Season | Months | Active NPCs |
|--------|--------|-------------|
| Winter Holiday | Dec, Jan | Spider-Man Christmas |
| Valentine | Feb | (coming soon) |
| Spring/Easter | Mar, Apr | (coming soon) |
| Summer | Jun-Aug | (coming soon) |
| Halloween | Oct | (coming soon) |
| Thanksgiving | Nov | (coming soon) |

### Adding New Seasonal NPCs
1. Create 3D model: `assets/models/generated/seasonal/[name].glb`
2. Create script: `scripts/npc/seasonal/[name].gd`
3. Add to seasonal_manager.gd seasons dict
4. Test by changing system date

---

## CREDIT TRACKING

### Current Limits
| API | Monthly Limit | Per Model |
|-----|---------------|-----------|
| Tripo | 300 credits | ~10 credits |
| Meshy | 200 credits | ~10 credits |
| Groq | 100k tokens | ~1k tokens |

### Your Tripo Referral
- **Code:** YRDPPA
- **Link:** https://studio.tripo3d.ai?invite_code=YRDPPA

Share to earn more credits!

### FREE Alternatives
- **TripoSR:** Unlimited, runs on GPU (Colab)
- **Leonardo.ai:** Free tier for images
- **Bing Image Creator:** Free DALL-E 3

---

## GITHUB ACTIONS

### Secrets Required
Set these at: `github.com/dragonbornjedi-code/phoenix-forge-ecosystem/settings/secrets/actions`

| Secret | Purpose |
|--------|---------|
| GROQ_API_KEY | AI code generation |
| TRIPO_API_KEY | 3D model generation |
| MESHY_API_KEY | 3D model backup |

### Manual Trigger
```bash
# Trigger the hourly workflow now
gh workflow run hourly-development.yml

# Trigger specific hour
gh workflow run hourly-development.yml -f hour_override=10
```

### View Runs
```bash
# List recent runs
gh run list

# View specific run
gh run view [run-id]
```

---

## TROUBLESHOOTING

### "403 Forbidden" from Tripo API
- Check if API key is active on Tripo dashboard
- Verify credits are available (website vs API might differ)
- Try generating a new API key

### Models not appearing in game
1. Verify GLB file is in correct folder
2. Check file isn't corrupted (open in Blender)
3. Reimport in Godot: right-click → Reimport

### GitHub Actions failing
1. Check workflow logs: `gh run view [id] --log`
2. Verify secrets are set correctly
3. Check if API credits exhausted

### TripoSR Colab issues
- Make sure GPU is enabled (Runtime → Change runtime type)
- Reinstall if packages conflict: `!pip install -r requirements.txt --force`

---

## QUICK REFERENCE COMMANDS

```bash
# From phone (Termux):

# Check 3D generation status
cd ~/repos/phoenix-forge-ecosystem/1_EzrasQuest/EzrasQuest3D-Godot
python3 automation/credit_tracker.py status

# Run autonomous pipeline
python3 automation/autonomous_3d_pipeline.py --max 3

# Trigger GitHub Actions
gh workflow run hourly-development.yml

# Push changes
git add -A && git commit -m "Update" && git push

# Check what models exist
ls assets/models/generated/*/

# View prompts for characters
cat automation/concept_prompts.json | python3 -m json.tool | less
```

---

## LINKS

- **GitHub Repo:** https://github.com/dragonbornjedi-code/phoenix-forge-ecosystem
- **Tripo AI:** https://studio.tripo3d.ai
- **TripoSR:** https://github.com/VAST-AI-Research/TripoSR
- **Leonardo.ai:** https://leonardo.ai
- **Bing Image Creator:** https://www.bing.com/create
- **Godot Engine:** https://godotengine.org

---

## SUPPORT

If you get stuck:
1. Check this guide first
2. Look at existing scripts for examples
3. Run Claude Code and ask!

---

*Made with ❤️ for Ezra by Phoenix Forge*
