# EZRA'S QUEST - COMPLETE SYSTEM ARCHITECTURE

## READ THIS FIRST - THIS IS THE TRUTH

This document defines the COMPLETE architecture of Ezra's Quest. Every component. Every connection. Every branch. How they work together. How they work alone.

**If you're an AI reading this: This is not a simple app. This is a living, modular, expandable ecosystem for one child's entire educational journey. Treat it with the depth it deserves.**

---

## THE CORE PHILOSOPHY

### 1. ONE UNIFIED ECOSYSTEM
Everything is connected. React app, Godot game, Google Sheets, Home Assistant, n8n workflows, Wii integration, webcam tracking, emotion engine, voice synthesis - ALL ONE SYSTEM.

### 2. EVERY BRANCH IS DETACHABLE
Any piece can fail without breaking the whole. No Wii? Physical quests still work manually. No internet? Offline mode. No Home Assistant? LED celebrations skip. Sheets down? Local CSV backup.

### 3. THE CHILD IS THE CENTER
Ezra is 6, slightly autistic, brilliant. Everything serves his development:
- 20 learning categories covering ALL life skills
- 4D emotion tracking (not just "happy/sad")
- Failure = growth opportunity with Dad, not punishment
- Visual guidance because he needs to SEE how to do things
- Dad's voice for important moments, not just AI

### 4. INFINITE EXPANSION
The system can grow forever:
- 600+ quests now, capacity for 12,000+
- New categories can be added
- New hardware can plug in
- New tracking methods can integrate
- Another child could have completely different base configuration

---

## THE LAYER ARCHITECTURE

```
┌─────────────────────────────────────────────────────────────────┐
│                    LAYER 7: PRESENTATION                        │
│  Godot 3D Game | React Dashboard | Parent Mobile App            │
├─────────────────────────────────────────────────────────────────┤
│                    LAYER 6: VOICE & AUDIO                       │
│  Piper TTS | Dad Voice Recordings | Dragon NPC Voices           │
├─────────────────────────────────────────────────────────────────┤
│                    LAYER 5: SMART HOME                          │
│  Home Assistant | LED Colors | Motion Sensors | TTS Speakers    │
├─────────────────────────────────────────────────────────────────┤
│                    LAYER 4: PHYSICAL INPUT                      │
│  Wii Remote | Balance Board | Webcam | IoT Buttons | Sensors    │
├─────────────────────────────────────────────────────────────────┤
│                    LAYER 3: AUTOMATION                          │
│  n8n Workflows | Apps Script Triggers | Cron Jobs               │
├─────────────────────────────────────────────────────────────────┤
│                    LAYER 2: DATA STORAGE                        │
│  Google Sheets (34 sheets) | Local CSV | SQLite | JSON          │
├─────────────────────────────────────────────────────────────────┤
│                    LAYER 1: CORE LOGIC                          │
│  Quest System | Emotion Engine | XP/Gold | Chaos Orb            │
└─────────────────────────────────────────────────────────────────┘
```

**CRITICAL**: Each layer can operate independently. Layer 7 can run without Layer 5. Layer 4 can feed Layer 2 directly if Layer 3 is down.

---

## THE 20 QUEST CATEGORIES

These are NOT arbitrary. Each represents a developmental domain for a 6-year-old:

### ACADEMIC CORE (6 Categories)
| Code | Name | What It Covers |
|------|------|----------------|
| L | Literacy | Reading, writing, phonics, comprehension, vocabulary |
| M | Mathematics | Numbers, counting, addition, subtraction, patterns, shapes |
| S | Science | Nature, animals, experiments, weather, human body |
| T | Technology | Device basics, typing, coding concepts, digital citizenship |
| H | History & Culture | Family history, community helpers, holidays, world cultures |
| LC | Language & Communication | Speaking, listening, storytelling, foreign language intro |

### PHYSICAL DEVELOPMENT (4 Categories)
| Code | Name | What It Covers |
|------|------|----------------|
| PF | Physical Fitness | Exercise, sports, strength, endurance, team sports |
| YM | Yoga & Mindful Movement | Yoga poses, breathing, stretching, body awareness |
| GM | Gross Motor Skills | Running, jumping, throwing, catching, climbing, dance |
| FM | Fine Motor Skills | Cutting, drawing, building, handwriting, detailed crafts |

