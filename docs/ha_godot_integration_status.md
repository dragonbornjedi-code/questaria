# HA ↔ Node-RED ↔ Backend ↔ Godot Integration Status

## DONE
- Backend health endpoint is up at `http://127.0.0.1:3001/health`.
- Canonical Godot bridge is active and verified:
  - `project.godot` autoload: `PhoenixBridge="*res://scripts/autoloads/phoenix_bridge.gd"`
  - `scripts/autoloads/phoenix_bridge.gd`
- Quest/game event wiring to bridge is verified:
  - `scripts/quest/quest_runner.gd` publishes `quest_start`, `quest_complete`, `regulation_stormy`, and `movement_break`.
  - `scripts/ui/regulation_checkin.gd` publishes `regulation_change` via `PhoenixBridge`.
- HA automation files have been normalized with canonical entity IDs:
  - `light.questaria_all_lights`
  - `tts.piper`
  - `media_player.TODO_ECHO_ENTITY_ID` (placeholder)
- Secrets workflow is operational in shell using `secret-tool`.
- [DONE] Fix backend watchdog timeout loop (applied systemd drop-in with `WatchdogSec=0`).

## IN PROGRESS / NEXT
- [TODO] Resolve Backend MQTT connection timeout (Local MQTT `192.168.1.124` is reachable from shell, but backend times out).
- [TODO] Confirm and replace `media_player.TODO_ECHO_ENTITY_ID` with actual Alexa/Echo entity ID in HA.
- [PARTIAL] Persist backend runtime MQTT env in systemd unit/drop-in.
  - Drop-in created at `/etc/systemd/system/phoenix-forge-questaria-backend.service.d/mqtt-secrets.conf`.
  - Currently uses `secret-tool` with session bus environment + mDNS fallback.

## BLOCKED
- HA reachability on Tailscale IP (`100.68.65.101`) is currently failing (timed out) from this environment. Local mDNS (`homeassistant.local` / `192.168.1.124`) is used instead.

## REQUIRED TOPIC CONTRACT (DO NOT CHANGE)
- `questaria/events/quest_complete`
- `questaria/events/regulation_stormy`
- `questaria/events/movement_break_needed`
...

## CURRENT FILES TO USE
- Godot bridge: `scripts/autoloads/phoenix_bridge.gd`
- Event source: `scripts/quest/quest_runner.gd`
- Regulation UI source: `scripts/ui/regulation_checkin.gd`
- HA automations: `home-assistant/automations/questaria_*.yaml`

## VALIDATION EVIDENCE (2026-04-14)

### Event flow verification (Godot -> PhoenixBridge)
- `scripts/quest/quest_runner.gd`
  - `start()` publishes quest start: `bridge.publish_quest_start(quest_id, realm)` (line 78)
  - `start()` publishes stormy regulation when state is stormy: `bridge.publish_regulation_change("stormy")` (line 83)
  - `start()` publishes movement break for `partly_cloudy`: `bridge.publish_movement_break(suggestion)` (line 94)
  - `_show_current_step()` publishes movement break when dosing requires it: `bridge.publish_movement_break(suggestion)` (line 172)
  - `_finish_quest()` publishes quest complete: `bridge.publish_quest_complete(quest_id, xp, realm)` (line 203)
- `scripts/ui/regulation_checkin.gd`
  - `_on_option_selected(state)` publishes regulation change for all selected states: `bridge.publish_regulation_change(state)` (line 64)
- `scripts/autoloads/phoenix_bridge.gd`
  - Topic constants remain unchanged:
    - `questaria/events/quest_complete`
    - `questaria/events/quest_start`
    - `questaria/events/regulation_stormy`
    - `questaria/events/movement_break_needed`
  - `publish_regulation_change(state)` maps `state == "stormy"` to `questaria/events/regulation_stormy` and non-stormy states to `questaria/events/regulation_change`.

### Parse checks executed (exact commands + output evidence)
```bash
cd /var/lib/phoenix-ai/workspace/questaria && which godot
/usr/local/bin/godot

cd /var/lib/phoenix-ai/workspace/questaria && godot --version
4.5.stable.official.876b29033

cd /var/lib/phoenix-ai/workspace/questaria && godot --headless --path . --script res://scripts/quest/quest_runner.gd --check-only
SCRIPT ERROR: Compile Error: Identifier not found: FeedbackTracker
          at: GDScript::reload (res://scripts/quest/quest_runner.gd:71)
ERROR: Failed to load script "res://scripts/quest/quest_runner.gd" with error "Compilation failed".

cd /var/lib/phoenix-ai/workspace/questaria && godot --headless --path . --script res://scripts/ui/regulation_checkin.gd --check-only
SCRIPT ERROR: Compile Error: Identifier not found: TtsClient
          at: GDScript::reload (res://scripts/ui/regulation_checkin.gd:27)
ERROR: Failed to load script "res://scripts/ui/regulation_checkin.gd" with error "Compilation failed".

cd /var/lib/phoenix-ai/workspace/questaria && godot --headless --path . --check-only
SCRIPT ERROR: Parse Error: Class "NpcAiClient" hides an autoload singleton.
          at: GDScript::reload (res://scripts/npcs/npc_ai_client.gd:1)
ERROR: Failed to load script "res://scripts/npcs/npc_ai_client.gd" with error "Parse error".
ERROR: Failed to instantiate an autoload, script 'res://scripts/npcs/npc_ai_client.gd' does not inherit from 'Node'.
```

