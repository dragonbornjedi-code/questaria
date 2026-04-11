# Questaria — Gemini Context File
# Read this before every session

## What Questaria Is
Neurodivergent-first educational quest system built in Godot 4.5.
Bridges real-world learning with game rewards.
Connects to Victoria (AI), Amber (RAG), and HA Green (smart home).
Offline mode uses scripted fallbacks. Online mode uses dynamic AI.

## Sacred — NEVER MODIFY
1. SAGE neurodivergent framework
2. Ignivar character and all phrases
3. XP tier system (Apprentice→Bronze→Silver→Gold→Platinum→Diamond)
4. Branched hardware logic (keyboard→Wii→PS5→smart home→3D printer)
5. quest-auditor model
6. sage-quest-designer model
7. DosingTracker (NMT research basis — Dr. Bruce Perry)
8. FeedbackTracker

## Rebrand Rules
- ezras-quest → questaria
- Olivia → Victoria
- olivia-brain → victoria-api
- localhost:3030 → 127.0.0.1:3001
- Life of Josh → does not exist

## Safety Language — ABSOLUTE
BANNED: failed, wrong, incorrect, try harder, hurry up, time pressure
REQUIRED: growth framing, effort praise, choice, regulation support

## API Endpoints (questaria-backend on Crucible)
NPC responses:  POST http://127.0.0.1:3001/api/questaria/npc-response
Quest list:     GET  http://127.0.0.1:3001/api/questaria/quests
Work log:       POST http://127.0.0.1:3001/api/ai-work/log
Fallback: res://data/npc_fallback_responses.json (always available)

## Smart Home Bridges (HA Green)
- Piper TTS:      Port 5002 (Voice Pipeline)
- Whisper STT:    Port 10300 (Voice Pipeline)
- MQTT Broker:    Port 1883 (Event Bridge)
- Sigil Sky Grid: LED Effects only (Visual Bridge - Quest events → Govee/LEDs)
- Node-RED:       Port 1880 (Automation Orchestration)

## Writable Paths
/var/lib/phoenix-ai/workspace/questaria
/var/log/phoenix-ai

## Readonly Paths
/home/joshuar/phoenix-forge-ops (constitution + registry)

## Engineering Rules
- 4 second NPC timeout → always fallback, never spinner
- Null checks on all external data
- Godot 4 signal syntax only (not Godot 3)
- Build order: Schema → Data → Loaders → Logic → UI → World

## Before Any Change Output
CHANGED: filename
REASON: why
BACKUP: where old version is
NEXT: suggested next step