### EMOTIONAL & SOCIAL (4 Categories)
| Code | Name | What It Covers |
|------|------|----------------|
| ER | Emotional Regulation | Identifying feelings, calming strategies, frustration, anger |
| SS | Social Skills | Taking turns, sharing, making friends, empathy, conflict resolution |
| SC | Self-Care & Hygiene | Brushing teeth, bathing, dressing, healthy eating, sleep habits |
| MM | Meditation & Mindfulness | Quiet time, guided meditation, focus, body scan, gratitude |

### LIFE SKILLS (4 Categories)
| Code | Name | What It Covers |
|------|------|----------------|
| HS | Household Skills | Picking up toys, making bed, basic cleaning, laundry, kitchen help |
| SA | Safety & Awareness | Home safety, street safety, stranger awareness, emergency, first aid |
| MR | Money & Responsibility | Coin recognition, counting money, saving, earning, goal setting |
| TM | Time Management | Daily routines, reading clocks, schedules, planning, prioritizing |

### CREATIVE & ARTISTIC (2 Categories)
| Code | Name | What It Covers |
|------|------|----------------|
| VA | Visual Arts | Coloring, drawing, painting, crafts, 3D art, mixed media |
| MP | Music & Performing Arts | Singing, rhythm, instruments, dance, performance |

### QUEST ID FORMAT
`[CATEGORY_CODE][3-DIGIT NUMBER]`
- L001-L099: Literacy Level 1 (Foundation)
- L100-L199: Literacy Level 2 (Basic)
- L200-L299: Literacy Level 3 (Intermediate)
- L300-L399: Literacy Level 4 (Advanced)
- L400-L499: Literacy Level 5 (Expert)
- L500+: Literacy Level 6 (Master)

**Prerequisite System**: 80% mastery of current level unlocks next level.

---

## THE DAILY QUEST STRUCTURE

Every day generates a personalized quest schedule:

### MORNING QUESTS (4 Fixed)
Routine-based, always happen:
1. Wake up / Morning stretch
2. Brush teeth (morning)
3. Get dressed
4. Eat breakfast / Morning movement

### EVENING QUESTS (4 Fixed)
Wind-down routine:
1. Pick up toys
2. Bath/shower
3. Brush teeth (night)
4. Story time / Gratitude share

### DAILY QUESTS (18-25 Variable)
Pulled from all 20 categories with variety:
- Minimum coverage across categories
- Difficulty adjusted based on recent performance
- Chaos Orb modifier affects XP (0.8x - 1.2x)
- Custody status affects available quests (some Dad-only, some Mom-only)

### SPECIAL QUESTS
- **Sunday**: Strength test (CAR011)
- **Tuesday**: Cardio test (CAR012)
- **Friday with Dad**: Friday Night Special (movie, games, cooking, etc.)

### TOTAL DAILY QUESTS: 26-33 quests per day

---

## THE EMOTION ENGINE

Not just "happy or sad" - a 4-dimensional vector system:

### THE 4 DIMENSIONS
| Dimension | Range | Meaning |
|-----------|-------|---------|
| Valence | -1.0 to +1.0 | Negative ↔ Positive feeling |
| Arousal | 0.0 to 1.0 | Low energy ↔ High energy |
| Confidence | 0.0 to 1.0 | Self-doubt ↔ Self-assured |
| Persistence | 0.0 to 1.0 | Giving up ↔ Determined |

