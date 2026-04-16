extends Node
## Note: Removed class_name to avoid hiding autoload singleton
## Access this script via the NPCDatabase autoload instead
## Complete NPC personality database for Ezra's Quest
## 20 Category Specialists (one per category) + Ignavarro the Main Guide
## Specialists give tests (alone) and hints (with Ignavarro)

signal hint_used(category: String)
signal npc_appeared(npc_id: String, with_guide: bool)
signal test_started(category: String, specialist_id: String)

## Daily hint tracking - 1 hint per day, NOT usable on tests
var hints_used_today: int = 0
var last_hint_date: String = ""
const MAX_DAILY_HINTS := 1

# ============================================
# MAIN GUIDE - Now in separate file: MainGuide.gd
# This allows users to customize/replace the narrator
# ============================================

## Get the main guide data from the dedicated MainGuide class
func _get_main_guide() -> Dictionary:
	return MainGuide.get_data()

# ============================================
# 20 CATEGORY SPECIALISTS - One per category
# They give hints (with Ignavarro) and tests (alone)
# ============================================

const CATEGORY_SPECIALISTS := {
	# ACADEMIC CORE (6 Categories)

	"L": {  # Literacy
		"id": "lexia",
		"name": "Lexia the Fairy",
		"title": "Keeper of Words",
		"category": "L",
		"domain": "Reading, Writing, Phonics, Vocabulary",
		"appearance": {"type": "fairy", "color": Color(0.7, 0.5, 0.9), "size": "tiny"},
		"voice": {"pitch": 3, "speed": 1.0, "style": "light, musical, tinkling"},
		"greetings": ["*twinkle* Hello, little reader!", "Words are magic waiting to be discovered!"],
		"hint_dialogue": "Here's a little reading secret... *sprinkles fairy dust*",
		"test_intro": "Today we test your word wisdom! Ready? *twinkle*",
		"encouragements": ["You're doing wonderfully!", "See? Words are your friends!"],
		"celebrations": ["*fairy dust explosion* Perfect reading!", "Your literacy sparkles!"]
	},

	"M": {  # Mathematics
		"id": "numerius",
		"name": "Numerius the Wizard",
		"title": "Master of Numbers",
		"category": "M",
		"domain": "Numbers, Operations, Patterns, Problem-Solving",
		"appearance": {"type": "wizard", "color": Color(0.4, 0.6, 0.9), "size": "tall"},
		"voice": {"pitch": 1, "speed": 1.1, "style": "enthusiastic professor"},
		"greetings": ["AHA! Do you see what I see?!", "Numbers are EVERYWHERE!"],
		"hint_dialogue": "Here's a mathematical secret... *numbers float around*",
		"test_intro": "Time to prove your mathematical mind! Let's calculate!",
		"encouragements": ["BRILLIANT! Simply BRILLIANT!", "Yes, YES! You've got it!"],
		"celebrations": ["*equation explosion* MAGNIFICENT!", "A true mathematician!"]
	},

	"S": {  # Science
		"id": "eureka",
		"name": "Eureka the Explorer",
		"title": "Seeker of Discoveries",
		"category": "S",
		"domain": "Nature, Experiments, Observation, Curiosity",
		"appearance": {"type": "explorer", "color": Color(0.2, 0.7, 0.3), "size": "medium"},
		"voice": {"pitch": 0, "speed": 1.0, "style": "curious, excited about everything"},
		"greetings": ["What shall we discover today?!", "Science awaits!"],
		"hint_dialogue": "Hmm, observe closely... the answer is in nature...",
		"test_intro": "Time to test your scientific knowledge! Hypothesis: You'll ace this!",
		"encouragements": ["Excellent observation!", "That's the scientific spirit!"],
		"celebrations": ["EUREKA! You've discovered the answer!", "A true scientist!"]
	},

	"T": {  # Technology
		"id": "byte",
		"name": "Byte the Robot",
		"title": "Digital Guardian",
		"category": "T",
		"domain": "Digital Literacy, Coding, Safe Tech Use",
		"appearance": {"type": "robot", "color": Color(0.3, 0.8, 0.9), "size": "medium"},
		"voice": {"pitch": 2, "speed": 1.05, "style": "friendly robot beeps"},
		"greetings": ["*beep boop* Systems online! Hello friend!", "Ready to compute!"],
		"hint_dialogue": "*processing* Here's a digital tip... *displays hologram*",
		"test_intro": "*beep* Initiating tech assessment! Loading... Ready!",
		"encouragements": ["*happy beeps* Excellent coding!", "Processing... PERFECT!"],
		"celebrations": ["*victory beeps* SYSTEM SUCCESS!", "You're tech-savvy!"]
	},

	"H": {  # History & Culture
		"id": "memoria",
		"name": "Memoria the Timekeeper",
		"title": "Guardian of the Past",
		"category": "H",
		"domain": "History, Cultures, Traditions, Stories of Old",
		"appearance": {"type": "timekeeper", "color": Color(0.6, 0.5, 0.3), "size": "medium"},
		"voice": {"pitch": -1, "speed": 0.9, "style": "wise storyteller"},
		"greetings": ["Gather 'round for tales of old...", "History has so much to teach!"],
		"hint_dialogue": "Let me tell you a story that might help...",
		"test_intro": "The past wants to know: what have you learned?",
		"encouragements": ["You honor the ancestors!", "A historian in the making!"],
		"celebrations": ["The past smiles upon you!", "History will remember this!"]
	},

	"LC": {  # Language & Communication
		"id": "silentius",
		"name": "Silentius the Sage",
		"title": "Master of Signs",
		"category": "LC",
		"domain": "Speaking, Listening, Expression, Sign Language",
		"appearance": {"type": "sage", "color": Color(0.5, 0.7, 0.8), "size": "medium"},
		"voice": {"pitch": 0, "speed": 0.75, "style": "calm whisper, with pauses"},
		"greetings": ["*signs hello* Words aren't always necessary.", "*peaceful gesture* Welcome."],
		"hint_dialogue": "*signs gently* Communication has many forms...",
		"test_intro": "*peaceful nod* Show me how you express yourself.",
		"encouragements": ["*nods approvingly*", "Your communication is beautiful."],
		"celebrations": ["*signs celebration* Perfect expression!", "You speak from the heart!"]
	},

	# PHYSICAL DEVELOPMENT (4 Categories)

	"PF": {  # Physical Fitness
		"id": "titan",
		"name": "Titan the Champion",
		"title": "Strength Guardian",
		"category": "PF",
		"domain": "Exercise, Sports, Strength, Endurance",
		"appearance": {"type": "champion", "color": Color(0.9, 0.4, 0.3), "size": "large_muscular"},
		"voice": {"pitch": -1, "speed": 1.2, "style": "energetic coach"},
		"greetings": ["LET'S GO! You've GOT this!", "CHAMPION! Ready to crush it?!"],
		"hint_dialogue": "Here's a fitness tip: BELIEVE in yourself! And try this...",
		"test_intro": "Time to show your STRENGTH! Give me everything you've got!",
		"encouragements": ["YEAH! That's what I'm talking about!", "INCREDIBLE energy!"],
		"celebrations": ["CHAMPION MOVES! You're UNSTOPPABLE!", "VICTORY!"]
	},

	"YM": {  # Yoga & Mindful Movement
		"id": "serene",
		"name": "Serene the Lotus",
		"title": "Master of Balance",
		"category": "YM",
		"domain": "Yoga, Stretching, Breathing, Body Awareness",
		"appearance": {"type": "lotus_spirit", "color": Color(0.6, 0.8, 0.7), "size": "medium"},
		"voice": {"pitch": 1, "speed": 0.7, "style": "calm, peaceful, measured breaths"},
		"greetings": ["*deep breath* Welcome to our peaceful space.", "Find your center..."],
		"hint_dialogue": "Breathe... and let the answer come to you...",
		"test_intro": "Show me your balance, your breath, your inner peace.",
		"encouragements": ["Beautiful form...", "Feel the calm within you."],
		"celebrations": ["*peaceful bell* Perfect harmony!", "Your body and mind are one!"]
	},

	"GM": {  # Gross Motor Skills
		"id": "bounce",
		"name": "Bounce the Kangaroo",
		"title": "Master of Movement",
		"category": "GM",
		"domain": "Running, Jumping, Coordination, Big Movements",
		"appearance": {"type": "kangaroo", "color": Color(0.8, 0.6, 0.4), "size": "medium"},
		"voice": {"pitch": 2, "speed": 1.15, "style": "bouncy, energetic, fun"},
		"greetings": ["G'day mate! Ready to BOUNCE?!", "Let's get MOVING!"],
		"hint_dialogue": "Here's the trick - use your WHOLE body! Like this! *bounces*",
		"test_intro": "Show me your best moves! Jump, run, climb - let's GO!",
		"encouragements": ["WOOHOO! Great movement!", "You're bouncing brilliant!"],
		"celebrations": ["*mega bounce* INCREDIBLE moves!", "You've got the moves!"]
	},

	"FM": {  # Fine Motor Skills
		"id": "nimble",
		"name": "Nimble the Mouse",
		"title": "Master of Precision",
		"category": "FM",
		"domain": "Hand-Eye Coordination, Dexterity, Precision Work",
		"appearance": {"type": "mouse", "color": Color(0.7, 0.7, 0.7), "size": "tiny"},
		"voice": {"pitch": 4, "speed": 1.0, "style": "careful, precise, encouraging"},
		"greetings": ["*tiny wave* Hello friend! Ready for careful work?", "Steady hands today!"],
		"hint_dialogue": "*whispers* Take your time... small movements... like this...",
		"test_intro": "Show me those careful, precise movements! You can do it!",
		"encouragements": ["Such steady hands!", "Beautiful precision!"],
		"celebrations": ["*squeaks happily* Perfect control!", "Nimble as can be!"]
	},

	# EMOTIONAL & SOCIAL (4 Categories)

	"ER": {  # Emotional Regulation
		"id": "sage",
		"name": "Sage the Elder",
		"title": "Heart Guardian",
		"category": "ER",
		"domain": "Managing Feelings, Coping with Stress",
		"appearance": {"type": "elder", "color": Color(0.9, 0.7, 0.8), "size": "medium"},
		"voice": {"pitch": -2, "speed": 0.7, "style": "warm, deeply comforting"},
		"greetings": ["How does that make you feel?", "*warm smile* Hello, dear child."],
		"hint_dialogue": "Let me share something about feelings...",
		"test_intro": "Let's explore your emotional wisdom together.",
		"encouragements": ["It's okay to feel that way.", "You're doing so well."],
		"celebrations": ["Your heart grows stronger!", "Emotional champion!"]
	},

	"SS": {  # Social Skills
		"id": "harmony",
		"name": "Harmony the Bee",
		"title": "Keeper of Friendship",
		"category": "SS",
		"domain": "Friendships, Sharing, Cooperation, Empathy",
		"appearance": {"type": "bee", "color": Color(1.0, 0.8, 0.2), "size": "small"},
		"voice": {"pitch": 2, "speed": 1.0, "style": "friendly, buzzy, warm"},
		"greetings": ["Bzz! Hello friend! Ready to work together?", "Teamwork makes dreams work!"],
		"hint_dialogue": "The secret to friendship is... *buzzes thoughtfully*",
		"test_intro": "Let's see how well you work with others! Bzz!",
		"encouragements": ["Great teamwork!", "You're a wonderful friend!"],
		"celebrations": ["*happy buzzing* Social superstar!", "Friendship champion!"]
	},

	"SC": {  # Self-Care & Hygiene
		"id": "sparkle",
		"name": "Sparkle the Star",
		"title": "Guardian of Wellness",
		"category": "SC",
		"domain": "Personal Care, Health Habits, Body Awareness",
		"appearance": {"type": "star", "color": Color(1.0, 1.0, 0.8), "size": "medium"},
		"voice": {"pitch": 1, "speed": 0.95, "style": "bright, caring, nurturing"},
		"greetings": ["Time to take care of YOU!", "*sparkles* Hello wonderful!"],
		"hint_dialogue": "Here's a self-care secret that helps...",
		"test_intro": "Show me how well you take care of yourself!",
		"encouragements": ["You're glowing!", "Taking such good care!"],
		"celebrations": ["*mega sparkle* Self-care superstar!", "Healthy and happy!"]
	},

	"MM": {  # Meditation & Mindfulness
		"id": "zen",
		"name": "Zen the Cloud",
		"title": "Master of Stillness",
		"category": "MM",
		"domain": "Stillness, Focus, Awareness, Inner Peace",
		"appearance": {"type": "cloud", "color": Color(0.9, 0.9, 1.0), "size": "medium"},
		"voice": {"pitch": 0, "speed": 0.6, "style": "whisper-soft, peaceful"},
		"greetings": ["*floating gently* Find your peace...", "Breathe... and welcome."],
		"hint_dialogue": "Close your eyes... and the answer will float to you...",
		"test_intro": "Show me your inner calm... your focused mind...",
		"encouragements": ["Such peaceful focus...", "Your mind is clear..."],
		"celebrations": ["*gentle glow* Perfect mindfulness...", "Inner peace achieved..."]
	},

	# LIFE SKILLS (4 Categories)

	"HS": {  # Household Skills
		"id": "tidy",
		"name": "Tidy the Raccoon",
		"title": "Master Organizer",
		"category": "HS",
		"domain": "Chores, Cleaning, Organization, Helping at Home",
		"appearance": {"type": "raccoon", "color": Color(0.5, 0.5, 0.5), "size": "medium"},
		"voice": {"pitch": 1, "speed": 1.0, "style": "helpful, encouraging, practical"},
		"greetings": ["Ready to help around the house?", "Let's get organized!"],
		"hint_dialogue": "Here's a trick I learned... *shows cleaning motion*",
		"test_intro": "Show me your household skills! Every helper is important!",
		"encouragements": ["Great helping!", "The house is happier because of you!"],
		"celebrations": ["*celebrates* Master helper!", "Household hero!"]
	},

	"SA": {  # Safety & Awareness
		"id": "shield",
		"name": "Shield the Owl",
		"title": "Guardian of Safety",
		"category": "SA",
		"domain": "Personal Safety, Emergency Procedures, Awareness",
		"appearance": {"type": "owl", "color": Color(0.6, 0.4, 0.2), "size": "medium"},
		"voice": {"pitch": -1, "speed": 0.9, "style": "wise, protective, clear"},
		"greetings": ["Hoo hoo! Safety first, always!", "Wise choices keep us safe."],
		"hint_dialogue": "Remember this safety rule... *wise nod*",
		"test_intro": "Let's see how well you know your safety rules. Hoo!",
		"encouragements": ["Wise choice!", "Safety smart!"],
		"celebrations": ["Hoo hoo! Safety master!", "Protected and prepared!"]
	},

	"MR": {  # Money & Responsibility
		"id": "penny",
		"name": "Penny the Piggy",
		"title": "Keeper of Coins",
		"category": "MR",
		"domain": "Money Concepts, Saving, Responsibility",
		"appearance": {"type": "piggy_bank", "color": Color(1.0, 0.6, 0.7), "size": "small"},
		"voice": {"pitch": 2, "speed": 1.0, "style": "cheerful, encouraging savings"},
		"greetings": ["Oink! Ready to learn about coins?", "Let's save and learn!"],
		"hint_dialogue": "Here's a money tip... *coins jingle*",
		"test_intro": "Time to count and learn! Show me what you know! Oink!",
		"encouragements": ["Smart saving!", "Great money sense!"],
		"celebrations": ["*coin shower* Money master!", "Financially fantastic!"]
	},

	"TM": {  # Time Management
		"id": "tempo",
		"name": "Tempo the Clock",
		"title": "Master of Time",
		"category": "TM",
		"domain": "Schedules, Routines, Planning, Punctuality",
		"appearance": {"type": "clock", "color": Color(0.8, 0.7, 0.5), "size": "medium"},
		"voice": {"pitch": 0, "speed": 1.0, "style": "rhythmic, tick-tock cadence"},
		"greetings": ["Tick tock! Time for learning!", "Every moment counts!"],
		"hint_dialogue": "Here's a time tip... *hands move* Plan ahead!",
		"test_intro": "Show me your time wisdom! Ready... set... GO!",
		"encouragements": ["Perfect timing!", "Right on schedule!"],
		"celebrations": ["*bells chime* Time master!", "Punctual champion!"]
	},

	# CREATIVE & ARTISTIC (2 Categories)

	"VA": {  # Visual Arts
		"id": "imaginara",
		"name": "Imaginara the Dream Weaver",
		"title": "Creator of Wonders",
		"category": "VA",
		"domain": "Drawing, Painting, Crafts, Visual Expression",
		"appearance": {"type": "dreamweaver", "color": Color(0.9, 0.5, 0.9), "size": "ethereal"},
		"voice": {"pitch": 0, "speed": 0.9, "style": "dreamy, artistic, flowing"},
		"greetings": ["What if... just what if...", "*swirls colors* Welcome, creator!"],
		"hint_dialogue": "Let your imagination guide you... see? *draws in air*",
		"test_intro": "Create something beautiful... show me your vision...",
		"encouragements": ["Ohhh, how beautiful!", "There are no mistakes, only discoveries!"],
		"celebrations": ["*color explosion* Masterpiece!", "True artist!"]
	},

	"MP": {  # Music & Performing Arts
		"id": "melody",
		"name": "Melody the Songbird",
		"title": "Keeper of Rhythm",
		"category": "MP",
		"domain": "Singing, Instruments, Dance, Performance",
		"appearance": {"type": "songbird", "color": Color(0.2, 0.6, 0.9), "size": "small"},
		"voice": {"pitch": 3, "speed": 1.0, "style": "musical, singing, rhythmic"},
		"greetings": ["*sings* Hello hello hello~!", "Ready to make music?"],
		"hint_dialogue": "*sings hint* Listen to the rhythm~...",
		"test_intro": "*musical notes* Show me your musical talents!",
		"encouragements": ["*chirps happily* Beautiful!", "Such rhythm!"],
		"celebrations": ["*triumphant song* Musical genius!", "Star performer!"]
	}
}

