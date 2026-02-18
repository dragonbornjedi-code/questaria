# Questaria 3D Model Queue
**Rule: Every 3D asset must be documented here BEFORE being referenced in code.**
**No blue capsules, no basic boxes — ever. All NPCs must have living animations.**

Last updated: 2026-02-18

---

## How to Use This Document

1. Add a new row with status `NEEDED`
2. Get the model built via Dragonsnest Blender pipeline OR sourced from CC0 libraries
3. Run through auto-import pipeline (Phase 8)
4. Update status to `IMPORTED`
5. Place in scene → update to `PLACED`

## Free 3D Model Sources (CC0/Free)

| Source | Best For | Notes |
|--------|----------|-------|
| [Quaternius](https://quaternius.com) | NPCs, props | CC0, stylized, consistent art style — best for characters |
| [Kenney.nl](https://kenney.nl) | Props, buildings, UI | CC0, massive variety, very game-ready |
| [Polyhaven](https://polyhaven.com) | Textures, HDRIs | CC0, environment materials |
| [Mixamo](https://mixamo.com) | Character animations | Free (Adobe account), idle/walk/celebrate/react |
| [Sketchfab](https://sketchfab.com) | Misc | Filter CC0 or CC-BY |
| [OpenGameArt.org](https://opengameart.org) | Varied | Mixed quality, some gems |
| [itch.io](https://itch.io) | Indie game packs | Search "3D game assets free" |

**Workflow for sourced models**: Download → Blender on Dragonsnest → resize/rig to Questaria scale → add Mixamo animations if missing → export GLB → auto-import pipeline

---

## Priority 1 — Core (Needed for first playable)

| Asset | Realm | Animations Required | Tri Budget | Status | Notes |
|-------|-------|---------------------|------------|--------|-------|
| IGNAVAR dragon | Hub / Global | idle, talk, fly_in, fly_out, celebrate, think | ≤ 25k | NEEDED | Main guide. Deep voice (en-US-GuyNeural). SSML prosody for dragon gravitas. |
| SAGE the Owl | Thinking Tower | idle, reading, writing, telescope, walk, talk, think | ≤ 25k | NEEDED | Scholar owl. Azure en-US-AriaNeural "hopeful" style. |
| Heart Garden NPC (Gentle Giant) | Heart Garden | idle, watering, journaling, arranging_flowers, talk | ≤ 25k | NEEDED | Big, soft. |
| Adventure Grounds NPC (Brave Bear) | Adventure Grounds | idle, stretching, running_warmup, timing_stopwatch, talk | ≤ 25k | NEEDED | Energetic, silly. |
| Creation Studio NPC (Spark Fox) | Creation Studio | idle, painting, playing_instrument, sculpting, talk | ≤ 25k | NEEDED | Mischievous, colorful. |
| Sensory Sanctuary NPC (Calm Chameleon) | Sensory Sanctuary | idle, meditating, breathing, talk | ≤ 25k | NEEDED | Color-changing. |
| Life Lodge NPC (Wise Raccoon) | Life Lodge | idle, chopping, sweeping, hanging_laundry, talk | ≤ 25k | NEEDED | Practical, resourceful. |
| Town Square ground + paths | Hub | (static) | ≤ 10k | NEEDED | Cobblestone, portal positions marked |
| 6 realm portal arches | Hub | glow_idle, activate | ≤ 3k each | NEEDED | One per realm, color-coded |
| Player house exterior + interior | Hub | (static) | ≤ 20k | NEEDED | Grows via town piece system |

---

## Priority 2 — Crystal Companion System

| Asset | Realm | Animations Required | Tri Budget | Status | Notes |
|-------|-------|---------------------|------------|--------|-------|
| Crystal - Thinking Tower variant | Player House | pulse, evolve | ≤ 3k | NEEDED | Blue glow |
| Crystal - Heart Garden variant | Player House | pulse, evolve | ≤ 3k | NEEDED | Pink glow |
| Crystal - Adventure Grounds variant | Player House | pulse, evolve | ≤ 3k | NEEDED | Orange glow |
| Crystal - Creation Studio variant | Player House | pulse, evolve | ≤ 3k | NEEDED | Purple glow |
| Crystal - Sensory Sanctuary variant | Player House | pulse, evolve | ≤ 3k | NEEDED | Teal glow |
| Crystal - Life Lodge variant | Player House | pulse, evolve | ≤ 3k | NEEDED | Green glow |
| Whisp base form - Fire (Ember) | Global | idle, happy, sleep, battle_idle | ≤ 8k | NEEDED | Links to Adventure Grounds |
| Whisp base form - Water (Ripple) | Global | idle, happy, sleep, battle_idle | ≤ 8k | NEEDED | Links to Heart Garden |
| Whisp base form - Earth (Mossy) | Global | idle, happy, sleep, battle_idle | ≤ 8k | NEEDED | Links to Life Lodge |
| Whisp base form - Air (Breeze) | Global | idle, happy, sleep, battle_idle | ≤ 8k | NEEDED | Links to Thinking Tower |

---

## Priority 3 — Extended Cast

| Asset | Realm | Animations Required | Tri Budget | Status | Notes |
|-------|-------|---------------------|------------|--------|-------|
| Setup Station building | Hub | (static) | ≤ 15k | NEEDED | Hardware config interior |
| Guest teacher NPC 1 | All realms | arrive, idle, talk, depart | ≤ 25k | NEEDED | Arrives with portal flash |
| Guest teacher NPC 2 | All realms | arrive, idle, talk, depart | ≤ 25k | NEEDED | Carries satchel |
| Guest teacher NPC 3 | All realms | arrive, idle, talk, depart | ≤ 25k | NEEDED | Looks around curiously |

---

## NPC Living Animation State Machine Spec

Every NPC cycles through contextual idle animations — never just "stand and wait."

Example state machine for SAGE the Owl:
```
IDLE_STATES = [reading_on_branch, writing_with_quill, telescope_scan, slow_walk]
CYCLE_INTERVAL = 8-15 seconds (randomized)
TALK_OVERRIDE = true (interaction breaks idle cycle immediately)
POST_TALK_RETURN = true (returns to idle cycle after dialogue ends)
```

Each NPC scene has:
- `AnimationPlayer` node with all animations
- `AnimationTree` for state machine blending
- `NpcLivingIdleController.gd` (to be created) for cycle management

---

## Imported Models Log

*(Auto-populated by questaria-importer/watch.js)*

| Asset | Realm | File | Imported At | Placed |
|-------|-------|------|-------------|--------|
| (none yet) | | | | |
