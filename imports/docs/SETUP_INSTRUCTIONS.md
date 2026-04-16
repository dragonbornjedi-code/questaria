# Phoenix Forge Apps Scripts - Setup Instructions

## Files Created

1. **QuestTrackerScript.gs** - Basic quest tracking with 600+ quest support
2. **PhoenixForge25SheetEcosystem.gs** - FULL 25-sheet ecosystem with:
   - Sleep Tracker
   - Nutrition Log (photo AI)
   - Hydration Tracker
   - Emotion Log (valence/arousal vectors)
   - Emotional Regulation tracking
   - Parenting Log (dad's observations)
   - Behavior Patterns
   - Moon Phases (Chaos Orb modifier)
   - Weather Data
   - Predictive Analysis
   - And 15 more sheets!

## How to Install

### Step 1: Open Google Sheets
1. Go to https://sheets.google.com
2. Create a new spreadsheet or open existing Quest Tracker
3. Name it: "Phoenix Forge - Ezra's Quest Master"

### Step 2: Open Apps Script
1. Click **Extensions** > **Apps Script**
2. Delete any existing code in Code.gs
3. Paste the ENTIRE contents of **PhoenixForge25SheetEcosystem.gs**
4. Save (Ctrl+S)

### Step 3: Initialize the Ecosystem
1. In Apps Script, select function: **initializeEcosystem**
2. Click **Run**
3. Grant permissions when prompted
4. This creates all 25 sheets with proper headers!

### Step 4: Set Up Triggers
1. Select function: **setupAllTriggers**
2. Click **Run**
3. This sets up:
   - Daily moon phase logging at midnight
   - Morning Chaos Orb at 6 AM
   - Evening daily score at 8 PM
   - Weekly predictions on Sunday

### Step 5: Configure Your IDs
Edit the **PHOENIX_CONFIG** section at the top:

```javascript
PHOENIX_CONFIG = {
  N8N_WEBHOOK: 'http://100.71.190.76:5678/webhook/phoenix',
  HA_URL: 'http://100.71.190.76:8123',
  HA_TOKEN: 'YOUR_LONG_LIVED_TOKEN_HERE',
  REPORT_EMAIL: 'dragonbornjedi@gmail.com'
};
```

## Google Service Account Credentials

To enable Python sync (sheets_quest_sync.py), you need a service account:

### Create Service Account:
1. Go to https://console.cloud.google.com
2. Create new project or select existing
3. Enable Google Sheets API
4. Go to IAM & Admin > Service Accounts
5. Create Service Account
6. Download JSON key as **credentials.json**
7. Share your Google Sheets with the service account email

### Your credentials.json should look like:
```json
{
  "type": "service_account",
  "project_id": "your-project-id",
  "private_key_id": "...",
  "private_key": "-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n",
  "client_email": "phoenix-forge@your-project.iam.gserviceaccount.com",
  "client_id": "...",
  "auth_uri": "https://accounts.google.com/o/oauth2/auth",
  "token_uri": "https://oauth2.googleapis.com/token",
  "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
  "client_x509_cert_url": "..."
}
```

Save this file to:
- Crucible: ~/.llama_memory/credentials.json
- Dragonsnest: ~/phoenix/credentials.json

## Sheet IDs (Already Configured)

- Orchestrator: 1C2c_VtkO2WNgg7fMZg2TDBLbi1kTWzH4V7KpDmuWA_Q
- Quest Tracker: 1_YXIhCDoDxawWxmuxFDhSW2kfdbzT_QxMslHVgZV2Aw
- AI Archive: 1ykoMkIH9HCUVVgiy8-0bBGiifELmEcy4_h6RQF_P65I
- Quest Library (600+): 1p84ZHIKuQz_N_6vC9OUd8bYsVOgUv8wi1y0vw_hh--o

## Syncthing Setup

### On Phone (Termux):
```bash
pkg install syncthing
syncthing
# Access web UI at http://localhost:8384
```

### On Crucible:
```bash
sudo apt install syncthing
systemctl --user enable syncthing
systemctl --user start syncthing
# Access web UI at http://localhost:8384
```

### Connect Devices:
1. Open Syncthing on both devices
2. Add Remote Device using Device ID from each other
3. Add Shared Folder: ~/phoenix-sync
4. Set folder type to "Send & Receive"

## Tailscale SSH Fix

Your phone might not show SSH because it's not enabled. On phone:
```bash
# This doesn't apply to Termux - use regular SSH
# Tailscale SSH is for full Linux systems
```

For phone → Crucible, you need to either:
1. Visit the Tailscale auth URL when SSH asks
2. Or disable Tailscale SSH on Crucible and use regular SSH

---

Created: December 20, 2025
Phoenix Forge Ecosystem v5.0