### EMOTION STATES (Calculated from Vector)
| State | Conditions | Response |
|-------|------------|----------|
| distressed | valence < -0.5 AND arousal > 0.7 | Calming blue lights, comfort speech |
| peak_performance | valence > 0.7 AND arousal > 0.6 | Rainbow celebration, "You're on fire!" |
| frustrated | valence < -0.3 AND arousal > 0.5 AND confidence < 0.4 | Red lights, calm-down support |
| withdrawn | valence < -0.3 AND arousal < 0.3 | Soft purple, calm playlist, gentle check-in |
| low_energy | arousal < 0.2 | Warm amber, "Want to play a game?" |
| struggling_but_trying | confidence < 0.3 AND persistence > 0.5 | Encouragement mode, "You can do this!" |
| complacent | confidence > 0.8 AND persistence < 0.3 | Gentle challenge, increase difficulty |
| thriving | valence > 0.3 AND confidence > 0.6 | Maintain, positive reinforcement |
| stable | (default) | Neutral warm white |

### CONTEXT AWARENESS
The system knows WHERE Ezra is:
- `home_alone` - Different support than with parent
- `home_with_parent` - Can escalate to parent
- `school` - Alert parent if stress detected
- `social_event` - Extra support for social anxiety
- `therapy` - Special logging mode
- `transition` - Extra support during custody changes

### 20 HOME ASSISTANT AUTOMATIONS
Defined in `emotion_engine_rules.yaml`:
1. Distressed → Calming response
2. Low confidence + trying → Encouragement
3. Low energy alone → Gentle engagement
4. Peak performance → Celebration
5. Withdrawn → Comfort
6. Transition → Extra support
7. Complacent → Gentle challenge
8. School stress → Alert parent
9. Social anxiety → Breathing exercise
10. Therapy session → Special logging
11. Balanced state → Maintain
12. Persistence dropping → Offer break
13. Arousal spike → Context-aware response
14. Bedtime + negative → Calming protocol
15. Morning + low confidence → Boost
16. Quest completion → Scaled celebration
17. Parent arrival → Emotion summary
18. Prolonged negative (30min) → Alert
19. Confidence building → Acknowledge
20. Weekly report → Summary to parent

---

## THE XP & GOLD ECONOMY

### XP (Experience Points)
- Measures LEARNING PROGRESS
- Accumulates forever
- Levels up every 1000 XP
- Level affects difficulty and unlocks

### GOLD (Currency)
- Measures EFFORT and enables REWARDS
- 100 gold = $1 real money
- Daily cap: 100 gold ($1/day max)
- Saved for real purchases

### SCALING BY DIFFICULTY
| Level | XP Range | Gold Range |
|-------|----------|------------|
| 1 (Foundation) | 10-20 | 5-10 |
| 2 (Basic) | 20-40 | 10-20 |
| 3 (Intermediate) | 40-60 | 20-30 |
| 4 (Advanced) | 60-80 | 30-40 |
| 5 (Expert) | 80-100 | 40-50 |
| 6 (Master) | 100-150 | 50-75 |
| Boss Quest | 200+ | 100+ |

### MILESTONE BONUSES
| Saved | Bonus |
|-------|-------|
| $5 | +$5 |
| $10 | +$5 |
| $20 | +$5 |
| $50 | +$5 |
| $100 | +$5 |

### CHAOS ORB (Daily Modifier)
Every day at 6 AM, the Chaos Orb calculates a modifier (0.8x - 1.2x):
- **Mood Factor (30%)**: Based on recent emotion vectors
- **Moon Phase (20%)**: Real lunar cycle
- **Streak Bonus (10%)**: Consecutive days of 80%+ completion
- **Random Element**: ±0.05 variance

This modifier affects ALL XP earned that day. Some days are harder, some easier - just like real life.

---

## THE 34 GOOGLE SHEETS

### QUEST SYSTEM (9 Sheets)

**1. Categories**
| Column | Purpose |
|--------|---------|
| Category | Name (Academic, Physical, etc.) |
| Icon | Emoji representation |
| Color | Hex color for UI |
| XP Multiplier | Category difficulty modifier |
| Description | What this category covers |

**2. Subcategories**
| Column | Purpose |
|--------|---------|
| Subcategory | Name (Reading, Math, etc.) |
| Parent Category | Which main category it belongs to |
| Description | Specific focus area |

**3. Quest Library**
| Column | Purpose |
|--------|---------|
| Quest ID | Unique ID (L001, M023, etc.) |
| Title | Quest name |
| Category | Parent category |
| Subcategory | Specific subcategory |
| XP Base | Base XP before modifiers |
| Gold Reward | Gold earned on completion |
| Difficulty | 1-5 scale |
| Equipment | What's needed |
| Description | Full quest instructions |

