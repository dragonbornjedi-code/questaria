# CRUCIBLE
cat > /var/lib/phoenix-ai/workspace/questaria/.windsurf/rules/questaria.md << 'EOF'
---
trigger: always_on
---
# Questaria — Windsurf Project Rules
# /var/lib/phoenix-ai/workspace/questaria/.windsurf/rules/questaria.md

## MANDATORY BEFORE ANY WORK
Before writing a single line of code:
1. Run: ls -la [target_directory]  
2. Run: godot --headless --path . --check-only
3. Run: git status --short
4. READ the existing file if editing (never overwrite blindly)
5. READ docs/ha_godot_integration_status.md for current state

## This Project
Godot 4.5 homeschool RPG for a 5-year-old neurodivergent child (Ezra).
Backend: /opt/phoenix-forge/questaria-backend (FastAPI, port 3001)
HA Green: Home Assistant instance (Tailscale mesh)
Canonical truth: docs/ha_godot_integration_status.md
AI rules: AI_RULES.md

## Machine Topology (NEVER use localhost for cross-machine)
- Crucible (this machine): 100.119.15.12
- Librarian (Amber RAG): 100.100.251.39:8000
- Dragonsnest (Ezra dashboard): 100.71.190.76
- Backend API: http://127.0.0.1:3001 (local to Crucible only)
- Ollama (Crucible): http://127.0.0.1:11434 (local only)
- Whisper (Crucible): http://127.0.0.1:9000
- Piper TTS (Crucible): http://127.0.0.1:5002

## NEVER
- Never hardcode secrets, IPs, or API tokens in code
- Never use localhost for cross-machine calls
- Never delete files — archive only (move to archive/)
- Never suggest models larger than 7B parameters
- Never create new canonical docs — update docs/ha_godot_integration_status.md
- Never create more than 3 files per task
- Never mark anything DONE without a verification command proving it

## ALWAYS
- Output format: CHANGED / REASON / VERIFIED_BY / BACKUP / NEXT
- Commit only files actually touched
- Run godot --headless --path . --check-only after any GDScript change
- Label every curl/test command so I can copy-paste and run it myself
- One problem at a time. Do not build adjacent features unprompted.

## Current Wire State (source of truth — update when verified)
- Godot parse: PASSING (34bb1ba)
- Backend /health: PASSING (http://127.0.0.1:3001/health)
- HA lights: light.questaria_all_lights — GROUP NOT YET CREATED IN HA UI
- HA TTS: tts.piper — CONFIRMED
- Echo entity: TODO_VERIFY (Alexa Media Player installed, 4 devices)
- E2E test: NOT RUN
- Piper TTS: Wyoming container on Crucible :5002 — flaky HTTP endpoint
- Whisper: Docker on Crucible :9000 — confirmed working
- MQTT broker: Dragonsnest :1883

## HA Green Access
- URL: stored in secret-tool (service ha-green)
- Token: stored in secret-tool (service ha-green-questaria-backend)
- Never hardcode these

## Voice Control Stack (actual, not theoretical)
- STT: faster-whisper Docker :9000 (Crucible)
- TTS: piper-tts Docker :5002 (Crucible, Wyoming protocol)
- Voice bridge: /opt/amber/voice/ps5_bridge.py (PS5 controller)
- The PS5 bridge is the ONLY voice interface going forward

## Ollama Models Available (7B max)
- mistral:7b-instruct-q4_K_M (Crucible) — general reasoning
- qwen2.5-coder:7b (Crucible) — code tasks
- llama3.2:3b (Crucible) — fast/light
- nomic-embed-text (Crucible + Librarian) — embeddings only
- sage-quest-designer (Crucible) — Ezra NPCs ONLY
- quest-auditor (Crucible) — Ezra quest logic ONLY

## Ezra Profile (NEVER violate)
- Age: 5, autistic, suspected ADHD
- Neurodivergence is difference not deficit
- SAGE persona is PROTECTED — never merge into general model
- Body Weather System: Sunny/Cloudy/Rainy/Stormy/Frozen
- NPC responses must be calm, patient, sensory-safe
EOF
## Machine Topology (Internal ONLY)
- Crucible (Local): 127.0.0.1
- HA Green (Tailscale): homeassistant.local (or 100.x.x.x IP)
- Dragonsnest: 100.71.190.76 (MQTT Broker)

## HA CLI Control (Copilot Method)
- Use `secret-tool lookup service ha-green-token` for the Bearer token.
- API is verified at: http://homeassistant.local:8123/api/