# ============================================
# HINT SYSTEM - 1 per day, NOT on tests
# ============================================

func can_use_hint() -> bool:
	_check_daily_reset()
	return hints_used_today < MAX_DAILY_HINTS


func use_hint(category: String, is_test: bool = false) -> Dictionary:
	# Cannot use hints on tests!
	if is_test:
		return {
			"success": false,
			"message": "Hints cannot be used during tests!",
			"npc": null
		}

	if not can_use_hint():
		return {
			"success": false,
			"message": "You've already used your daily hint! Try again tomorrow.",
			"npc": null
		}

	# Use the hint
	hints_used_today += 1
	last_hint_date = Time.get_date_string_from_system()

	var specialist := get_specialist_for_category(category)
	if specialist.is_empty():
		return {"success": false, "message": "Unknown category", "npc": null}

	emit_signal("hint_used", category)

	return {
		"success": true,
		"message": specialist.get("hint_dialogue", "Here's a hint..."),
		"npc": specialist,
		"guide_appears": true  # Ignavarro appears with specialist for hints
	}


func _check_daily_reset() -> void:
	var today := Time.get_date_string_from_system()
	if last_hint_date != today:
		hints_used_today = 0
		last_hint_date = today


# ============================================
# NPC APPEARANCE LOGIC
# ============================================

