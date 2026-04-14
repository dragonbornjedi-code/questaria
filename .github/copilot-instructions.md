# Questaria Copilot Instructions

## Sacred items (never modify)
- SAGE framework
- Ignivar character
- XP tier system
- Branched hardware logic
- quest-auditor model
- sage-quest-designer model

## Neurodivergent safety language
### BANNED
- "you failed"
- "wrong answer"
- "incorrect"
- "try harder"
- "you should know this"
- "hurry up"
- "you're running out of time"
- "other kids can do this"
- "that was wrong"

### REQUIRED
- "You tried a different way! Scientists do that."
- "Want to try the easier path or push through?"
- Every stuck moment must offer a movement or sensory break
- "You kept trying even when it was tricky!"
- Praise strategy and effort, never innate ability

## GDScript standards (Godot 4.5)
- Always null-check external data before use
- Always use a 4.0 second timeout for AI/home HTTP calls
- Always provide explicit fallback behavior on HTTP failure/timeout
- Always use Godot 4 signal syntax (`signal_name.connect(_on_handler)`), never Godot 3 string connect syntax

## API endpoint rule
- Use `http://127.0.0.1:3001`
- Never use `localhost:3030`

## Build order rule
- Schema -> Data -> Loaders -> Logic -> UI -> World

## Required post-change output format
- `CHANGED: <filename>`
- `REASON: <why this changed>`
- `BACKUP: <archive/refurbished location or N/A for new file>`
- `NEXT: <single recommended next step>`
