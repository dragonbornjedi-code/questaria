# WIFI SURVIVAL GUIDE - 30 MINUTE SPRINT
## Ezra Quest Google Sheets Ecosystem Setup

**Created:** December 28, 2025
**Purpose:** Execute this when you have 30 min of WiFi (McDonald's, library, etc.)

---

## DECISION: ZAPIER = REMOVED

n8n is self-hosted, unlimited, FREE. Zapier adds risk of:
- Accidental charges
- Limited tasks breaking mid-month
- Dependency on external service

**USE ONLY n8n** - workflows already exist at `~/repos/phoenix-forge-ecosystem/n8n-workflows/`

---

## PRE-WIFI PREP (Do at home BEFORE leaving)

### [ ] 1. Copy Apps Script to clipboard
```bash
cat ~/repos/phoenix-forge-ecosystem/1_EzrasQuest/apps-script/MASTER_EZRA_ECOSYSTEM.gs | termux-clipboard-set
```
Or open and copy manually - it's 1,180 lines.

### [ ] 2. Have these URLs ready (bookmark on phone)
- Google Sheets: https://sheets.google.com
- Apps Script: https://script.google.com
- Google Cloud Console: https://console.cloud.google.com (optional)

### [ ] 3. Know your sheet structure (32 sheets total):

**Quest System (9):** Categories, Subcategories, Quest Library, Quest Log, Progress Tracker, Weekly Schedule, Bank Sync, Milestone Rewards, Friday Night Special

**Health (6):** Nutrition Log, Meal Planner, Health Metrics, Sleep Tracker, Mood Tracker, Hydration Tracker

**Emotion (3):** Emotional Log, Emotion Vectors, Emotion Triggers

**Family (7):** Mom's Schedule, Dad's Schedule, Co-Parenting Log, Household Comparison, Transition Helper, Therapy Progress, Developmental Milestones

**Environment (3):** Home Environment, Safety Checklist, Skills Progression

**Financial (2):** Expense Tracker, Savings Goals

**XP/Gold (2):** XP Ledger, Gold Tracker

---

## WIFI SPRINT - 30 MINUTES

### MINUTE 0-5: Create Fresh Google Sheet

1. [ ] Go to https://sheets.google.com
2. [ ] Click **+ Blank** (new spreadsheet)
3. [ ] Name it: **Phoenix Forge Ecosystem v5**
4. [ ] **CRITICAL:** Copy the Spreadsheet ID from URL:
   ```
   https://docs.google.com/spreadsheets/d/[THIS_IS_THE_ID]/edit
   ```
5. [ ] Write down or screenshot the ID: `________________________`

### MINUTE 5-15: Deploy Apps Script

1. [ ] In your new sheet, go to **Extensions → Apps Script**
2. [ ] Delete any default code (Code.gs)
3. [ ] Paste the MASTER_EZRA_ECOSYSTEM.gs content
4. [ ] **CRITICAL:** Update line 22 with your NEW spreadsheet ID:
   ```javascript
   SPREADSHEET_ID: 'YOUR_NEW_ID_HERE',
   ```
5. [ ] Click **Save** (Ctrl+S)
6. [ ] Click **Run** → Select `initializeAllSheets`
7. [ ] **Authorize** when prompted (click through warnings)
8. [ ] Wait for "Execution completed" message

### MINUTE 15-20: Verify Sheets Created

1. [ ] Go back to your spreadsheet tab
2. [ ] Refresh the page
3. [ ] You should see 25+ sheet tabs at bottom
4. [ ] Spot check a few have headers

### MINUTE 20-25: Set Up Triggers

1. [ ] Back in Apps Script, click **Triggers** (clock icon, left sidebar)
2. [ ] Click **+ Add Trigger**
3. [ ] Set up daily trigger:
   - Function: `dailyAutoUpdate`
   - Event source: Time-driven
   - Type: Day timer
   - Time: 6 AM
4. [ ] Click **Save**
5. [ ] Add another for `weeklyReport` (weekly, Sunday 8 PM)

### MINUTE 25-30: Capture Critical IDs

**Screenshot or write down ALL of these:**

1. [ ] Spreadsheet ID: `________________________`
2. [ ] Apps Script Project URL: `________________________`
3. [ ] Deployed webhook URL (if you deploy as web app): `________________________`

**Optional if time permits:**
- Deploy as Web App: Deploy → New deployment → Web app → Execute as Me → Anyone

---

## POST-WIFI (Back home, offline)

### [ ] Update local config files

Edit `~/repos/phoenix-forge-ecosystem/1_EzrasQuest/apps-script/MASTER_EZRA_ECOSYSTEM.gs`:
```javascript
SPREADSHEET_ID: 'YOUR_NEW_ID_FROM_SPRINT',
```

### [ ] Update .env if needed
```bash
echo "PHOENIX_SPREADSHEET_ID=YOUR_NEW_ID" >> ~/.env
```

### [ ] Update n8n workflows
The n8n workflows reference Google Sheets - update the spreadsheet ID in:
- `~/repos/phoenix-forge-ecosystem/n8n-workflows/03-ezra-quest.json`

### [ ] Sync changes
```bash
cd ~/repos/phoenix-forge-ecosystem && git add -A && git commit -m "Update spreadsheet ID" && git push
```

---

## IF APPS SCRIPT FAILS

### Common errors:

**"Authorization required"**
- Click through all the warnings
- "Advanced" → "Go to Phoenix Forge (unsafe)" → Allow

**"Exceeded maximum execution time"**
- The initializeAllSheets function creates 25+ sheets
- If it times out, run it again - it will skip already-created sheets

**"Cannot find function"**
- Make sure you copied ALL the code (1,180 lines)
- Check for copy/paste errors

---

## SHEET COLUMN HEADERS (Manual backup)

If Apps Script totally fails, manually create these sheets with these columns:

### Quest Log
| Timestamp | QuestID | Category | XP | Gold | Duration | Pass | Notes |

### Emotional Log
| Timestamp | Emotion | Valence | Arousal | Confidence | Persistence | Context | Trigger |

### Nutrition Log
| Timestamp | Meal | Foods | Calories | Protein | Veggies | Photo_URL | Notes |

### Daily Summary
| Date | Quests_Done | Total_XP | Total_Gold | Pass_Rate | Avg_Emotion | Notes |

### Progress Tracker
| Category | Current_Level | Total_XP | Quests_Done | Last_Quest | Mastery_Pct |

---

## CRITICAL REMINDERS

1. **NO ZAPIER** - Use n8n only
2. **Save the spreadsheet ID** - You need it everywhere
3. **Authorize fully** - Click through all Google warnings
4. **Test before leaving WiFi** - Make sure sheets are created

---

## EMERGENCY: Manual Sheet Creation

If you have MORE time or Apps Script doesn't work, manually create these essential sheets first:

1. **Quest Log** - Track completions
2. **Emotional Log** - Emotion tracking
3. **Daily Summary** - Daily rollup
4. **Progress Tracker** - Category progress

The other 28 sheets can wait - these 4 are the core data logging sheets.

---

## WHAT THIS ENABLES (Once deployed)

- Daily quest tracking logged to sheets
- Emotion changes logged with 4D vectors
- Weekly/monthly analysis possible
- n8n workflows can read/write to sheets
- Home Assistant can send data via webhooks
- Algorithm analysis can run on the data

**The Google Sheets are the FOUNDATION. Everything else builds on top.**

---

*Print this or have it ready on your phone before going to WiFi.*
