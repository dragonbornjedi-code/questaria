extends Node
## QuestManager - Full quest system with daily quests, tracking, and adaptive difficulty
## Autoload singleton - integrates with GameManager and EventBus

const QuestRes = preload("res://scripts/quests/Quest.gd")

signal quest_available(quest: Resource)
signal quest_accepted(quest_id: String)
signal quest_objective_updated(quest_id: String, objective_idx: int, current: int, target: int)
signal quest_completed(quest_id: String, rewards: Dictionary)
signal quest_failed(quest_id: String)
signal daily_quests_generated(date: String)
signal understanding_updated(category: String, topic: String, score: float)

const DAILY_QUESTS_PER_CATEGORY := 5
const MASTERY_THRESHOLD := 0.8  # 80% to unlock next difficulty
const MIN_UNDERSTANDING := 0.0
const MAX_UNDERSTANDING := 1.0

var active_quests: Dictionary = {}  # quest_id -> QuestProgress
var completed_quests: Array[String] = []
var failed_quests: Array[String] = []

var quest_database: Dictionary = {}  # All available quests
var daily_quests: Dictionary = {}  # category -> Array of quest_ids
var current_date := ""

var chaos_modifier := 1.0  # From Chaos Orb

# Performance tracking per category/topic
# Format: { "M": { "Addition": { "attempts": 10, "successes": 8, "understanding": 0.8 } } }
var performance_data: Dictionary = {}


class QuestProgress:
	var quest: Resource
	var objectives_progress: Array[int] = []
	var start_time: float
	var is_complete := false

	func _init(q: Resource) -> void:
		quest = q
		start_time = Time.get_unix_time_from_system()
		for obj in q.objectives:
			objectives_progress.append(0)


func _ready() -> void:
	print("[QuestManager] Ready")
	_load_quest_database()
	_check_daily_refresh()

	# Connect to events
	EventBus.quest_started.connect(_on_quest_started)
	EventBus.collectible_picked.connect(_on_collectible_picked)
	DialogueManager.quest_offered.connect(_on_quest_offered)


func _check_daily_refresh() -> void:
	var today := Time.get_date_string_from_system()
	if today != current_date:
		current_date = today
		generate_daily_quests()


func _load_quest_database() -> void:
	_create_all_quests()
	# Load additional quests from CSV (will add new quests, not override existing)
	_load_quests_from_csv("res://data/600_master_quests_20_categories.csv")
	# Load quests from JSON files (deployed by automation)
	_load_quests_from_json_folder("res://data/quests/")


## Load quests from JSON files in a folder (deployed by automation)
func _load_quests_from_json_folder(folder_path: String) -> void:
	var dir := DirAccess.open(folder_path)
	if not dir:
		print("[QuestManager] Quest JSON folder not found: %s (will be created by automation)" % folder_path)
		return

	var loaded_count := 0
	dir.list_dir_begin()
	var file_name := dir.get_next()

	while file_name != "":
		if file_name.ends_with(".json"):
			var full_path := folder_path + file_name
			var quest := _load_quest_from_json(full_path)
			if quest and quest.quest_id and not quest.quest_id in quest_database:
				quest_database[quest.quest_id] = quest
				loaded_count += 1
		file_name = dir.get_next()

	dir.list_dir_end()
	if loaded_count > 0:
		print("[QuestManager] Loaded %d quests from JSON files" % loaded_count)


## Load a single quest from a JSON file
func _load_quest_from_json(json_path: String) -> Resource:
	var file := FileAccess.open(json_path, FileAccess.READ)
	if not file:
		return null

	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		push_warning("[QuestManager] Invalid JSON: %s" % json_path)
		file.close()
		return null

	var data: Dictionary = json.get_data()
	file.close()

	var quest := QuestRes.new()
	quest.quest_id = data.get("id", "")
	quest.quest_name = data.get("title", "Unknown Quest")
	quest.description = data.get("description", "")
	quest.category = data.get("category", "L")
	quest.topic = data.get("topic", "General")
	quest.base_xp = int(data.get("xp_reward", 10))
	quest.base_gold = int(data.get("gold_reward", 5))
	quest.difficulty = int(data.get("difficulty", 1))

	# Parse objectives
	var objectives_data: Array = data.get("objectives", [])
	if objectives_data.size() > 0:
		quest.objectives = []
		for obj in objectives_data:
			quest.objectives.append({
				"type": obj.get("type", "complete"),
				"target": obj.get("count", 1),
				"description": obj.get("type", quest.description)
			})
	else:
		quest.objectives = [{"type": "complete", "target": 1, "description": quest.description}]

	# NPC association
	if data.has("npc"):
		quest.npc_id = data.npc

	return quest


## Load quests from CSV file
func _load_quests_from_csv(csv_path: String) -> void:
	var file := FileAccess.open(csv_path, FileAccess.READ)
	if not file:
		push_warning("[QuestManager] Could not open quest CSV: %s" % csv_path)
		return

	# Read header line
	var headers := file.get_csv_line()
	var loaded_count := 0
	var skipped_count := 0

	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 8:  # Need at least basic fields
			continue

		var quest_data := _parse_csv_row(headers, row)
		if quest_data.is_empty():
			continue

		var quest_id: String = quest_data.get("quest_id", "")
		if quest_id.is_empty():
			continue

		# Skip if already in database (hardcoded quests take priority)
		if quest_id in quest_database:
			skipped_count += 1
			continue

		# Create quest from CSV data
		var quest := _create_quest_from_csv(quest_data)
		if quest:
			quest_database[quest.quest_id] = quest
			loaded_count += 1

	file.close()
	print("[QuestManager] Loaded %d quests from CSV (%d skipped - already exist)" % [loaded_count, skipped_count])


## Parse a CSV row into a dictionary
func _parse_csv_row(headers: Array, row: Array) -> Dictionary:
	var data := {}
	for i in range(min(headers.size(), row.size())):
		var key: String = headers[i].strip_edges().to_lower().replace(" ", "_")
		var value: String = row[i].strip_edges()
		data[key] = value
	return data


