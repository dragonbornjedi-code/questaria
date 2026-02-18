# Questaria Engineering Standards
**Last updated: 2026-02-18 | Status: ENFORCED**

Every coding agent, reviewer, and contributor must follow these standards.
Violation = task not marked complete.

---

## Engineering Contract (ALL AI Agents)

Every output must include:
1. **Implementation** — the actual code
2. **Test procedure** — how to verify it works
3. **Failure modes handled** — what can go wrong and how it's caught
4. **Integration notes** — what other systems this connects to
5. **Status tag**: `[VERIFIED]` | `[PARTIAL]` | `[UNTESTED]`

**Never mark `[VERIFIED]` without running the test procedure.**

### Reviewer Agent Pass (After Every Major File)
Run this prompt against every new script:
> "Audit this GDScript for: missing null checks, scene path errors, Godot signal misuse, async HTTP failure handling, and neurodivergent safety language violations."

---

## Polycount Budget (Target Machine: 4GB RAM, GL Compatibility)

| Asset Type | Triangle Budget | Texture Max |
|---|---|---|
| NPCs (IGNAVAR, SAGE, etc.) | ≤ 25,000 triangles | 1024×1024 |
| Props | ≤ 5,000 triangles | 512×512 |
| Buildings | ≤ 60,000 triangles | 1024×1024 |
| **IGNAVAR hero close-up only** | ≤ 25,000 triangles | **2048×2048** |
| Crystal companions (Whisps) | ≤ 8,000 triangles | 512×512 |
| Hub World full scene | ≤ 200,000 triangles total | — |

The Blender pipeline **must** check triangle count before exporting GLB.
Any model exceeding budget must be flagged in `model_queue.md` before import.

---

## NPC AI Timeout Rule (HARD RULE)

If `POST /api/questaria/npc-response` exceeds **4 seconds**:
1. Cancel the HTTP request
2. Fire fallback from `res://data/npc_fallback_responses.json`
3. Log timeout to Life-of-Josh AI Work Tracker
4. **NEVER** show a spinner indefinitely — children cannot wait unpredictably

Implementation: `npc_ai_client.gd` enforces this via `get_tree().create_timer(4.0)`.

---

## Neurodivergent Safety Language (ALL Generators)

### BANNED phrases (never generate these):
- "you failed" / "wrong answer" / "incorrect"
- "try harder" / "you should know this" / "hurry up"
- "you're running out of time" (time pressure framing)
- "other kids can do this" (comparison)
- "that was wrong" (failure framing)

### REQUIRED framing:
- Growth: "You tried a different way! Scientists do that."
- Choice: "Want to try the easier path or push through?"
- Regulation: Every stuck moment offers movement or sensory break option
- Effort praise: "You kept trying even when it was tricky!"
- NEVER praise innate ability ("you're so smart"), only strategy and effort

This applies to:
- Gold standard quest text (story, steps, celebration, scaffolding)
- Mistral/Ollama generated quest content
- NPC dialogue (both scripted and AI-generated)
- Tutorial dialogue
- Any UI text shown to the player

---

## GDScript Standards

```gdscript
# Null checks — always guard external data
if quest_data == null or not quest_data.has("id"):
    push_error("QuestLoader: invalid quest data")
    return null

# Signal connections — use Callable, not string
some_node.signal_name.connect(_on_signal_handler)
# NOT: connect("signal_name", self, "_on_handler")  ← Godot 3 syntax, breaks in 4.5

# HTTP — always set timeout, always handle error
var http := HTTPRequest.new()
http.timeout = 4.0  # NPC AI timeout rule
http.request_completed.connect(_on_http_complete)

# Scene loading — use preload for known paths, load() for dynamic
const CHECKIN_SCENE = preload("res://scenes/ui/regulation_checkin.tscn")
# NOT: load("res://scenes/ui/regulation_checkin.tscn")  ← run-time error if path wrong
```

---

## File Organization

```
questaria/
├── data/
│   ├── quests/          ← Gold standard quest JSON only
│   ├── quest_schema.json
│   ├── npc_fallback_responses.json
│   └── npc_prompt_pools.json
├── docs/
│   ├── engineering_standards.md  ← this file
│   └── model_queue.md            ← ALL 3D assets tracked here
├── models/
│   └── imported/        ← Auto-import pipeline output, organized by realm
├── scenes/
│   ├── hub_world.tscn
│   ├── ui/
│   └── npcs/
└── scripts/
    ├── autoloads/       ← DosingTracker, FeedbackTracker, EventBus
    ├── models/          ← PlayerProfile resource
    ├── npcs/            ← NpcAiClient
    ├── quest/           ← QuestLoader, QuestRunner
    └── ui/              ← RegulationCheckIn
```

---

## Build Order Rule

**Never build UI before logic. Never build logic before schema.**
1. Schema (quest_schema.json) → 2. Data models → 3. Loaders → 4. Business logic → 5. UI → 6. World → 7. Polish

Skipping ahead = wasted work when the foundation changes.

---

## Autoload Registration (project.godot)

New autoloads must be added to `project.godot` under `[autoload]`:
```ini
DosingTracker="*res://scripts/autoloads/dosing_tracker.gd"
FeedbackTracker="*res://scripts/autoloads/feedback_tracker.gd"
```

The `*` prefix means Godot instantiates the node at launch.
Autoloads are accessible globally as `DosingTracker.method()`.
