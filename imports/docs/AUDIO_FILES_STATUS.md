# Ezra's Quest - Audio Files Status
## Updated: December 25, 2025

---

## AUDIO FILES IN GAME

### Voice Lines (Dragon Ignavarr)
Location: `assets/audio/voice/ignavarr/`

| File | Purpose | Status |
|------|---------|--------|
| the_realm_awaits.m4a | Wake up | Ready |
| morning_adventures.m4a | Morning routine | Ready |
| gingivitis_stirs.m4a | Brush teeth warning | Ready |
| arm_yourself_enchanted_paste.m4a | Toothpaste prompt | Ready |
| brush_with_honor.m4a | Brushing motivation | Ready |
| cleansing_fight.m4a | Evening brush | Ready |
| stretch_those_limbs.m4a | Exercise prompt | Ready |
| move_with_purpose.m4a | Physical activity | Ready |
| night_falls.m4a | Evening time | Ready |
| time_for_bed.m4a | Bedtime | Ready |

### Music Tracks
Location: `assets/audio/music/`

| File | Type | Status |
|------|------|--------|
| C418 - Haggstrom.mp3 | Hub world ambient | Ready |
| legend_epic.mp3 | Epic moments | Ready |
| great_time.mp3 | Celebration | Ready |
| zelda_piano.mp3 | Calm/puzzle | Ready |
| legend_seas.mp3 | Adventure | Ready |
| zelda_style.mp3 | Exploration | Ready |
| sonic_style.mp3 | Fast-paced | Ready |
| cinematic-percussion.mp3 | Dramatic | Ready |
| electronic-intro.mp3 | Title screen | Ready |

### Sound Effects
Location: `assets/audio/sfx/`

| File | Purpose | Status |
|------|---------|--------|
| jump.mp3 | Player jump | Ready |
| coin_mario.mp3 | Gold pickup (Mario style) | Ready |
| coin_sonic.mp3 | Ring collect (Sonic style) | Ready |
| slide.mp3 | Slide move | Ready |
| levelup.mp3 | Level up | Ready |
| ding_1/2/3.mp3 | Quest complete | Ready |
| teleport_magic.mp3 | Teleportation | Ready |
| crowd_cheer.mp3 | Big celebration | Ready |
| sword_hit.mp3 | Combat | Ready |
| eat.mp3 | Food/nutrition | Ready |
| hammer.mp3 | Crafting | Ready |
| villager_hmm.mp3 | NPC thinking | Ready |

---

## AUDIO FILES NEEDING WORK

### Files to Split (Need FFmpeg)

If any combined audio files are found, list them here with timestamps:

```
Example format:
file_name.mp3
  - 0:00-0:15 = intro_clip
  - 0:16-0:45 = main_clip
  - 0:46-1:00 = outro_clip
```

**Currently identified for splitting:**
- None identified yet - all recordings appear to be individual clips

### Missing Audio Needed

| Category | Description | Priority |
|----------|-------------|----------|
| Tutorial | "Welcome" voice line | High |
| Tutorial | "Great job!" celebration | High |
| Tutorial | Step-by-step guidance | Medium |
| NPC | Category NPCs (Numerius, Titan, etc.) | Medium |
| UI | Button click sounds | Low (have basic) |
| UI | Error/warning sounds | Low |
| Ambient | Nature sounds (birds, wind) | Low |
| Ambient | Indoor sounds | Low |

---

## FFMPEG COMMANDS

### Install FFmpeg in Termux
```bash
pkg install ffmpeg
```

### Split Audio File
```bash
# Extract clip from start to end time
ffmpeg -i input.mp3 -ss 00:00:00 -to 00:00:15 -c copy output_clip.mp3

# Extract multiple clips
ffmpeg -i combined.mp3 -ss 00:00:00 -to 00:00:10 clip1.mp3
ffmpeg -i combined.mp3 -ss 00:00:11 -to 00:00:25 clip2.mp3
ffmpeg -i combined.mp3 -ss 00:00:26 -to 00:00:40 clip3.mp3
```

### Convert M4A to MP3 (if needed for Godot)
```bash
ffmpeg -i input.m4a -codec:a libmp3lame -qscale:a 2 output.mp3
```

### Normalize Audio Volume
```bash
ffmpeg -i input.mp3 -af "loudnorm" output_normalized.mp3
```

---

## AUDIO LOCATIONS ON PHONE

```
Phone Storage:
├── /storage/emulated/0/Ecosystem /Recordings/
│   └── *.m4a (Dragon voice lines - DONE)
│
├── /storage/emulated/0/Ecosystem /PhoenixForge/audio/
│   └── *.mp3 (SFX and music - DONE)
│
├── /storage/emulated/0/Download/
│   └── *.mp3 (Downloaded tracks - INTEGRATED)
│
Game Project:
├── ~/repos/.../EzrasQuest3D-Godot/assets/audio/
│   ├── music/    (Background tracks)
│   ├── sfx/      (Sound effects)
│   └── voice/    (Character voices)
│       └── ignavarr/ (Dragon voice)
```

---

## NOTES

1. Godot supports: .wav, .ogg, .mp3 (with import)
2. M4A files work but may need conversion for best compatibility
3. All dragon voice recordings are individual clips - no splitting needed
4. Easter egg sounds rotate (Mario, Zelda, Sonic, Pokemon, Minecraft)

---

*Check this file when adding new audio to the game*