## Create a Quest resource from parsed CSV data
func _create_quest_from_csv(data: Dictionary) -> Resource:
	var quest := QuestRes.new()

	# Map CSV fields to Quest properties
	quest.quest_id = data.get("questid", data.get("quest_id", ""))
	quest.quest_name = data.get("name", "Unknown Quest")
	quest.description = data.get("description", "")
	quest.category = data.get("categorycode", data.get("category_code", "L"))
	quest.topic = data.get("subcategory", "General")

	# Parse numeric values with defaults
	quest.base_xp = int(data.get("base_xp", "10"))
	quest.base_gold = int(data.get("base_gold", "5"))
	quest.difficulty = int(data.get("difficulty_level", "1"))

	# Parse prerequisites (comma-separated)
	var prereq_str: String = data.get("prerequisites", "")
	if prereq_str and prereq_str.length() > 0:
		var prereqs := prereq_str.split(",")
		for prereq in prereqs:
			var p := prereq.strip_edges()
			if p.length() > 0:
				quest.prerequisites.append(p)

	# Default objective (complete: 1)
	quest.objectives = [{"type": "complete", "target": 1, "description": quest.description}]

	# Set verification method based on Proof_Type
	var proof_type: String = data.get("proof_type", "").to_lower()
	match proof_type:
		"audio recording":
			quest.verification_method = "audio"
		"video recording":
			quest.verification_method = "camera"
		"image upload", "photo":
			quest.verification_method = "camera"
		"parent verification":
			quest.verification_method = "parent"
		_:
			quest.verification_method = "none"

	return quest


