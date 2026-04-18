# Questaria — Professional-Grade Neurodivergent-First Educational RPG

Questaria is a living homeschooling ecosystem built on **Godot 4.5**. It is designed to meet neurodivergent learners where they are, bridging immersive RPG mechanics with real-world developmental therapy, smart home automation, and local AI orchestration.

---

## 🚀 The Core Mission
Questaria transforms homeschooling from a series of tasks into a narrative-driven adventure. Built on the **SAGE (Safety, Appreciation, Growth, Empowerment)** framework, it ensures that every learning objective is secretly grounded in developmental science while maintaining the engagement of a high-fidelity video game.

---

## 🏗 Technical Architecture
Questaria is not just a game; it is a multi-node distributed system:
- **Godot 4.5 Client:** The immersive RPG environment where the learner interacts with the world and characters.
- **Victoria (Crucible Mini-PC):** The central orchestrator handling NPC AI, smart home routing, and MQTT event publishing.
- **Amber (Tower):** The "Librarian" node managing RAG (Retrieval-Augmented Generation) for specialized homeschooling curricula and research.
- **HA Green & Node-RED:** The physical bridge that synchronizes game events with the learner's real-world environment.

---

## 🛠 Key Systems & Technical Pillars

### 1. The SAGE Quest Engine
Quests are structured developmental interventions defined in "Gold Standard" JSON schemas.
- **Deep Metrics:** Every quest tracks hidden data for working memory, planning, and executive function (EF).
- **Regulation-Aware:** Quests define **EF Demand** and **Sensory Load** levels (1-5) to prevent cognitive overload.
- **Scaffolding & Extension:** Dynamic adjustment logic to provide support or challenge based on real-time performance.

### 2. NMT & Regulation Tracking
- **DosingTracker:** Implements Dr. Bruce Perry’s **Neurosequential Model of Therapeutics (NMT)**, automatically suggesting 60-second somatosensory movement breaks after high-demand cortical tasks.
- **FeedbackTracker:** Monitors the **5:1 positivity ratio** (Gottman), ensuring corrective prompts are outweighed by positive reinforcement.
- **Smartwatch Heart Rate Integration:** Monitors physical state to detect sedentary behavior (e.g., sitting at a tablet too long) and broadcasts multi-device attention-grabbing prompts (TV/Tablet/Speakers) to encourage movement.

### 3. Hardware-Digital Sync
- **PhoenixBridge:** The canonical MQTT bridge synchronizing game events (Quest Start/XP Gained) with Home Assistant.
- **Real-World Verifiers:** Integration with RFID, motion sensors, and smart devices (PS5, Wii, 3D Printers) to verify the completion of real-world educational tasks.
- **Local Voice Pipeline:** Hands-free interaction via **Piper TTS** and **Faster Whisper STT**, routed through the **Wyoming Protocol**.

---

## 📂 Repository Structure

### Core Logic & Engine
- `scripts/autoloads/`: The system's "nervous system"—handles event routing (**EventBus**), health tracking (**DosingTracker**, **FeedbackTracker**), and hardware sync (**PhoenixBridge**).
- `scripts/quest/`: The business logic for quest loading, running, and management.
- `scripts/npcs/`: AI-driven character logic, including the elder dragon mentor **Ignivar**.
- `refurbished/`: A dedicated staging area for updates to **Sacred** components, ensuring system integrity.

### Data & Configuration
- `data/quests/`: The authoritative library of educational quests (Starter, Expansion, Gold Standard).
- `data/config/`: Centralized configuration for Home Assistant and local AI endpoints.
- `project.godot`: Godot engine configuration and singleton (Autoload) registry.

### Hardware & Automation
- `home-assistant/`: Canonical YAML configurations for **HA Green** and device-specific automations.
- `node_red_imports/`: Advanced automation flows for achievement processing and MQTT-to-HA service routing.
- `addons/`: Curated professional plugins: **GLoot** (Inventory), **LimboAI** (Behavior Trees), **PhantomCamera** (Cinematics), and **GUT** (Unit Testing).

---

## ⚖️ Engineering Standards & AI Rules
- **Static Typing:** All GDScript must use explicit typing (`var x: int = 0`).
- **Safety Language:** Strict enforcement of growth-framed, non-punitive language (No "failed", "wrong", or "hurry up").
- **Privacy:** 100% local processing for all AI, voice, and developmental data. No cloud dependencies for private homeschooling logs.
- **Sacred Components:** Core frameworks (SAGE, NMT, XP Tiers) are protected from unauthorized modification.

---

*Questaria is a **Phoenix Forge** project — building tools for a life where every individual thrives as themselves.*