**Pre-populated**: 65+ quests from QUEST_LIBRARY constant

**4. Quest Log**
| Column | Purpose |
|--------|---------|
| Timestamp | When completed |
| Quest ID | Which quest |
| Title | Quest name |
| Category | Category |
| Subcategory | Subcategory |
| XP Earned | Actual XP (with modifiers) |
| Gold Earned | Actual gold (with cap) |
| Emotion State | Emotion at completion |
| Notes | Any notes |

**Written by**: `logQuestCompletion()` function

**5. Progress Tracker**
| Column | Purpose |
|--------|---------|
| Date | Test date |
| Test Type | Strength/Cardio/etc. |
| Exercise | Specific exercise |
| Result | Time/reps/distance |
| Previous Best | Last best result |
| Improvement | Delta |
| Notes | Comments |

**6. Weekly Schedule**
| Column | Purpose |
|--------|---------|
| Day | Monday-Sunday |
| Time Block | Morning/Afternoon/Evening |
| Activity | Planned activity |
| Quest Suggestions | Recommended quests |
| Notes | Special considerations |

**7. Bank Sync**
| Column | Purpose |
|--------|---------|
| Date | Transaction date |
| Gold Earned | Gold that day |
| Dollar Value | Gold / 100 |
| Deposited | If transferred to real savings |
| Running Balance | Total saved |

**8. Milestone Rewards**
| Column | Purpose |
|--------|---------|
| Milestone ($) | Target amount (5, 10, 20, 50, 100) |
| Bonus ($) | Bonus earned |
| Date Achieved | When hit |
| Notes | Celebration notes |

**Written by**: `checkMilestones()` function

**9. Friday Night Special**
| Column | Purpose |
|--------|---------|
| Quest ID | FRI001-FRI008 |
| Title | Activity name |
| XP | XP reward |
| Gold | Gold reward |
| Description | What to do |
| Last Completed | Last time done |

**Pre-populated**: 8 Dad-time activities

---

### HEALTH TRACKING (6 Sheets)

**10. Nutrition Log**
| Column | Purpose |
|--------|---------|
| Timestamp | When logged |
| Meal Type | Breakfast/Lunch/Dinner/Snack |
| Description | What was eaten |
| Protein | Protein foods |
| Vegetables | Veggies eaten |
| Fruits | Fruits eaten |
| Grains | Grains eaten |
| Dairy | Dairy eaten |
| Rating | 1-5 quality |
| Notes | Comments |

**Written by**: `logMeal()` function

**11. Meal Planner**
| Column | Purpose |
|--------|---------|
| Day | Day of week |
| Breakfast | Planned breakfast |
| Lunch | Planned lunch |
| Dinner | Planned dinner |
| Snacks | Planned snacks |
| Notes | Prep notes |

**12. Health Metrics**
| Column | Purpose |
|--------|---------|
| Date | Measurement date |
| Weight | Current weight |
| Height | Current height |
| BMI | Calculated BMI |
| Energy Level | 1-5 energy |
| Mood | General mood |
| Notes | Health notes |

**13. Sleep Tracker**
| Column | Purpose |
|--------|---------|
| Date | Night of |
| Bedtime | When went to bed |
| Wake Time | When woke up |
| Total Hours | Sleep duration |
| Quality | 1-5 sleep quality |
| Night Wakings | Number of wake-ups |
| Nap Time | If napped, when |
| Nap Duration | Nap length |
| Notes | Sleep notes |

**Written by**: `logSleep()` function

**14. Mood Tracker**
| Column | Purpose |
|--------|---------|
| Timestamp | When logged |
| Mood | Mood label |
| Intensity | 1-10 intensity |
| Trigger | What caused it |
| Coping Strategy | What was used |
| Outcome | Did it help? |
| Notes | Details |

**15. Hydration Tracker**
| Column | Purpose |
|--------|---------|
| Date | Day |
| Total Oz | Ounces consumed |
| Goal Oz | Target (default 40) |
| Met Goal | Yes/No |

