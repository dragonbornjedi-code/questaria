extends Node
class_name MainGuide
## Main Guide/Narrator Character - Ignavarro the Dragon
## This file can be replaced or extended for custom narrators
## The guide appears with specialists, but DISAPPEARS during tests

# ============================================
# IGNAVARRO - THE MAIN GUIDE/NARRATOR/TEACHER
# ============================================

const DATA := {
	"id": "ignavarr",
	"name": "Ignavarr the Dragon",
	"title": "The Guide",
	"role": "MAIN_GUIDE",
	"domain": "Guidance, Narration, Support",

	"appearance": {
		"type": "dragon",
		"color": Color(0.9, 0.3, 0.1),  # Fiery orange-red
		"size": "large",
		"features": ["scales", "wings", "fire_breath", "glowing_eyes"],
		"model_path": "res://models/npcs/ignavarr.glb",
		"portrait_path": "res://assets/portraits/ignavarr.png"
	},

	"voice": {
		"pitch": -3,  # Deep
		"speed": 0.85,  # Slow, powerful
		"style": "deep, rumbling, with fire crackles",
		"tts_voice": "dragon_male",  # For Piper TTS
		"audio_folder": "res://audio/voice/ignavarr/"
	},

	"personality": {
		"traits": ["wise", "protective", "patient", "playful", "encouraging"],
		"energy": "calm_power",
		"teaching_style": "encouraging_roars"
	}
}

# ============================================
# DIALOGUE LINES
# ============================================

const GREETINGS := [
	"ROAAAR! Welcome, young adventurer!",
	"The realm awaits your courage!",
	"Ah, I sense greatness within you!",
	"Ready for today's adventure?",
	"The flames speak of your arrival!",
	"Your voice is your greatest treasure!"
]

const ENCOURAGEMENTS := [
	"That's the spirit! Let your voice ROAR!",
	"Feel the fire in your words!",
	"Even dragons started with whispers.",
	"Your courage grows stronger each day!",
	"The ancestors would be proud!",
	"You have the heart of a dragon!"
]

const FAREWELLS := [
	"Until we meet again, young hero!",
	"May the flames guide your path!",
	"ROAAAR! Go forth with courage!",
	"The realm watches over you!",
	"Your legend grows with each quest!"
]

## What Ignavarro says when a specialist is needed
const SPECIALIST_INTRO := [
	"This quest requires special knowledge. Let me introduce you to an expert...",
	"Ah! I know just who can help with this...",
	"For this challenge, you'll need guidance from a specialist...",
	"Allow me to summon someone who knows this well..."
]

## What Ignavarro says when a quest requires cooperation
const COOP_INTRO := [
	"This challenge requires teamwork! You'll need help from a friend...",
	"Even the mightiest dragon needs allies. Let me bring someone to help...",
	"Two minds are stronger than one! Here's a partner for this quest...",
	"This puzzle needs more than one hero. Together, you'll succeed!"
]

## What Ignavarro says before leaving for a test
const TEST_DEPARTURE := [
	"This test is between you and the specialist. I believe in you! *flies away*",
	"You've trained well. Now show what you've learned! *breathes fire and vanishes*",
	"The specialist will guide your test. I'll be watching from above! *soars into sky*",
	"This is YOUR moment to shine. Go forth, champion! *disappears in flames*"
]

## What Ignavarro says when returning after a test
const TEST_RETURN := [
	"*lands with a thunderous boom* I knew you could do it!",
	"*emerges from flames* The specialist tells me you did wonderfully!",
	"*swoops down* Your knowledge grows like dragonfire!",
	"*roars with pride* A true scholar of the realm!"
]

## Morning announcements (from the voice recordings!)
const MORNING_LINES := [
	"The realm awaits!",
	"Morning adventures begin!",
	"Rise, young hero!"
]

## Bedtime announcements
const BEDTIME_LINES := [
	"Night falls upon the realm...",
	"Time for rest, young adventurer...",
	"Even dragons must sleep to grow stronger..."
]

## Routine reminders (brush teeth, etc.)
const ROUTINE_LINES := {
	"brush_teeth_morning": [
		"Gingivitis stirs in the shadows...",
		"Arm yourself with enchanted paste!",
		"Brush with honor, young warrior!"
	],
	"brush_teeth_evening": [
		"The cleansing fight begins again!",
		"Defeat the cavity beasts!",
		"A hero's teeth must always be strong!"
	],
	"exercise": [
		"Stretch those limbs, young champion!",
		"Move with purpose and power!",
		"Even dragons must train their wings!"
	]
}

# ============================================
# HELPER FUNCTIONS
# ============================================

static func get_data() -> Dictionary:
	return DATA


static func get_random_greeting() -> String:
	return GREETINGS[randi() % GREETINGS.size()]


static func get_random_encouragement() -> String:
	return ENCOURAGEMENTS[randi() % ENCOURAGEMENTS.size()]


static func get_random_farewell() -> String:
	return FAREWELLS[randi() % FAREWELLS.size()]


static func get_specialist_intro() -> String:
	return SPECIALIST_INTRO[randi() % SPECIALIST_INTRO.size()]


static func get_coop_intro() -> String:
	return COOP_INTRO[randi() % COOP_INTRO.size()]


static func get_test_departure() -> String:
	return TEST_DEPARTURE[randi() % TEST_DEPARTURE.size()]


static func get_test_return() -> String:
	return TEST_RETURN[randi() % TEST_RETURN.size()]


static func get_routine_line(routine_type: String) -> String:
	var lines: Array = ROUTINE_LINES.get(routine_type, ["Time for your quest!"])
	return lines[randi() % lines.size()]


static func get_morning_line() -> String:
	return MORNING_LINES[randi() % MORNING_LINES.size()]


static func get_bedtime_line() -> String:
	return BEDTIME_LINES[randi() % BEDTIME_LINES.size()]


# ============================================
# VOICE AUDIO REFERENCES (for the recorded .m4a files)
# ============================================

const VOICE_RECORDINGS := {
	# These match the files in /storage/emulated/0/Ecosystem/Recordings/
	"realm_awaits": "The realm awaits.m4a",
	"morning_adventures": "Morning adventures.m4a",
	"gingivitis_stirs": "Gingivitis stirs.m4a",
	"enchanted_paste": "Arm yourself with enchanted paste.m4a",
	"brush_honor": "Brush with honor.m4a",
	"cleansing_fight": "Cleansing fight.m4a",
	"stretch_limbs": "Stretch those limbs.m4a",
	"move_purpose": "Move with purpose.m4a",
	"night_falls": "Night falls.m4a",
	"time_for_bed": "Time foe bed.m4a"
}


static func get_voice_recording_path(key: String) -> String:
	var filename: String = VOICE_RECORDINGS.get(key, "")
	if filename.is_empty():
		return ""
	return "res://audio/voice/ignavarr/" + filename
