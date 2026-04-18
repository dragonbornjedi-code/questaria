# Questaria — Neurodivergent-First Educational RPG

<p align="center">
  <img src="icon.svg" width="128" />
</p>

Questaria is a professional-grade, neurodivergent-first homeschooling RPG built on **Godot 4.5**. It bridges real-world homeschooling needs with immersive game mechanics, integrating **Home Assistant**, **Smartwatch monitoring**, and **Local AI**.

## 🚀 The Core Mission
To provide a homeschooling framework that meets neurodivergent learners where they are. Using the **SAGE (Safety, Appreciation, Growth, Empowerment)** framework, Questaria wraps learning objectives into narrative-driven quests while monitoring physical regulation.

## 🛠 Technical Pillars

### 1. Smartwatch Heart Rate Monitoring
Questaria integrates with **Ezra's smartwatch** to monitor physical activity in real-time.
- **Sedentary Detection:** If the system detects a heart rate that is too "calm" for too long (indicating he's been sitting at his tablet too long), it triggers an active intervention.
- **Multi-Device Prompts:** Notifications are automatically broadcast to the **TV, tablet, and smart speakers** to grab his attention and prompt him to stretch or move.

### 2. Physical-Digital Bridge (Smart Home)
- **HA Green Integration:** Real-time synchronization with **Home Assistant** for environmental feedback (e.g., changing lights for regulation states).
- **Voice Pipeline:** Local neural TTS (**Piper**) and STT (**Faster Whisper**) via the **Wyoming Protocol** for hands-free interaction and announcements.

### 3. Lead Architect AI (Victoria & Amber)
- **Victoria:** The central orchestrator (Crucible Mini-PC) handling NPC AI responses and smart home routing.
- **Amber:** The "Librarian" (Tower) managing RAG (Retrieval-Augmented Generation) for curricula and research.
- **Strict Guardrails:** Mandatory **Neurodivergent Safety Language** (Growth framing, effort-based praise, no punitive failure).

## 📂 Repository Structure
- `scripts/autoloads/`: Core trackers (**DosingTracker**, **FeedbackTracker**) and hardware bridges (**PhoenixBridge**).
- `data/quests/`: A library of structured educational quests.
- `home-assistant/`: Canonical configurations for **HA Green** and **Node-RED** automation.

## ⚖️ Engineering Standards
- **Godot 4.5+:** Strict static typing and signal syntax.
- **Sacred Frameworks:** The SAGE rules, Ignivar persona, and XP Tier system (Apprentice→Diamond) are foundational.
- **Privacy First:** All AI and voice processing is performed locally. No cloud APIs for private data.

---

*Questaria is part of the **Phoenix Forge** ecosystem — building tools for a life where every individual thrives as themselves.*