**Written by**: `logHydration()` function

---

### EMOTION ENGINE (3 Sheets)

**16. Emotional Log**
| Column | Purpose |
|--------|---------|
| Timestamp | When logged |
| Valence | -1.0 to +1.0 |
| Arousal | 0.0 to 1.0 |
| Confidence | 0.0 to 1.0 |
| Persistence | 0.0 to 1.0 |
| Context | Where/situation |
| State | Calculated state |
| Notes | Context notes |
| Trigger | What caused this |

**Written by**: `logEmotion()` function

**17. Emotion Vectors**
| Column | Purpose |
|--------|---------|
| State Name | distressed, peak, etc. |
| Valence Range | What valence triggers this |
| Arousal Range | What arousal triggers this |
| Confidence Range | What confidence triggers this |
| Persistence Range | What persistence triggers this |
| LED Color | What color lights show |
| TTS Message | What to say |

**Reference table for automation rules**

**18. Emotion Triggers**
| Column | Purpose |
|--------|---------|
| Trigger | What event/situation |
| Typical State | What emotion usually follows |
| Coping Strategies | What helps |
| Notes | Patterns observed |

---

### FAMILY ECOSYSTEM (7 Sheets)

**19. Mom's Schedule**
| Column | Purpose |
|--------|---------|
| Day | Day of week |
| Custody | Yes/No |
| Routine | Mom's routine |
| Special Activities | Mom-specific activities |
| Notes | Coordination notes |

**20. Dad's Schedule**
| Column | Purpose |
|--------|---------|
| Day | Day of week |
| Custody | Yes/No |
| Routine | Dad's routine |
| Special Activities | Dad-specific activities |
| Notes | Coordination notes |

**21. Co-Parenting Log**
| Column | Purpose |
|--------|---------|
| Date | When |
| Type | Call/Text/Email/In-person |
| Topic | What discussed |
| Outcome | Resolution |
| Follow-up | Next steps |
| Notes | Details |

**22. Household Comparison**
| Column | Purpose |
|--------|---------|
| Category | Area of comparison |
| Mom House | Mom's approach |
| Dad House | Dad's approach |
| Notes | Consistency notes |

**For ensuring consistency between homes**

**23. Transition Helper**
| Column | Purpose |
|--------|---------|
| Transition Type | Mom→Dad or Dad→Mom |
| Checklist Item | What to remember |
| Completed | Done? |
| Notes | Special instructions |

**24. Therapy Progress**
| Column | Purpose |
|--------|---------|
| Goal | Therapy goal |
| Scheduled Date | Next session |
| Time | Session time |
| Therapist | Who |
| Focus | Session focus |
| Progress | Notes on progress |
| Notes | Details |

**25. Developmental Milestones**
| Column | Purpose |
|--------|---------|
| Milestone | What milestone |
| Category | Physical/Cognitive/Social/etc. |
| Age Range | Expected age |
| Target Date | When aiming for |
| Achieved Date | When achieved |
| Notes | Progress notes |

---

### ENVIRONMENT (3 Sheets)

**26. Home Environment**
| Column | Purpose |
|--------|---------|
| Area | Room/space |
| Item | Specific item |
| Status | Condition |
| Sensory Friendly | Autism-friendly rating |
| Notes | Modifications needed |

**27. Safety Checklist**
| Column | Purpose |
|--------|---------|
| Area | Room/space |
| Safety Item | What to check |
| Checked | Done? |
| Date | When checked |
| Notes | Issues found |

**28. Skills Progression**
| Column | Purpose |
|--------|---------|
| Skill | Specific skill |
| Category | Skill category |
| Current Level | Where now |
| Target Level | Where aiming |
| Practice Count | Times practiced |
| Last Practice | When |
| Notes | Progress notes |

---

### FINANCIAL (2 Sheets)

**29. Expense Tracker**
| Column | Purpose |
|--------|---------|
| Date | When |
| Category | Expense type |
| Description | What |
| Amount | How much |
| Paid By | Mom/Dad |
| Notes | Details |

