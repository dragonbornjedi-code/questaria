# Questaria — Neurodivergent-First Educational RPG

<p align="center">
  <img src="icon.svg" width="128" />
</p>

Questaria is a professional-grade, neurodivergent-first homeschooling RPG built on **Godot 4.5**. It bridges the gap between real-world developmental therapy and immersive game mechanics, integrating **Home Assistant**, **MQTT**, and **Local AI** to create a living educational environment.

## 🚀 The Core Mission
To provide a homeschooling framework that meets neurodivergent learners where they are. Using the **SAGE (Safety, Appreciation, Growth, Empowerment)** framework, Questaria wraps evidence-based developmental goals—such as Executive Function (EF) training, sensory regulation, and social-emotional learning (SEL)—into narrative-driven quests.

## 🛠 Technical Pillars

### 1. The SAGE "Gold Standard" Quest Engine
Unlike typical RPGs, every quest in Questaria is a structured developmental intervention.
- **Deep Objectives:** Quests track hidden metrics for working memory, planning, and sensory load.
- **Granular Data:** Each step defines **EF Demand** (1-5) and **Sensory Load** (1-5) to prevent overwhelming the learner.
- **NMT Implementation:** Built on Dr. Bruce Perry’s **Neurosequential Model of Therapeutics**, featuring the **DosingTracker** for auto-suggested 60-second somatosensory movement breaks.

### 2. Physical-Digital Bridge (Smart Home)
Questaria isn't just on the screen; it's in the room.
- **HA Green Integration:** Real-time synchronization with **Home Assistant** for environmental feedback (e.g., dimming lights for "Stormy" regulation states).
- **Achievement Stations:** MQTT-enabled hardware sensors (RFID/Motion) verify real-world tasks.
- **Voice Pipeline:** Local neural TTS (**Piper**) and STT (**Faster Whisper**) via the **Wyoming Protocol** for hands-free interaction.

### 3. Lead Architect AI (Victoria & Amber)
- **Victoria:** The central orchestrator (Crucible Mini-PC) handling NPC AI responses and smart home routing.
- **Amber:** The "Librarian" (Tower) managing RAG (Retrieval-Augmented Generation) for homeschooling curricula and research.
- **Strict Guardrails:** 4-second "Hard-Gate" timeouts and mandatory **Neurodivergent Safety Language** (Growth framing, effort-based praise, no punitive failure).

## 📂 Repository Structure
- `scripts/autoloads/`: Core trackers (**DosingTracker**, **FeedbackTracker**) and hardware bridges (**PhoenixBridge**).
- `data/quests/`: The "Gold Standard" library of structured developmental quests.
- `home-assistant/`: Canonical configurations for **HA Green** and **Node-RED** automation logic.
- `refurbished/`: Staged updates for **Sacred** components to ensure system integrity.

## ⚖️ Engineering Standards
- **Godot 4.5+:** Strict static typing and signal syntax.
- **Sacred Frameworks:** The SAGE rules, Ignivar persona, and XP Tier system (Apprentice→Diamond) are foundational and protected.
- **Privacy First:** All AI and voice processing is performed locally. No cloud APIs for private developmental data.

---

*Questaria is part of the **Phoenix Forge** ecosystem — building tools for a life where every individual thrives as themselves.*