### Parse checks after autoload-safe script update (exact commands + output evidence)
```bash
cd /var/lib/phoenix-ai/workspace/questaria && godot --headless --path . --script res://scripts/quest/quest_runner.gd --check-only && godot --headless --path . --script res://scripts/ui/regulation_checkin.gd --check-only
Godot Engine v4.5.stable.official.876b29033 - https://godotengine.org
Godot Engine v4.5.stable.official.876b29033 - https://godotengine.org
# exit code: 0
```

## E2E REAL TEST (Godot -> Backend -> MQTT -> HA)

### 1. Backend Health Check
Verify the backend is alive and reachable:
```bash
curl -s http://127.0.0.1:3001/health
# Expected: {"status": "ok"} or similar 200 OK
```

### 2. Manual Trigger Tests (Publish to MQTT via Backend)
Run these commands to simulate Godot events reaching the backend:

**Test A: Quest Complete**
```bash
curl -X POST -H "Content-Type: application/json" -d '{"topic": "questaria/events/quest_complete", "payload": {"quest_id": "e2e_runbook_test", "xp": 100, "realm": "citadel"}}' http://127.0.0.1:3001/api/mqtt/publish
```

**Test B: Regulation Stormy**
```bash
curl -X POST -H "Content-Type: application/json" -d '{"topic": "questaria/events/regulation_stormy", "payload": {"state": "stormy"}}' http://127.0.0.1:3001/api/mqtt/publish
```

**Test C: Movement Break**
```bash
curl -X POST -H "Content-Type: application/json" -d '{"topic": "questaria/events/movement_break_needed", "payload": {"suggestion": "Stand up and stretch for 30 seconds!"}}' http://127.0.0.1:3001/api/mqtt/publish
```

### 3. Expected Behavior

| Stage | Expected Outcome |
| :--- | :--- |
| **Backend** | Returns `{"status": "published"}` for each curl command. |
| **MQTT Broker** | Receives message on `questaria/events/...` (Verify with `mosquitto_sub`). |
| **Node-RED** | Catch-all MQTT node triggers; Debug nodes show the payload routing to HA. |
| **HA (Lights)** | **Quest:** Flash Green. **Stormy:** Dim Blue (30%). **Break:** Toggle lights 4x. |
| **HA (TTS)** | Piper TTS announces the event context (e.g., "Quest complete", "Time to breathe", or the break suggestion). |

### 4. Failure Triage

- **Backend Connection Refused:** Check if service is running: `systemctl status phoenix-forge-questaria-backend`.
- **MQTT Timeout in Backend Logs:** Check `journalctl -u phoenix-forge-questaria-backend -n 50`. Verify `MQTT_HOST` is reachable.
- **No Light/TTS Response:** 
  1. Open Node-RED (Port 1880) and check the "Questaria Events" flow.
  2. Verify MQTT node is "Connected".
  3. Check HA Logbook for `light.questaria_all_lights` changes.
- **TTS Silent:** Verify `tts.piper` is functional in HA Developer Tools -> Services.

## RUNBOOK COMMANDS

### Verify Backend Health
```bash
curl -s http://127.0.0.1:3001/health
```

### Test MQTT Publish (All Topics)
```bash
# Quest Complete
curl -X POST -H "Content-Type: application/json" -d '{"topic": "questaria/events/quest_complete", "payload": {"quest_id": "test_quest_123", "xp": 50, "realm": "adventure_grounds"}}' http://127.0.0.1:3001/api/mqtt/publish

# Regulation Stormy
curl -X POST -H "Content-Type: application/json" -d '{"topic": "questaria/events/regulation_stormy", "payload": {"state": "stormy", "timestamp": 123456789}}' http://127.0.0.1:3001/api/mqtt/publish

# Movement Break
curl -X POST -H "Content-Type: application/json" -d '{"topic": "questaria/events/movement_break_needed", "payload": {"suggestion": "Jump 10 times!", "activity": "Jump 10 times!"}}' http://127.0.0.1:3001/api/mqtt/publish
```

### Expected Automation Effects

| Event Topic | Expected Physical Effect |
| :--- | :--- |
| `questaria/events/quest_complete` | Lights flash **GREEN** 3 times; TTS announces "Quest complete!" |
| `questaria/events/regulation_stormy` | Lights set to **DIM BLUE** (30%); TTS announces "Let's take a moment to breathe together" |
| `questaria/events/movement_break_needed` | Lights **TOGGLE** 4 times; TTS announces the suggestion (e.g., "Jump 10 times!") |

### Apply Systemd MQTT Secrets Drop-in (SUDO REQUIRED)
Run this one-liner to fix the watchdog loop and load secrets from secret-tool at runtime:
```bash
sudo mkdir -p /etc/systemd/system/phoenix-forge-questaria-backend.service.d/ && sudo tee /etc/systemd/system/phoenix-forge-questaria-backend.service.d/mqtt-secrets.conf <<EOF
[Service]
# Disable watchdog to prevent restart loop (app lacks sd_notify)
WatchdogSec=0
# Fetch secrets from secret-tool at runtime
ExecStart=
ExecStart=/bin/bash -c 'export MQTT_HOST=\$(secret-tool lookup service ha-green-mqtt-host) && export MQTT_USER=\$(secret-tool lookup service ha-green-mqtt-user) && export MQTT_PASS=\$(secret-tool lookup service ha-green-mqtt-pass) && exec /opt/phoenix-forge/questaria-backend/.venv/bin/uvicorn main:app --host 127.0.0.1 --port 3001'
EOF
sudo systemctl daemon-reload && sudo systemctl restart phoenix-forge-questaria-backend
```