func _create_all_quests() -> void:
	var all_quests: Array = []

	# === LITERACY (L) - Ignavarr the Dragon ===
	all_quests.append_array([
		_make_quest("L001", "Letter A Adventure", "Find and trace the letter A", "L", "Letters", 1, 10, 5),
		_make_quest("L002", "Letter B Bounce", "Find and trace the letter B", "L", "Letters", 1, 10, 5),
		_make_quest("L003", "Letter C Circle", "Find and trace the letter C", "L", "Letters", 1, 10, 5),
		_make_quest("L004", "Letter D Dance", "Find and trace the letter D", "L", "Letters", 1, 10, 5),
		_make_quest("L005", "Letter E Explorer", "Find and trace the letter E", "L", "Letters", 1, 10, 5),
		_make_quest("L010", "Alphabet Song", "Sing the alphabet song", "L", "Letters", 1, 12, 6),
		_make_quest("L020", "Cat Says...", "What sound does C-A-T make?", "L", "Phonics", 1, 12, 6),
		_make_quest("L021", "Dog Says...", "What sound does D-O-G make?", "L", "Phonics", 1, 12, 6),
		_make_quest("L022", "Sun Sounds", "What sound does S-U-N make?", "L", "Phonics", 1, 12, 6),
		_make_quest("L023", "Bat Sounds", "What sound does B-A-T make?", "L", "Phonics", 1, 12, 6),
		_make_quest("L024", "Hat Sounds", "What sound does H-A-T make?", "L", "Phonics", 1, 12, 6),
		_make_quest("L030", "Sight Word: THE", "Read the word THE", "L", "Sight Words", 1, 15, 8),
		_make_quest("L031", "Sight Word: AND", "Read the word AND", "L", "Sight Words", 1, 15, 8),
		_make_quest("L032", "Sight Word: IS", "Read the word IS", "L", "Sight Words", 1, 15, 8),
		_make_quest("L033", "Sight Word: IT", "Read the word IT", "L", "Sight Words", 1, 15, 8),
		_make_quest("L034", "Sight Word: YOU", "Read the word YOU", "L", "Sight Words", 1, 15, 8),
		_make_quest("L040", "Rhyme Time: Cat", "Find words that rhyme with CAT", "L", "Rhyming", 1, 12, 6),
		_make_quest("L041", "Rhyme Time: Dog", "Find words that rhyme with DOG", "L", "Rhyming", 1, 12, 6),
		_make_quest("L042", "Rhyme Time: Fun", "Find words that rhyme with FUN", "L", "Rhyming", 1, 12, 6),
		_make_routine_quest("L050", "Story Time", "Listen to a short story", "L", "Reading", 1, 15, 8, "parent", "input_boolean.storytime_confirmed", false),
	])

	# === MATHEMATICS (M) - Numerius the Wizard ===
	all_quests.append_array([
		_make_quest("M001", "Count to 5", "Count objects from 1 to 5", "M", "Counting", 1, 10, 5),
		_make_quest("M002", "Count to 10", "Count objects from 1 to 10", "M", "Counting", 1, 12, 6),
		_make_quest("M003", "Count Backwards", "Count from 5 to 1", "M", "Counting", 1, 12, 6),
		_make_quest("M004", "Skip Count 2s", "Count by 2s: 2, 4, 6, 8, 10", "M", "Counting", 1, 15, 8),
		_make_quest("M005", "Find the Number", "Point to the number 7", "M", "Counting", 1, 10, 5),
		_make_quest("M010", "1 + 1 = ?", "Solve: One plus one equals?", "M", "Addition", 1, 12, 6),
		_make_quest("M011", "2 + 1 = ?", "Solve: Two plus one equals?", "M", "Addition", 1, 12, 6),
		_make_quest("M012", "2 + 2 = ?", "Solve: Two plus two equals?", "M", "Addition", 1, 12, 6),
		_make_quest("M013", "3 + 2 = ?", "Solve: Three plus two equals?", "M", "Addition", 1, 14, 7),
		_make_quest("M014", "4 + 1 = ?", "Solve: Four plus one equals?", "M", "Addition", 1, 14, 7),
		_make_quest("M020", "3 - 1 = ?", "Solve: Three minus one equals?", "M", "Subtraction", 1, 12, 6),
		_make_quest("M021", "4 - 2 = ?", "Solve: Four minus two equals?", "M", "Subtraction", 1, 12, 6),
		_make_quest("M022", "5 - 1 = ?", "Solve: Five minus one equals?", "M", "Subtraction", 1, 14, 7),
		_make_quest("M023", "5 - 3 = ?", "Solve: Five minus three equals?", "M", "Subtraction", 1, 14, 7),
		_make_quest("M024", "4 - 4 = ?", "Solve: Four minus four equals?", "M", "Subtraction", 1, 12, 6),
		_make_quest("M030", "Circle Hunt", "Find all the circles", "M", "Shapes", 1, 12, 6),
		_make_quest("M031", "Square Search", "Find all the squares", "M", "Shapes", 1, 12, 6),
		_make_quest("M032", "Triangle Trek", "Find all the triangles", "M", "Shapes", 1, 12, 6),
		_make_quest("M040", "Apple Problem", "If you have 2 apples and get 1 more, how many?", "M", "Word Problems", 1, 15, 8),
		_make_quest("M041", "Cookie Problem", "You have 3 cookies and eat 1, how many left?", "M", "Word Problems", 1, 15, 8),
		_make_quest("M050", "What Comes Next?", "Complete the pattern: 1, 2, 3, ?", "M", "Patterns", 1, 12, 6),
		_make_quest("M051", "Color Pattern", "Red, Blue, Red, Blue, ?", "M", "Patterns", 1, 12, 6),
	])

	# === PHYSICAL FITNESS (PF) - Titan the Champion ===
	all_quests.append_array([
		_make_quest("PF001", "5 Jumping Jacks", "Do 5 jumping jacks", "PF", "Jumping", 1, 10, 5),
		_make_quest("PF002", "10 Jumping Jacks", "Do 10 jumping jacks", "PF", "Jumping", 1, 15, 8),
		_make_quest("PF003", "Jump High!", "Jump as high as you can 5 times", "PF", "Jumping", 1, 12, 6),
		_make_quest("PF004", "Bunny Hops", "Do 10 bunny hops", "PF", "Jumping", 1, 12, 6),
		_make_routine_quest("PF010", "Touch Your Toes", "Bend down and touch your toes", "PF", "Stretching", 1, 10, 5, "motion", "binary_sensor.living_room_motion", false),
		_make_quest("PF011", "Reach for Sky", "Stretch arms up high for 10 seconds", "PF", "Stretching", 1, 10, 5),
		_make_quest("PF012", "Arm Circles", "Do 10 arm circles", "PF", "Stretching", 1, 12, 6),
		_make_quest("PF020", "Run in Place", "Run in place for 30 seconds", "PF", "Running", 1, 12, 6),
		_make_quest("PF021", "Speed Walk", "Walk fast around the room", "PF", "Running", 1, 10, 5),
		_make_quest("PF030", "Balance Challenge", "Stand on one foot for 5 seconds", "PF", "Balance", 1, 12, 6),
		_make_quest("PF031", "Tightrope Walk", "Walk in a straight line heel-to-toe", "PF", "Balance", 1, 14, 7),
		_make_quest("PF040", "5 Squats", "Do 5 squats", "PF", "Strength", 1, 12, 6),
		_make_quest("PF041", "Wall Push", "Push against wall 5 times", "PF", "Strength", 1, 12, 6),
		_make_quest("PF050", "Dance Time!", "Dance to music for 1 minute", "PF", "Dance", 1, 15, 8),
	])

	# === MONEY & RESPONSIBILITY (MR) - Goldsworth the Treasurer ===
	all_quests.append_array([
		_make_coin_quest("MR001", "Coin Collector", "Collect 3 coins", "MR", "Collecting", 1, 15, 10, 3),
		_make_coin_quest("MR002", "Treasure Hunter", "Collect 5 coins", "MR", "Collecting", 1, 20, 15, 5),
		_make_coin_quest("MR003", "Gold Rush", "Collect 10 coins", "MR", "Collecting", 2, 30, 20, 10),
		_make_quest("MR010", "Penny Power", "Identify a penny", "MR", "Coin Recognition", 1, 12, 6),
		_make_quest("MR011", "Nickel Knowledge", "Identify a nickel", "MR", "Coin Recognition", 1, 12, 6),
		_make_quest("MR012", "Dime Detective", "Identify a dime", "MR", "Coin Recognition", 1, 14, 7),
		_make_quest("MR013", "Quarter Quest", "Identify a quarter", "MR", "Coin Recognition", 1, 14, 7),
		_make_quest("MR020", "Count 5 Pennies", "Count 5 pennies = how many cents?", "MR", "Counting Money", 1, 15, 8),
		_make_quest("MR021", "Nickel Value", "1 nickel = how many cents?", "MR", "Counting Money", 1, 15, 8),
		_make_quest("MR030", "Piggy Bank Deposit", "Put coins in the piggy bank", "MR", "Saving", 1, 12, 6),
		_make_quest("MR031", "Save for Later", "Talk about why we save money", "MR", "Saving", 1, 12, 6),
	])

	# === SCIENCE (S) - Nova the Explorer ===
	all_quests.append_array([
		_make_quest("S001", "Weather Watch", "Look outside - is it sunny or cloudy?", "S", "Weather", 1, 10, 5),
		_make_quest("S002", "Hot or Cold?", "Is today hot or cold?", "S", "Weather", 1, 10, 5),
		_make_quest("S003", "Rain Check", "Is it raining outside?", "S", "Weather", 1, 10, 5),
		_make_quest("S010", "Plant Parts", "Point to a leaf and a stem", "S", "Plants", 1, 12, 6),
		_make_quest("S011", "Flower Colors", "Name 3 flower colors", "S", "Plants", 1, 12, 6),
		_make_quest("S012", "Tree Tall", "Is a tree taller than you?", "S", "Plants", 1, 10, 5),
		_make_quest("S020", "Animal Sounds", "Make 3 different animal sounds", "S", "Animals", 1, 10, 5),
		_make_quest("S021", "Pet or Wild?", "Is a dog a pet or wild animal?", "S", "Animals", 1, 12, 6),
		_make_quest("S022", "Animal Legs", "How many legs does a cat have?", "S", "Animals", 1, 12, 6),
		_make_quest("S030", "Color Mixing", "Mix red and blue - what color?", "S", "Experiments", 1, 15, 8),
		_make_quest("S031", "Sink or Float", "Will a rock sink or float?", "S", "Experiments", 1, 15, 8),
		_make_quest("S032", "Magnet Magic", "What does a magnet stick to?", "S", "Experiments", 1, 15, 8),
		_make_quest("S040", "Day and Night", "Why is it dark at night?", "S", "Space", 1, 15, 8),
		_make_quest("S041", "Moon Shapes", "The moon changes shape!", "S", "Space", 1, 15, 8),
	])

	# === TECHNOLOGY (T) - Circuit the Robot ===
	all_quests.append_array([
		_make_quest("T001", "Power Button", "Find the power button on a device", "T", "Device Basics", 1, 10, 5),
		_make_quest("T002", "Volume Control", "Make the sound louder and quieter", "T", "Device Basics", 1, 12, 6),
		_make_quest("T003", "Screen Touch", "Tap the screen gently", "T", "Device Basics", 1, 10, 5),
		_make_quest("T010", "Find Letters", "Find the letters A, B, C on keyboard", "T", "Typing", 1, 12, 6),
		_make_quest("T011", "Spacebar Jump", "Press the big spacebar", "T", "Typing", 1, 10, 5),
		_make_quest("T012", "Type Your Name", "Type the first letter of your name", "T", "Typing", 1, 15, 8),
		_make_quest("T020", "App Launch", "Open an app by tapping its icon", "T", "Navigation", 1, 12, 6),
		_make_quest("T021", "Scroll Up Down", "Scroll up and down on a page", "T", "Navigation", 1, 12, 6),
		_make_quest("T030", "Safe Sites", "Only visit safe websites with help", "T", "Digital Safety", 1, 12, 6),
		_make_quest("T031", "Ask First", "Always ask before downloading", "T", "Digital Safety", 1, 12, 6),
	])

	# === HISTORY & CULTURE (H) - Elder Chronos ===
	all_quests.append_array([
		_make_quest("H001", "Family Tree", "Name 3 family members", "H", "Family", 1, 10, 5),
		_make_quest("H002", "Baby Photos", "Look at your baby pictures", "H", "Family", 1, 12, 6),
		_make_quest("H003", "Grandparent Stories", "Ask about when they were young", "H", "Family", 1, 15, 8),
		_make_quest("H010", "Community Helpers", "Name 3 helpers: doctor, firefighter...", "H", "Community", 1, 12, 6),
		_make_quest("H011", "Mail Carrier", "What does a mail carrier do?", "H", "Community", 1, 12, 6),
		_make_quest("H012", "Teacher Role", "What does your teacher do?", "H", "Community", 1, 12, 6),
		_make_quest("H020", "Birthday Celebration", "When is your birthday?", "H", "Holidays", 1, 10, 5),
		_make_quest("H021", "Holiday Fun", "Name your favorite holiday", "H", "Holidays", 1, 12, 6),
		_make_quest("H030", "Flag Colors", "What colors are on our flag?", "H", "Culture", 1, 12, 6),
		_make_quest("H031", "Hello World", "Say hello in another language", "H", "Culture", 1, 15, 8),
	])

	# === LANGUAGE & COMMUNICATION (LC) - Echo the Parrot ===
	all_quests.append_array([
		_make_quest("LC001", "Good Listening", "Listen to a story without interrupting", "LC", "Listening", 1, 12, 6),
		_make_quest("LC002", "Follow Directions", "Do 2 things: clap then jump", "LC", "Listening", 1, 14, 7),
		_make_quest("LC003", "Sound Hunt", "Listen for 3 sounds around you", "LC", "Listening", 1, 12, 6),
		_make_quest("LC010", "Clear Words", "Say your name clearly", "LC", "Speaking", 1, 10, 5),
		_make_quest("LC011", "Full Sentence", "Say a complete sentence", "LC", "Speaking", 1, 12, 6),
		_make_quest("LC012", "Tell About Day", "Tell what you did today", "LC", "Speaking", 1, 15, 8),
		_make_quest("LC020", "Story Start", "Start a story with 'Once upon a time'", "LC", "Storytelling", 1, 12, 6),
		_make_quest("LC021", "Make Up Story", "Create a short story about an animal", "LC", "Storytelling", 1, 18, 10),
		_make_quest("LC030", "Please & Thanks", "Use please and thank you", "LC", "Manners", 1, 10, 5),
		_make_quest("LC031", "Excuse Me", "Say excuse me politely", "LC", "Manners", 1, 10, 5),
	])

	# === YOGA & MINDFULNESS (YM) - Lotus the Monk ===
	all_quests.append_array([
		_make_quest("YM001", "Mountain Pose", "Stand tall like a mountain", "YM", "Basic Poses", 1, 10, 5),
		_make_quest("YM002", "Tree Pose", "Balance on one foot like a tree", "YM", "Basic Poses", 1, 14, 7),
		_make_quest("YM003", "Cat Pose", "Arch your back like a cat", "YM", "Basic Poses", 1, 12, 6),
		_make_quest("YM004", "Dog Pose", "Downward dog stretch", "YM", "Basic Poses", 1, 12, 6),
		_make_quest("YM010", "Belly Breathing", "Watch your belly rise and fall", "YM", "Breathing", 1, 10, 5),
		_make_quest("YM011", "Bunny Breaths", "Take 3 quick sniffs, 1 long exhale", "YM", "Breathing", 1, 12, 6),
		_make_quest("YM012", "Balloon Breath", "Breathe in big like a balloon", "YM", "Breathing", 1, 10, 5),
		_make_quest("YM020", "Body Scan", "Relax each body part one by one", "YM", "Relaxation", 1, 15, 8),
		_make_quest("YM021", "Starfish Float", "Lie down and relax like a starfish", "YM", "Relaxation", 1, 12, 6),
		_make_quest("YM030", "Mindful Eating", "Eat one bite slowly, notice taste", "YM", "Mindfulness", 1, 15, 8),
	])

	# === GROSS MOTOR SKILLS (GM) - Rex the Athlete ===
	all_quests.append_array([
		_make_quest("GM001", "Big Jumps", "Jump forward 5 times", "GM", "Jumping", 1, 10, 5),
		_make_quest("GM002", "Star Jumps", "Do 5 star jumps (jump spreading arms/legs)", "GM", "Jumping", 1, 12, 6),
		_make_quest("GM003", "Frog Hops", "Hop like a frog 10 times", "GM", "Jumping", 1, 12, 6),
		_make_quest("GM010", "Ball Throw", "Throw a ball to someone", "GM", "Throwing", 1, 12, 6),
		_make_quest("GM011", "Ball Catch", "Catch a ball 3 times", "GM", "Catching", 1, 14, 7),
		_make_quest("GM012", "Roll the Ball", "Roll a ball to a target", "GM", "Throwing", 1, 12, 6),
		_make_quest("GM020", "Climb Up", "Climb up playground stairs", "GM", "Climbing", 1, 12, 6),
		_make_quest("GM021", "Obstacle Course", "Go over, under, and around objects", "GM", "Coordination", 1, 18, 10),
		_make_quest("GM030", "Gallop Horse", "Gallop like a horse", "GM", "Movement", 1, 12, 6),
		_make_quest("GM031", "Skip Along", "Skip across the room", "GM", "Movement", 1, 14, 7),
	])

	# === FINE MOTOR SKILLS (FM) - Patches the Tailor ===
	all_quests.append_array([
		_make_quest("FM001", "Cut Straight", "Cut along a straight line", "FM", "Cutting", 1, 12, 6),
		_make_quest("FM002", "Cut Curves", "Cut along a curved line", "FM", "Cutting", 1, 15, 8),
		_make_quest("FM003", "Tear Paper", "Tear paper into small pieces", "FM", "Cutting", 1, 10, 5),
		_make_quest("FM010", "Trace Shapes", "Trace a circle and square", "FM", "Drawing", 1, 12, 6),
		_make_quest("FM011", "Connect Dots", "Connect the dots to make a picture", "FM", "Drawing", 1, 14, 7),
		_make_quest("FM012", "Write Name", "Write the first letter of your name", "FM", "Writing", 1, 15, 8),
		_make_quest("FM020", "Build Tower", "Stack 6 blocks into a tower", "FM", "Building", 1, 12, 6),
		_make_quest("FM021", "Lego Build", "Build something with Legos", "FM", "Building", 1, 15, 8),
		_make_quest("FM030", "Button Up", "Button 2 buttons", "FM", "Fastening", 1, 14, 7),
		_make_quest("FM031", "Zip It", "Zip up a zipper", "FM", "Fastening", 1, 14, 7),
	])

	# === EMOTIONAL REGULATION (ER) - Harmony the Counselor ===
	all_quests.append_array([
		_make_quest("ER001", "Happy Face", "Show what happy looks like", "ER", "Emotions", 1, 12, 6),
		_make_quest("ER002", "Sad Face", "Show what sad looks like", "ER", "Emotions", 1, 12, 6),
		_make_quest("ER003", "Angry Face", "Show what angry looks like", "ER", "Emotions", 1, 12, 6),
		_make_quest("ER004", "Scared Face", "Show what scared looks like", "ER", "Emotions", 1, 12, 6),
		_make_quest("ER005", "Surprised Face", "Show what surprised looks like", "ER", "Emotions", 1, 12, 6),
		_make_quest("ER010", "Deep Breaths", "Take 3 deep breaths", "ER", "Calming", 1, 10, 5),
		_make_quest("ER011", "Count to 10", "Count to 10 slowly when upset", "ER", "Calming", 1, 12, 6),
		_make_quest("ER012", "Squeeze and Release", "Squeeze fists tight, then let go", "ER", "Calming", 1, 12, 6),
		_make_quest("ER020", "Frustration Station", "What do you do when frustrated?", "ER", "Coping", 1, 15, 8),
		_make_quest("ER021", "Calm Corner", "Go to your calm spot for 1 minute", "ER", "Coping", 1, 12, 6),
	])

	# === SOCIAL SKILLS (SS) - Buddy the Friend ===
	all_quests.append_array([
		_make_quest("SS001", "Take Turns", "Take turns with a toy or game", "SS", "Taking Turns", 1, 12, 6),
		_make_quest("SS002", "Wait Patiently", "Wait your turn without complaining", "SS", "Taking Turns", 1, 14, 7),
		_make_quest("SS010", "Share a Toy", "Share a toy with someone", "SS", "Sharing", 1, 12, 6),
		_make_quest("SS011", "Share Snack", "Offer to share your snack", "SS", "Sharing", 1, 14, 7),
		_make_quest("SS020", "Say Hi", "Say hi to someone new", "SS", "Making Friends", 1, 10, 5),
		_make_quest("SS021", "Ask to Play", "Ask someone to play with you", "SS", "Making Friends", 1, 14, 7),
		_make_quest("SS022", "Learn Name", "Learn someone's name", "SS", "Making Friends", 1, 12, 6),
		_make_quest("SS030", "Kind Words", "Say something kind to someone", "SS", "Kindness", 1, 12, 6),
		_make_quest("SS031", "Help Out", "Help someone who needs it", "SS", "Kindness", 1, 15, 8),
		_make_quest("SS040", "Sorry Says", "Apologize if you hurt someone", "SS", "Conflict", 1, 14, 7),
	])

	# === SELF-CARE & HYGIENE (SC) - Sparkle the Hygienist ===
	all_quests.append_array([
		_make_routine_quest("SC001", "Brush Teeth AM", "Brush teeth in the morning", "SC", "Teeth", 1, 10, 5, "motion", "binary_sensor.bathroom_motion", true),
		_make_routine_quest("SC002", "Brush Teeth PM", "Brush teeth before bed", "SC", "Teeth", 1, 10, 5, "motion", "binary_sensor.bathroom_motion", true),
		_make_quest("SC003", "Brush Time", "Brush for 2 minutes", "SC", "Teeth", 1, 12, 6),
		_make_quest("SC010", "Wash Hands", "Wash hands with soap", "SC", "Washing", 1, 10, 5),
		_make_quest("SC011", "Face Wash", "Wash your face gently", "SC", "Washing", 1, 12, 6),
		_make_routine_quest("SC012", "Bath Time", "Take a bath or shower", "SC", "Washing", 1, 12, 6, "motion", "binary_sensor.bathroom_motion", true),
		_make_quest("SC020", "Get Dressed", "Put on your own clothes", "SC", "Dressing", 1, 12, 6),
		_make_quest("SC021", "Shoes On", "Put on your shoes by yourself", "SC", "Dressing", 1, 12, 6),
		_make_quest("SC030", "Healthy Snack", "Choose a healthy snack", "SC", "Nutrition", 1, 12, 6),
		_make_quest("SC031", "Drink Water", "Drink a glass of water", "SC", "Nutrition", 1, 10, 5),
	])

	# === MEDITATION & MINDFULNESS (MM) - Zen Master ===
	all_quests.append_array([
		_make_routine_quest("MM001", "Quiet Time", "Sit quietly for 30 seconds", "MM", "Stillness", 1, 10, 5, "timer", "sensor.meditation_timer", false),
		_make_quest("MM002", "Quiet Minute", "Sit quietly for 1 minute", "MM", "Stillness", 1, 14, 7),
		_make_quest("MM010", "Guided Journey", "Listen to a guided meditation", "MM", "Guided", 1, 15, 8),
		_make_quest("MM011", "Cloud Watching", "Watch clouds and describe shapes", "MM", "Guided", 1, 12, 6),
		_make_quest("MM020", "Focus Object", "Focus on one object for 30 seconds", "MM", "Focus", 1, 12, 6),
		_make_quest("MM021", "Sound Focus", "Listen to one sound carefully", "MM", "Focus", 1, 12, 6),
		_make_quest("MM030", "Gratitude", "Name 3 things you're thankful for", "MM", "Gratitude", 1, 12, 6),
		_make_quest("MM031", "Thank Someone", "Thank someone for something specific", "MM", "Gratitude", 1, 14, 7),
		_make_quest("MM040", "Body Feelings", "Notice how your body feels right now", "MM", "Awareness", 1, 12, 6),
		_make_quest("MM041", "Emotion Check", "How are you feeling right now?", "MM", "Awareness", 1, 10, 5),
	])

	# === HOUSEHOLD SKILLS (HS) - Home Helper ===
	all_quests.append_array([
		_make_routine_quest("HS001", "Toy Pickup", "Put away 5 toys", "HS", "Tidying", 1, 10, 5, "motion", "binary_sensor.bedroom_motion", true),
		_make_quest("HS002", "Room Check", "Make sure nothing is on the floor", "HS", "Tidying", 1, 12, 6),
		_make_quest("HS003", "Book Shelf", "Put books on the shelf", "HS", "Tidying", 1, 12, 6),
		_make_routine_quest("HS010", "Make Bed", "Pull up covers on your bed", "HS", "Bed Making", 1, 12, 6, "motion", "binary_sensor.bedroom_motion", true),
		_make_quest("HS011", "Pillow Place", "Put pillow at head of bed", "HS", "Bed Making", 1, 10, 5),
		_make_quest("HS020", "Wipe Table", "Wipe the table with a cloth", "HS", "Cleaning", 1, 12, 6),
		_make_quest("HS021", "Dust Buster", "Dust a surface gently", "HS", "Cleaning", 1, 14, 7),
		_make_quest("HS030", "Set Table", "Put plates and forks on table", "HS", "Kitchen", 1, 15, 8),
		_make_quest("HS031", "Clear Plate", "Take your plate to the sink", "HS", "Kitchen", 1, 10, 5),
		_make_quest("HS040", "Sort Laundry", "Put clothes in the right pile", "HS", "Laundry", 1, 12, 6),
	])

	# === SAFETY & AWARENESS (SA) - Guardian Shield ===
	all_quests.append_array([
		_make_quest("SA001", "Hot Stove", "Never touch the hot stove!", "SA", "Home Safety", 1, 10, 5),
		_make_quest("SA002", "Outlet Safety", "Don't put things in outlets", "SA", "Home Safety", 1, 10, 5),
		_make_quest("SA003", "Sharp Objects", "Ask before using scissors", "SA", "Home Safety", 1, 12, 6),
		_make_quest("SA010", "Look Both Ways", "Look left-right before crossing", "SA", "Street Safety", 1, 12, 6),
		_make_quest("SA011", "Hold Hands", "Hold an adult's hand near traffic", "SA", "Street Safety", 1, 10, 5),
		_make_quest("SA012", "Sidewalk Walk", "Walk on the sidewalk, not street", "SA", "Street Safety", 1, 10, 5),
		_make_quest("SA020", "Stranger Rules", "Don't go with strangers", "SA", "Stranger Safety", 1, 12, 6),
		_make_quest("SA021", "Tell an Adult", "Tell an adult if scared", "SA", "Stranger Safety", 1, 12, 6),
		_make_quest("SA030", "911 Emergency", "Know when to call 911", "SA", "Emergency", 1, 15, 8),
		_make_quest("SA031", "Fire Drill", "Practice fire escape route", "SA", "Emergency", 1, 15, 8),
	])

	# === TIME MANAGEMENT (TM) - Clocksworth ===
	all_quests.append_array([
		_make_quest("TM001", "Morning Routine", "Do wake up routine in order", "TM", "Routines", 1, 12, 6),
		_make_quest("TM002", "Bedtime Routine", "Do bedtime routine in order", "TM", "Routines", 1, 12, 6),
		_make_quest("TM003", "After School", "Know what to do after school", "TM", "Routines", 1, 12, 6),
		_make_quest("TM010", "Clock Numbers", "Name the numbers on a clock", "TM", "Telling Time", 1, 12, 6),
		_make_quest("TM011", "Hour Hand", "Point to the hour hand", "TM", "Telling Time", 1, 14, 7),
		_make_quest("TM012", "O'Clock Time", "What time is it when hand is on 3?", "TM", "Telling Time", 1, 15, 8),
		_make_quest("TM020", "First Then", "First brush teeth, then get dressed", "TM", "Sequencing", 1, 12, 6),
		_make_quest("TM021", "Before After", "What do you do before dinner?", "TM", "Sequencing", 1, 14, 7),
		_make_quest("TM030", "Timer Challenge", "Finish task before timer beeps", "TM", "Time Limits", 1, 15, 8),
		_make_quest("TM031", "Quick Clean", "Clean up in 2 minutes", "TM", "Time Limits", 1, 15, 8),
	])

	# === VISUAL ARTS (VA) - Palette the Artist ===
	all_quests.append_array([
		_make_quest("VA001", "Rainbow Colors", "Name all rainbow colors", "VA", "Colors", 1, 12, 6),
		_make_quest("VA002", "Mix Colors", "What do red + yellow make?", "VA", "Colors", 1, 14, 7),
		_make_quest("VA003", "Color Hunt", "Find 5 blue things", "VA", "Colors", 1, 12, 6),
		_make_quest("VA010", "Draw Circle", "Draw a circle on paper", "VA", "Drawing", 1, 10, 5),
		_make_quest("VA011", "Draw Square", "Draw a square on paper", "VA", "Drawing", 1, 10, 5),
		_make_quest("VA012", "Draw House", "Draw a simple house", "VA", "Drawing", 1, 15, 8),
		_make_quest("VA013", "Draw Person", "Draw a person with head and body", "VA", "Drawing", 1, 15, 8),
		_make_quest("VA020", "Color Inside", "Color inside the lines", "VA", "Coloring", 1, 12, 6),
		_make_quest("VA021", "Color Picture", "Color a whole picture", "VA", "Coloring", 1, 15, 8),
		_make_quest("VA030", "Paper Craft", "Make something from paper", "VA", "Crafts", 1, 15, 8),
	])

	# === MUSIC & PERFORMING ARTS (MP) - Melody the Musician ===
	all_quests.append_array([
		_make_quest("MP001", "Sing ABC", "Sing the ABC song", "MP", "Singing", 1, 10, 5),
		_make_quest("MP002", "Favorite Song", "Sing your favorite song", "MP", "Singing", 1, 12, 6),
		_make_quest("MP003", "Silly Voice", "Sing in a silly voice", "MP", "Singing", 1, 12, 6),
		_make_quest("MP010", "Clap Beat", "Clap along to the beat", "MP", "Rhythm", 1, 10, 5),
		_make_quest("MP011", "Stomp Rhythm", "Stomp your feet to music", "MP", "Rhythm", 1, 12, 6),
		_make_quest("MP012", "Pattern Clap", "Clap: slow-slow-fast-fast", "MP", "Rhythm", 1, 14, 7),
		_make_quest("MP020", "Shake Maracas", "Shake maracas to music", "MP", "Instruments", 1, 12, 6),
		_make_quest("MP021", "Drum Time", "Tap a drum or pot with rhythm", "MP", "Instruments", 1, 12, 6),
		_make_quest("MP030", "Dance Free", "Dance freely to music", "MP", "Dance", 1, 10, 5),
		_make_quest("MP031", "Dance Freeze", "Dance and freeze when music stops", "MP", "Dance", 1, 14, 7),
		_make_quest("MP040", "Act Animal", "Act like your favorite animal", "MP", "Acting", 1, 12, 6),
		_make_quest("MP041", "Pretend Play", "Pretend to be a character", "MP", "Acting", 1, 12, 6),
	])

	for quest in all_quests:
		quest_database[quest.quest_id] = quest