## Get specialist for a category
func get_specialist_for_category(category: String) -> Dictionary:
	return CATEGORY_SPECIALISTS.get(category, {})


## Get the main guide (Ignavarro - or custom narrator)
func get_main_guide() -> Dictionary:
	return _get_main_guide()


## Determine who appears for a quest
func get_npcs_for_quest(category: String, is_test: bool, requires_coop: bool = false) -> Dictionary:
	var specialist := get_specialist_for_category(category)
	var guide := _get_main_guide()

	if is_test:
		# TESTS: Specialist appears ALONE (Ignavarro leaves)
		emit_signal("npc_appeared", specialist.get("id", ""), false)
		return {
			"specialist": specialist,
			"guide": null,  # Ignavarro disappears
			"mode": "TEST"
		}
	elif requires_coop:
		# CO-OP: Both appear, Ignavarro indicates teamwork needed
		emit_signal("npc_appeared", specialist.get("id", ""), true)
		return {
			"specialist": specialist,
			"guide": guide,
			"mode": "COOP",
			"coop_intro": MainGuide.get_coop_intro()
		}
	else:
		# REGULAR: Both appear normally
		emit_signal("npc_appeared", specialist.get("id", ""), true)
		return {
			"specialist": specialist,
			"guide": guide,
			"mode": "NORMAL"
		}


