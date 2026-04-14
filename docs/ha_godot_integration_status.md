# HA ↔ Node-RED ↔ Backend ↔ Godot Integration Status

## DONE
- Backend health endpoint is up at `http://127.0.0.1:3001/health`.
- Canonical Godot bridge is active and verified:
  - `project.godot` autoload: `PhoenixBridge="*res://scripts/autoloads/phoenix_bridge.gd"`
  - `scripts/autoloads/phoenix_bridge.gd`
- Quest/game event wiring to bridge is verified:
  - `scripts/quest/quest_runner.gd` publishes `quest_start`, `quest_complete`, `regulation_stormy`, and `movement_break`.
  - `scripts/ui/regulation_checkin.gd` publishes `regulation_change` via `PhoenixBridge`.
- HA automation files exist and have been normalized with TODO markers for entities:
  - `home-assistant/automations/questaria_quest_complete.yaml`
  - `home-assistant/automations/questaria_regulation_stormy.yaml`
  - `home-assistant/automations/questaria_movement_break.yaml`
- Secrets workflow is operational in shell using `secret-tool`.
- [DONE] Fix backend watchdog timeout loop (applied systemd drop-in with `WatchdogSec=0`).

## IN PROGRESS / NEXT
- [TODO] Resolve Backend MQTT connection timeout (Local MQTT `192.168.1.124` is reachable from shell, but backend times out).
- [TODO] Replace placeholder HA entities in automations:
  - `light.all_lights`
  - `media_player.home_speakers`
  - `tts.piper`
- [TODO] Confirm Alexa/Echo entity IDs and light group entity IDs in HA.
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