func _make_quest(id: String, name: String, desc: String, cat: String, topic: String, diff: int, xp: int, gold: int, prereqs: Array = []) -> Resource:
	var quest := QuestRes.new()
	quest.quest_id = id
	quest.quest_name = name
	quest.description = desc
	quest.category = cat
	quest.topic = topic
	quest.difficulty = diff
	quest.base_xp = xp
	quest.base_gold = gold
	quest.prerequisites = prereqs
	quest.objectives = [{"type": "complete", "target": 1, "description": desc}]
	return quest


## Create a routine quest with Smart Home Integration properties
func _make_routine_quest(id: String, name: String, desc: String, cat: String, topic: String, diff: int, xp: int, gold: int, verification: String, sensor: String, lockout: bool = true, prereqs: Array = []) -> Resource:
	var quest := _make_quest(id, name, desc, cat, topic, diff, xp, gold, prereqs)
	quest.verification_method = verification
	quest.ha_sensor = sensor
	quest.is_routine_quest = true
	quest.lockout_on_skip = lockout
	return quest


func _make_coin_quest(id: String, name: String, desc: String, cat: String, topic: String, diff: int, xp: int, gold_reward: int, coin_target: int, prereqs: Array = []) -> Resource:
	var quest := QuestRes.new()
	quest.quest_id = id
	quest.quest_name = name
	quest.description = desc
	quest.category = cat
	quest.topic = topic
	quest.difficulty = diff
	quest.base_xp = xp
	quest.base_gold = gold_reward
	quest.prerequisites = prereqs
	quest.objectives = [{"type": "collect_coin", "target": coin_target, "description": "Collect %d coins" % coin_target}]
	return quest