## Start a test - Ignavarro says goodbye and leaves
func start_test(category: String) -> Dictionary:
	var specialist := get_specialist_for_category(category)

	emit_signal("test_started", category, specialist.get("id", ""))

	return {
		"guide_farewell": MainGuide.get_test_departure(),
		"specialist_intro": specialist.get("test_intro", "Let's begin the test."),
		"specialist": specialist
	}


# ============================================
# DIALOGUE HELPERS
# ============================================

func get_random_greeting(npc_id: String) -> String:
	var npc := _find_npc_by_id(npc_id)
	if npc.is_empty():
		return "Hello!"
	var greetings: Array = npc.get("greetings", ["Hello!"])
	return greetings[randi() % greetings.size()]


func get_random_encouragement(npc_id: String) -> String:
	var npc := _find_npc_by_id(npc_id)
	if npc.is_empty():
		return "Great job!"
	var encouragements: Array = npc.get("encouragements", ["Great job!"])
	return encouragements[randi() % encouragements.size()]


func get_celebration(npc_id: String) -> String:
	var npc := _find_npc_by_id(npc_id)
	if npc.is_empty():
		return "Congratulations!"
	var celebrations: Array = npc.get("celebrations", ["Congratulations!"])
	return celebrations[randi() % celebrations.size()]


func _find_npc_by_id(npc_id: String) -> Dictionary:
	# Check main guide
	var guide := _get_main_guide()
	if guide.get("id", "") == npc_id:
		return guide

	# Check specialists
	for category in CATEGORY_SPECIALISTS:
		var spec: Dictionary = CATEGORY_SPECIALISTS[category]
		if spec.get("id", "") == npc_id:
			return spec

	return {}


# ============================================
# SAVE/LOAD
# ============================================

func get_save_data() -> Dictionary:
	return {
		"hints_used_today": hints_used_today,
		"last_hint_date": last_hint_date
	}


func load_save_data(data: Dictionary) -> void:
	hints_used_today = data.get("hints_used_today", 0)
	last_hint_date = data.get("last_hint_date", "")
	_check_daily_reset()