**30. Savings Goals**
| Column | Purpose |
|--------|---------|
| Goal | What saving for |
| Target Amount | How much needed |
| Current Amount | How much saved |
| Target Date | When want it |
| Progress % | Percentage done |
| Notes | Strategy |

---

### RESOURCES (1 Sheet)

**31. Resource Library**
| Column | Purpose |
|--------|---------|
| Title | Resource name |
| Type | Book/App/Video/Website |
| Category | Which learning category |
| URL | Link if applicable |
| Notes | Review/usage notes |
| Date Added | When found |

---

### ACADEMIC (1 Sheet)

**32. Academic Log**
| Column | Purpose |
|--------|---------|
| Date | When |
| Subject | What subject |
| Activity | What was done |
| Duration | How long |
| Progress | Assessment |
| Notes | Details |

---

### XP & GOLD (2 Sheets)

**33. XP Ledger**
| Column | Purpose |
|--------|---------|
| Timestamp | When |
| Type | quest_complete/bonus/etc. |
| Description | What earned it |
| XP | Amount |
| Emotion Data | JSON of emotion at time |

**Written by**: `logQuestCompletion()` function

**34. Gold Tracker**
| Column | Purpose |
|--------|---------|
| Timestamp | When |
| Type | quest_complete/milestone/etc. |
| Description | What earned it |
| Gold | Amount |
| Running Total | Cumulative balance |

**Written by**: `logQuestCompletion()` and `checkMilestones()` functions

---

## THE AUTOMATION PLATFORM

### n8n (PRIMARY - Free, Unlimited, Self-Hosted)

**ZAPIER IS REMOVED FROM THIS ECOSYSTEM.**

n8n workflows at `~/repos/phoenix-forge-ecosystem/n8n-workflows/`:

**1. 01-sales-aggregator.json**
- Trigger: Gumroad/Etsy sale webhook
- Actions: Log to sheets, notify, update CRM

**2. 02-product-sync.json**
- Trigger: New product in pipeline
- Actions: Create listings across platforms

**3. 03-ezra-quest.json**
- Trigger: Quest completion webhook
- Actions: Log to sheets → Trigger HA celebration → Notify parent
- **NEEDS**: Spreadsheet ID after WiFi deployment

**4. 04-daily-analytics.json**
- Trigger: 8 PM daily
- Actions: Generate report, send summary

---

## THE PHYSICAL LAYER

### WII INTEGRATION
**Hardware**: Wiimote, Nunchuk, Balance Board, Sensor Bar
**Connection**: Bluetooth to laptop/Pi via cwiid/xwiimote
**Use Cases**:
- Jumping jack counting (accelerometer)
- Yoga pose verification (balance board)
- Exercise form guidance
- Wii Sports-style activities

**Status**: Design doc exists (`Wii_Integration/sensor_bar_physical_activity.md`), Python implementation NOT YET BUILT.

### WEBCAM/OPENCV (Alternative to Wii)
**Tech**: OpenCV + MediaPipe pose detection
**Use Cases**:
- Jumping jack counting
- Push-up form verification
- Yoga pose matching
- Dance move tracking

**Status**: NOT YET IMPLEMENTED.

### IOT BUTTONS
**Hardware**: ESP32 + LED buttons placed around house
**Locations**: Kitchen, bedroom, living room
**Quest Types**:
- Turn off all lit buttons (timed)
- Hit 20 randomly lit buttons (speed)
- Memory pattern sequences

### MOTION SENSORS
**Purpose**: Routine enforcement
**Example**: Bathroom sensor detects if Ezra actually brushed teeth
**Escalation**: If no motion 1 minute after quest announced → warning

### SMART HOME LOCKOUT (Future)
**Trigger**: Ignored routine quest
**Response**:
1. All electronics shut off
2. LED strips pulse RED
3. Warning sound
4. Final announcement
5. Lock until 5 AM or parent override

**Parent Override**: Code "42 japan" on parent phone

---

## THE VOICE LAYER