## Generate daily quests for all categories
func generate_daily_quests() -> void:
	daily_quests.clear()
	var player_level: int = GameManager.player_data.level if GameManager else 1

	# All 20 categories from QUEST_CATEGORY_MASTER.md
	var categories := [
		"L",   # Literacy
		"M",   # Mathematics
		"S",   # Science
		"T",   # Technology
		"H",   # History & Culture
		"LC",  # Language & Communication
		"PF",  # Physical Fitness
		"YM",  # Yoga & Mindfulness
		"GM",  # Gross Motor Skills
		"FM",  # Fine Motor Skills
		"ER",  # Emotional Regulation
		"SS",  # Social Skills
		"SC",  # Self-Care & Hygiene
		"MM",  # Meditation & Mindfulness
		"HS",  # Household Skills
		"SA",  # Safety & Awareness
		"MR",  # Money & Responsibility
		"TM",  # Time Management
		"VA",  # Visual Arts
		"MP",  # Music & Performing Arts
	]

	for category in categories:
		daily_quests[category] = _generate_quests_for_category(category, player_level)

	emit_signal("daily_quests_generated", current_date)
	print("[QuestManager] Generated daily quests for %s: %d categories" % [current_date, categories.size()])


func _generate_quests_for_category(category: String, player_level: int) -> Array[String]:
	var available: Array[String] = []
	var topics_used: Dictionary = {}

	# Get all quests for this category
	for quest_id in quest_database:
		var quest: Resource = quest_database[quest_id]
		if quest.category != category:
			continue

		# Skip if too hard
		var understanding := get_understanding_score(category, quest.topic)
		var adjusted_difficulty := _get_adjusted_difficulty(quest.difficulty, understanding)
		if adjusted_difficulty > player_level + 1:
			continue

		# Prefer variety of topics
		var topic_count: int = topics_used.get(quest.topic, 0)
		if topic_count < 2:  # Max 2 quests per topic per day
			available.append(quest_id)
			topics_used[quest.topic] = topic_count + 1

	# Shuffle and pick up to DAILY_QUESTS_PER_CATEGORY
	available.shuffle()
	var result: Array[String] = []
	for i in range(min(available.size(), DAILY_QUESTS_PER_CATEGORY)):
		result.append(available[i])

	return result


