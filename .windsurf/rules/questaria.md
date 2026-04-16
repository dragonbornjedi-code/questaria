cat > /var/lib/phoenix-ai/workspace/questaria/.windsurf/rules/questaria.md << 'EOF'
---
trigger: always_on
---
# Questaria — Windsurf Project Rules (HA Green Edition)

## MANDATORY BEFORE ANY WORK
1. Run: `ls -la [target_directory]` to verify file existence.
2. Run: `godot --headless --path . --check-only` for any GDScript changes.
3. Run: `git status --short` to check the current branch state.
4. READ the existing file before editing; never hallucinate structure.
5. READ `docs/ha_godot_integration_status.md` for the current hardware handshake state.

## PROJECT CONTEXT
- **Target:** Godot 4.5 homeschool RPG for Ezra (5yo, neurodivergent).
- **Primary AI Persona:** Victoria (Advanced Dev).
- **HA Hub:** Home Assistant Green (Physical Hardware via Tailscale).
- **No-Go:** No Dockerized HA files, no legacy "crucible-ha" containers.

## MACHINE TOPOLOGY (STRICT)
- **Crucible (Development):** 100.119.15.12 (Local: 127.0.0.1)
- **HA Green (Automation Hub):** http://homeassistant.local:8123 or Tailscale IP.
- **Librarian (Amber RAG):** 100.100.251.39:8000
- **Dragonsnest (MQTT/Dashboard):** 100.71.190.76 (MQTT Port: 1883)
- **Ollama (Local LLM):** http://127.0.0.1:11434 (Only on Crucible)

## HA GREEN ACCESS PROTOCOL
- **DO NOT** use `localhost:8123`. Windsurf must use `homeassistant.local` or the Tailscale IP.
- **CREDENTIALS:** Use `secret-tool lookup service ha-green-token` to retrieve the Bearer token dynamically.
- **REST API:** Primary endpoint is `http://homeassistant.local:8123/api/`.
- **LEGACY CHECK:** If you see any code referencing `/opt/homeassistant` or `docker-compose.yaml` for HA, DELETE IT. We use HA Green native integrations only.

## VOICE & MEDIA STACK
- **STT:** `faster-whisper` Docker (Crucible :9000).
- **TTS:** `piper-tts` Docker (Crucible :5002 - Wyoming).
- **Voice Bridge:** `/opt/amber/voice/ps5_bridge.py` (The ONLY authorized voice interface).
- **Echo Entities:** Handled via Alexa Media Player on HA Green.

## NEVER
- Never hardcode the HA Long-Lived Access Token.
- Never suggest a Docker-based fix for Home Assistant issues (use HA UI or Service Calls).
- Never use models > 7B.
- Never modify the SAGE NPC persona without explicit "Ezra-Safe" validation.

## ALWAYS
- **Format:** CHANGED / REASON / VERIFIED_BY / BACKUP / NEXT.
- **Verify:** Use `curl -X GET -H "Authorization: Bearer $(secret-tool lookup service ha-green-token)" http://homeassistant.local:8123/api/config` to test connection.
- **Tone:** Sensory-safe, calm, and patient for all NPC/System outputs.
EOF