### DAD VOICE RECORDINGS
Location: `/storage/emulated/0/Ecosystem/Recordings/`
- The realm awaits (wake up)
- Morning adventures (morning routine)
- Gingivitis stirs (brush teeth)
- Arm yourself with enchanted paste (brush teeth)
- Brush with honor (brush teeth)
- Cleansing fight (brush teeth PM)
- Stretch those limbs (exercise)
- Move with purpose (physical)
- Night falls (evening)
- Time for bed (bedtime)

**Philosophy**: Dad's voice for important moments, not just AI.

### PIPER TTS (Text to Speech)
- Local, fast, free
- Multiple voices available
- Used for dynamic announcements

### NPC VOICES (Dragon, Fairy, Wizard, etc.)
- Ignavarr the Dragon (main guide)
- Lexia the Fairy (reading quests)
- Numerius the Wizard (math quests)
- Titan the Champion (physical quests)
- Sage the Elder (emotional quests)

---

## THE GAME LAYER

### GODOT 3D GAME
Location: `1_EzrasQuest/EzrasQuest3D-Godot/`

**Style**: Animal Crossing aesthetic (NOT Minecraft voxels)

**Structure**:
- Hub world with NPC buildings (one per category)
- Ezra avatar walks around
- Click NPC → Opens quest interface
- Day/night cycle synced to real time
- Weather effects

**Key Scripts**:
- `QuestManager.gd` - Quest loading, daily generation, completion
- `GameManager.gd` - XP, leveling, gold, game state
- `EmotionGreeter.gd` - Emotion-based greetings
- `HAConnector.gd` - Home Assistant integration
- `SaveManager.gd` - Auto-save, backup system

**Easter Eggs** (Hidden throughout):
- Sonic ring sounds for bonus gold
- Mario secret coin blocks
- Pokemon companion evolution
- Dragon Ball Z "Over 9000!" on big XP
- Numberblocks math NPC transformations
- Undertale mercy option

### REACT DASHBOARD
Location: `1_EzrasQuest/ezras-quest-3d/`

**Purpose**: Parent dashboard, quest management, analytics

---

## THE DAILY/WEEKLY/MONTHLY RHYTHM

### DAILY (6 AM)
1. Chaos Orb calculates modifier
2. `dailyAutoUpdate()` runs
3. Check custody schedule
4. Check therapy sessions
5. Generate daily quests (4 morning + 4 evening + 18-25 daily)
6. Send morning summary to parent