func _get_adjusted_difficulty(base_difficulty: int, understanding: float) -> int:
	# Lower understanding = harder effective difficulty
	# Higher understanding = player is ready for harder content
	if understanding >= 0.9:
		return base_difficulty  # Ready for this level
	elif understanding >= 0.7:
		return base_difficulty  # Comfortable
	elif understanding >= 0.5:
		return base_difficulty + 1  # Slightly challenging
	else:
		return base_difficulty + 2  # May be too hard


## Get daily quests for a specific category
func get_daily_quests_for_category(category: String) -> Array[String]:
	_check_daily_refresh()
	return daily_quests.get(category, [])


## Get active quests for a specific category
func get_active_quests_for_category(category: String) -> Array[String]:
	var result: Array[String] = []
	for quest_id in active_quests:
		var quest = get_quest(quest_id)
		if quest and quest.category == category:
			result.append(quest_id)
	return result


## Get understanding score for a category/topic (0.0 to 1.0)
func get_understanding_score(category: String, topic: String) -> float:
	if not category in performance_data:
		return 0.5  # Default starting understanding
	if not topic in performance_data[category]:
		return 0.5
	return performance_data[category][topic].get("understanding", 0.5)


## Update performance after quest completion
func _update_performance(quest_id: String, success: bool) -> void:
	var quest = get_quest(quest_id)
	if not quest:
		return

	var category: String = quest.category
	var topic: String = quest.topic

	if not category in performance_data:
		performance_data[category] = {}
	if not topic in performance_data[category]:
		performance_data[category][topic] = {
			"attempts": 0,
			"successes": 0,
			"understanding": 0.5
		}

	var data: Dictionary = performance_data[category][topic]
	data.attempts += 1
	if success:
		data.successes += 1

	# Calculate new understanding score (weighted moving average)
	var new_score: float
	if data.attempts >= 5:
		# After enough attempts, use success ratio
		new_score = float(data.successes) / float(data.attempts)
	else:
		# Early on, blend with default
		var ratio := float(data.successes) / float(data.attempts)
		new_score = lerp(0.5, ratio, float(data.attempts) / 5.0)

	data.understanding = clampf(new_score, MIN_UNDERSTANDING, MAX_UNDERSTANDING)

	emit_signal("understanding_updated", category, topic, data.understanding)
	print("[QuestManager] %s/%s understanding: %.1f%% (%d/%d)" % [
		category, topic, data.understanding * 100, data.successes, data.attempts
	])


