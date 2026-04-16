# Automation Setup Guide

## Overview

This project uses **GitHub Actions** and **n8n** to automatically generate game content even when you're offline. The automation runs in the cloud and pushes new content to the repository.

## What Gets Auto-Generated

| Content Type | Frequency | Source |
|-------------|-----------|--------|
| New Quests | Every 30 min (72x/day via GitHub) | `quest_expander.py` |
| Building Scenes | Every 30 min | `building_scaffolder.py` |
| NPC Dialogues | Every 30 min (48x/day via n8n) | `dialogue_generator.py` + AI |
| Validation Reports | On push | GitHub Actions |

**Total: 120 content generation runs per day (24/7 continuous building)**

## GitHub Secrets Required

Add these secrets to your repository (Settings → Secrets → Actions):

```
GROQ_API_KEY        - Your Groq API key (free tier)
GEMINI_API_KEY      - Your Gemini API key (free tier)
PHOENIX_SHEET_ID    - Google Sheets ID for data sync
GOOGLE_CREDENTIALS  - Google service account JSON
```

## Workflows

### 1. `auto-content-generation.yml`
- **Schedule**: Every hour at :00, :15, and :30 (72 runs/day)
- **Jobs**:
  - Generate new quests (5 per category)
  - Generate building scenes
  - Generate AI dialogues
  - Push all changes

### 2. `validate-content.yml`
- **Trigger**: On push to data/scripts/scenes
- **Jobs**:
  - Validate CSV quest data
  - Validate JSON quest files
  - Check GDScript syntax
  - Generate content report

### 3. `on-content-generated.yml`
- **Trigger**: Repository dispatch from n8n
- **Jobs**:
  - Sync content from Google Sheets
  - Run local generators
  - Commit changes

## n8n Workflow

The `06-auto-game-content.json` workflow runs on Crucible every 30 minutes (48x/day):

1. Uses Groq API to generate quest ideas
2. Saves to Google Sheets
3. Triggers GitHub Action
4. Generates celebration messages
5. Saves dialogues to Google Drive
6. Notifies Home Assistant

### n8n Environment Variables

Set these in your n8n instance:

```
GITHUB_REPO        = dragonbornjedi-code/phoenix-forge-ecosystem
PHOENIX_SHEET_ID   = (your sheet ID)
GOOGLE_DRIVE_FOLDER = (your folder ID)
HA_URL             = http://homeassistant.local:8123
```

### n8n Credentials Required

1. **Groq API** (HTTP Header Auth)
   - Name: `Authorization`
   - Value: `Bearer YOUR_GROQ_KEY`

2. **GitHub Token** (HTTP Header Auth)
   - Name: `Authorization`
   - Value: `token YOUR_GITHUB_TOKEN`

3. **Google Sheets OAuth2**
4. **Google Drive OAuth2**

## Manual Trigger

To manually trigger content generation:

```bash
# Via GitHub CLI
gh workflow run auto-content-generation.yml

# Or via API
curl -X POST \
  -H "Authorization: token YOUR_TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/repos/OWNER/REPO/dispatches \
  -d '{"event_type":"content-generated"}'
```

## Local Testing

Run generators locally:

```bash
cd 1_EzrasQuest/EzrasQuest3D-Godot

# Generate quests
python tools/generators/quest_expander.py

# Generate buildings
python tools/generators/building_scaffolder.py

# Generate dialogues (requires API keys)
GROQ_API_KEY=xxx python tools/generators/dialogue_generator.py
```

## Content Output

### Generated Files

```
data/
├── generated_quests.csv       # New quests (appended)
├── quests/                    # Individual quest JSONs
│   ├── l100.json
│   ├── m101.json
│   └── ...
└── dialogues/                 # NPC dialogue JSONs
    ├── l001_dialogue.json
    └── ...

scenes/buildings/              # Building scenes
├── LiteracyTower.tscn
├── MathTemple.tscn
└── ...

scripts/npc/generated/         # NPC scripts
├── ignavarr_npc.gd
├── numerius_npc.gd
└── ...
```

## Monitoring

Check workflow runs:
- GitHub: Actions tab → View runs
- n8n: Executions → View history

## Troubleshooting

### Workflow not running?
1. Check Actions are enabled in repo settings
2. Verify secrets are set correctly
3. Check workflow file syntax

### No content generated?
1. Check API keys are valid
2. Review workflow logs
3. Ensure CSV files exist

### Commits not appearing?
1. Check GitHub token permissions
2. Verify branch protection rules
3. Review push step logs