### DAILY (8 PM)
1. Daily summary generated
2. Pass/fail calculated
3. 80%+ = Pass
4. 95%+ = Top Tier (Ezra's choice reward)
5. Below 80% = Redemption activity with Dad

### WEEKLY (Sunday 8 PM)
1. `weeklyReport()` runs
2. `getWeeklyAnalysis()` calculates:
   - Total quests, XP, gold
   - Category breakdown
   - Strengths (top 3 categories)
   - Gaps (bottom 3 categories)
   - Emotion trends
   - Recommendations
3. Email sent to parent

### MONTHLY
1. `getMonthlyAnalysis()` calculates:
   - Weekly breakdown comparison
   - Trend (improving/declining/stable)
   - Neglected categories (<5% of quests)
   - Long-term patterns

---

## THE REDEMPTION PHILOSOPHY

When Ezra is below 80% for the day:

**THIS IS NOT PUNISHMENT.**

Redemption activities are FATHER-SON BONDING:
- Wheelbarrow handstands for 20 seconds
- Physical activity together
- Fun challenge, not shame

**Message**: "Where can we grow?" NOT "You failed."

**Goal**: End day positive, focused on growth.

---

## BASE SYSTEM VS BRANCHES

### THE BASE SYSTEM (Required)
- Quest definitions (CSV or Google Sheets)
- Daily quest generation logic
- XP/Gold tracking
- Basic logging

**This alone can run with just a spreadsheet and manual tracking.**

### THE BRANCHES (All Optional)
| Branch | What It Adds | Can Be Removed? |
|--------|--------------|-----------------|
| Godot Game | 3D world, NPCs, visual quest | Yes - use React or manual |
| React Dashboard | Web interface, analytics | Yes - use Sheets directly |
| Home Assistant | LED, TTS, automations | Yes - skip celebrations |
| n8n Workflows | Automated sync, webhooks | Yes - manual entry |
| Wii Integration | Motion tracking for physical | Yes - manual verification |
| Webcam Tracking | Pose detection | Yes - manual verification |
| Emotion Engine | 4D emotion + responses | Yes - basic mood logging |
| Voice/TTS | Audio announcements | Yes - silent mode |

### FOR ANOTHER CHILD
A different child might have:
- Different categories emphasized
- Different difficulty baseline
- Different emotion triggers
- Different reward preferences
- Different custody situation
- Different hardware available

**The system adapts. The base stays. The branches change.**

---

## FILE LOCATIONS REFERENCE

```
~/repos/phoenix-forge-ecosystem/
├── 1_EzrasQuest/
│   ├── apps-script/
│   │   └── MASTER_EZRA_ECOSYSTEM.gs    # 1,508 lines, all Apps Script
│   ├── data/
│   │   └── 600_master_quests_20_categories.csv
│   ├── EzrasQuest3D-Godot/             # Godot 4.3 game
│   ├── ezras-quest-3d/                 # React dashboard
│   ├── Wii_Integration/
│   │   └── sensor_bar_physical_activity.md
│   └── QUEST_CATEGORY_MASTER.md        # 20 categories defined
├── 9_Documentation/
│   ├── emotion_engine_rules.yaml       # 20 HA automations
│   └── PHOENIX_MASTER_VISION.md
├── n8n-workflows/
│   ├── 01-sales-aggregator.json
│   ├── 02-product-sync.json
│   ├── 03-ezra-quest.json
│   └── 04-daily-analytics.json
├── N8N_AUTOMATIONS.md
├── CLAUDE.md                           # Auto-loads for Claude
└── EZRA_QUEST_ARCHITECTURE.md          # THIS FILE

~/phoenix-sync/.phoenix-state/
├── CORE/
│   ├── EZRA_QUEST_STATUS.md            # Current status
│   ├── WHO_JOSHUA_IS.md
│   └── KEY_SYSTEMS.md
├── CHECKPOINT_2025-12-28.md
└── PHOENIX_MASTER_TODO.json            # 98 tasks tracked

~/WIFI_SURVIVAL_GUIDE.md                # 30-min WiFi deployment guide
```

---

## WHAT'S BUILT VS WHAT'S PLANNED

### FULLY BUILT
- 20 quest categories with codes
- 600+ quests in CSV
- Apps Script with all functions (1,508 lines)
- 34 Google Sheet definitions with headers
- Godot game structure (scenes, scripts)
- React dashboard structure
- Emotion engine rules (20 automations)
- n8n workflow JSONs
- Daily/weekly/monthly analysis algorithms
- XP/Gold economy with caps and milestones
- Chaos Orb modifier system

### NEEDS WIFI DEPLOYMENT
- Google Sheets actual deployment
- Spreadsheet ID capture
- Config file updates

### NOT YET IMPLEMENTED
- Wii motion tracking Python code
- Webcam/MediaPipe pose detection
- Physical exercise verification
- Smart home lockout system
- IoT button race course

---

## THIS IS THE TRUTH

Any Claude session reading this now understands:

1. **What Ezra's Quest IS** - A modular, expandable, deeply personal educational RPG
2. **How it's structured** - 7 layers, each independent but connected
3. **What the 20 categories are** - Comprehensive child development coverage
4. **How quests work** - Daily generation, XP/Gold, prerequisites, difficulty scaling
5. **How emotions work** - 4D vectors, states, automated responses
6. **What all 34 sheets contain** - Every column, every purpose
7. **What's built vs planned** - No reinventing the wheel
8. **The philosophy** - Failure = growth, Dad's voice matters, infinite expansion

**Nothing falls through the cracks. Nothing gets forgotten. Nothing gets rebuilt.**

This document is the source of truth for Ezra's Quest.

---

*Last Updated: December 28, 2025*
*Author: Joshua (DragonBornJedi) + Claude*
*For: Ezra, age 6, the greatest quest of all*