func start_quest(quest_id: String) -> bool:
	if quest_id in active_quests:
		return false
	if not quest_id in quest_database:
		return false

	var quest: Resource = quest_database[quest_id]
	var player_level: int = GameManager.player_data.level if GameManager else 1

	if not quest.can_start(player_level, completed_quests):
		return false

	var progress := QuestProgress.new(quest)
	active_quests[quest_id] = progress

	emit_signal("quest_accepted", quest_id)
	EventBus.emit_signal("quest_started", quest_id)
	print("[QuestManager] Started quest: %s (%s)" % [quest_id, quest.topic])
	return true


func update_objective(quest_id: String, objective_idx: int, amount: int = 1) -> void:
	if not quest_id in active_quests:
		return

	var progress: QuestProgress = active_quests[quest_id]
	if objective_idx >= progress.objectives_progress.size():
		return

	progress.objectives_progress[objective_idx] += amount
	var quest := progress.quest
	var target: int = quest.objectives[objective_idx].get("target", 1)
	var current: int = progress.objectives_progress[objective_idx]

	emit_signal("quest_objective_updated", quest_id, objective_idx, current, target)
	EventBus.emit_signal("quest_progress", quest_id, objective_idx, current, target)
	_check_quest_completion(quest_id)


func complete_quest(quest_id: String) -> void:
	if not quest_id in active_quests:
		return

	var progress: QuestProgress = active_quests[quest_id]
	var quest := progress.quest

	var xp: int = quest.get_final_xp(chaos_modifier)
	var gold: int = quest.get_final_gold(chaos_modifier)

	GameManager.add_xp(xp)
	GameManager.add_gold(gold)

	# Track performance (success)
	_update_performance(quest_id, true)

	completed_quests.append(quest_id)
	active_quests.erase(quest_id)

	var rewards := {"xp": xp, "gold": gold, "bonus": quest.bonus_rewards}
	emit_signal("quest_completed", quest_id, rewards)
	EventBus.emit_signal("quest_completed", quest_id, rewards)
	print("[QuestManager] Completed: %s (+%d XP, +%d Gold)" % [quest_id, xp, gold])


func _check_quest_completion(quest_id: String) -> void:
	var progress: QuestProgress = active_quests[quest_id]
	var quest := progress.quest
	for i in range(quest.objectives.size()):
		var target: int = quest.objectives[i].get("target", 1)
		if progress.objectives_progress[i] < target:
			return
	# All objectives complete - mark ready for turn-in
	progress.is_complete = true


func fail_quest(quest_id: String) -> void:
	if not quest_id in active_quests:
		return

	# Track performance (failure)
	_update_performance(quest_id, false)

	failed_quests.append(quest_id)
	active_quests.erase(quest_id)
	emit_signal("quest_failed", quest_id)
	EventBus.emit_signal("quest_failed", quest_id)


func set_chaos_modifier(modifier: float) -> void:
	chaos_modifier = clampf(modifier, 0.8, 1.2)


func get_quest(quest_id: String) -> Resource:
	return quest_database.get(quest_id, null)


## Manually mark a quest's objectives as complete (for parent confirmation)
func mark_quest_complete(quest_id: String) -> void:
	if not quest_id in active_quests:
		push_warning("[QuestManager] Cannot complete - quest not active: %s" % quest_id)
		return

	var progress: QuestProgress = active_quests[quest_id]
	var quest := progress.quest

	# Set all objectives to their target values
	for i in range(quest.objectives.size()):
		var target: int = quest.objectives[i].get("target", 1)
		progress.objectives_progress[i] = target
		emit_signal("quest_objective_updated", quest_id, i, target, target)

	progress.is_complete = true
	complete_quest(quest_id)


func get_progress(quest_id: String) -> QuestProgress:
	return active_quests.get(quest_id, null)


func _on_quest_started(quest_id: String) -> void:
	if not quest_id in active_quests and quest_id in quest_database:
		start_quest(quest_id)


func _on_quest_offered(quest_id: String) -> void:
	if quest_id in quest_database:
		start_quest(quest_id)


func _on_collectible_picked(item_type: String, amount: int) -> void:
	# Update any active quests that track this collectible
	if item_type == "coin":
		for quest_id in active_quests:
			var progress: QuestProgress = active_quests[quest_id]
			var quest := progress.quest
			# Check each objective for collect_coin type
			for i in range(quest.objectives.size()):
				var obj: Dictionary = quest.objectives[i]
				if obj.get("type") == "collect_coin":
					update_objective(quest_id, i, amount)
					print("[QuestManager] Updated coin objective for %s: +%d" % [quest_id, amount])


# Hardware status tracking for SensorManager integration
var category_hardware_status: Dictionary = {}


## Receive hardware availability status from SensorManager
func set_category_hardware_status(status: Dictionary) -> void:
	category_hardware_status = status
	print("[QuestManager] Hardware status updated: %d categories checked" % status.size())


## Check if a category has required hardware available
func is_category_hardware_available(category: String) -> bool:
	if category_hardware_status.is_empty():
		return true  # Assume available if not yet checked
	return category_hardware_status.get(category, true)


## Get available daily quests filtered by hardware availability
func get_available_daily_quests_for_category(category: String) -> Array[String]:
	if not is_category_hardware_available(category):
		return []
	return get_daily_quests_for_category(category)
