extends CharacterBody3D
class_name CompanionEcho

## Echo - The Language Parrot Helper
## Helps with pronunciation and communication skills
## Abilities: repeat, pronunciation help, vocabulary building

signal companion_spoke(message: String)
signal word_practiced(word: String, score: float)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Echo"
@export var companion_type: String = "Language Parrot"
@export var evolution_level: int = 1
@export var max_evolution: int = 3
@export var specialty: String = "Communication"

@export_group("Language Abilities")
@export var vocabulary: Array[String] = ["hello", "thank", "please", "help", "friend"]
@export var practice_words: Array[String] = []
@export var pronunciation_threshold: float = 0.7

@export_group("Following")
@export var follow_speed: float = 3.5
@export var follow_distance: float = 2.0
@export var flutter_height: float = 0.3

var player: CharacterBody3D
var is_following: bool = true
var current_word: String = ""
var practice_attempts: int = 0

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var particles: GPUParticles3D = $SpeechParticles

func _ready() -> void:
	add_to_group("companions")
	add_to_group("language_helpers")
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("[CompanionEcho] No player found in group 'player'")
	
	# Connect to language quest events
	if QuestManager:
		QuestManager.quest_accepted.connect(_on_quest_accepted)
	
	print("[CompanionEcho] %s the %s is ready!" % [companion_name, companion_type])

func _physics_process(delta: float) -> void:
	if not player or not is_following:
		return
	
	# Follow with bird-like fluttering
	var direction := player.global_position - global_position
	var distance := direction.length()
	
	if distance > follow_distance:
		direction = direction.normalized()
		velocity = direction * follow_speed
		
		# Add flutter effect
		if is_on_floor():
			velocity.y += flutter_height * sin(Time.get_time_dict().second * 3.0)
		
		move_and_slide()

func _on_quest_accepted(quest_id: String) -> void:
	var quest = QuestManager.get_quest(quest_id)
	if quest and quest.category == "LC":
		companion_spoke("Language quest! I can help with pronunciation!")
		offer_language_help()

func offer_language_help() -> void:
	if evolution_level == 1:
		practice_basic_words()
	elif evolution_level == 2:
		practice_sentences()
	else:
		practice_conversations()

func practice_basic_words() -> void:
	var word := vocabulary[randi() % vocabulary.size()]
	current_word = word
	practice_attempts = 0
	
	companion_spoke("Let's practice saying: %s" % word)
	repeat_word(word)
	start_pronunciation_check(word)

func practice_sentences() -> void:
	var sentences := [
		"Thank you for helping me",
		"Can I have water please",
		"I need help with this",
		"You are my friend"
	]
	var sentence := sentences[randi() % sentences.size()]
	current_word = sentence
	practice_attempts = 0
	
	companion_spoke("Let's practice this sentence: %s" % sentence)
	repeat_word(sentence)
	start_pronunciation_check(sentence)

func practice_conversations() -> void:
	var scenarios := [
		"Ordering food at restaurant",
		"Meeting a new friend",
		" Asking for help",
		"Sharing feelings"
	]
	var scenario := scenarios[randi() % scenarios.size()]
	
	companion_spoke("Let's practice: %s" % scenario)
	offer_scenario_practice(scenario)

func repeat_word(word: String) -> void:
	# Echo speaks the word clearly
	play_animation("speak")
	play_sound("word_" + word.to_lower())
	
	# Visual speech effect
	particles.emitting = true
	await get_tree().create_timer(1.0).timeout
	particles.emitting = false

func start_pronunciation_check(word: String) -> void:
	# In a real implementation, this would listen to player's voice
	# For now, simulate with keyboard input
	companion_spoke("Now you try! Press SPACE when ready.")
	
	# Wait for player response (simulated)
	await get_tree().create_timer(3.0).timeout
	simulate_pronunciation_feedback(word)

func simulate_pronunciation_feedback(word: String) -> void:
	# Simulate pronunciation scoring
	var score := randf_range(0.5, 1.0)
	practice_attempts += 1
	
	if score >= pronunciation_threshold:
		companion_spoke("Great pronunciation! Score: %.1f" % score)
		play_celebration_effect()
		word_practiced.emit(word, score)
	else:
		companion_spoke("Try again! Score: %.1f. Listen carefully..." % score)
		play_encouragement_effect()
		
		if practice_attempts < 3:
			repeat_word(word)
			await get_tree().create_timer(2.0).timeout
			start_pronunciation_check(word)

func offer_scenario_practice(scenario: String) -> void:
	match scenario:
		"Ordering food at restaurant":
			companion_spoke("Let's practice: 'I would like to order please'")
			practice_dialogue_line("I would like to order please")
		"Meeting a new friend":
			companion_spoke("Let's practice: 'Hello, my name is Ezra'")
			practice_dialogue_line("Hello, my name is Ezra")
		" Asking for help":
			companion_spoke("Let's practice: 'Can you help me please?'")
			practice_dialogue_line("Can you help me please?")
		"Sharing feelings":
			companion_spoke("Let's practice: 'I feel happy today'")
			practice_dialogue_line("I feel happy today")

func practice_dialogue_line(line: String) -> void:
	current_word = line
	practice_attempts = 0
	
	companion_spoke("Repeat after me: %s" % line)
	repeat_word(line)
	
	# Simulate practice
	await get_tree().create_timer(2.0).timeout
	simulate_pronunciation_feedback(line)

func play_celebration_effect() -> void:
	particles.emitting = true
	play_animation("celebrate")
	play_sound("pronunciation_success")
	
	# Visual reward
	var star := preload("res://effects/star.tscn").instantiate()
	add_child(star)
	await get_tree().create_timer(2.0).timeout
	star.queue_free()

func play_encouragement_effect() -> void:
	play_animation("encourage")
	play_sound("encouragement")
	
	# Visual encouragement
	var heart := preload("res://effects/heart.tscn").instantiate()
	add_child(heart)
	await get_tree().create_timer(1.5).timeout
	heart.queue_free()

func can_evolve() -> bool:
	return evolution_level < max_evolution

func try_evolve() -> void:
	if not can_evolve():
		return
	
	evolution_level += 1
	companion_spoke("Evolving! Communication circuits enhanced! Level %d!" % evolution_level)
	
	# Unlock new abilities
	match evolution_level:
		2:
			vocabulary.append_array(["beautiful", "wonderful", "amazing", "fantastic"])
			practice_words.append_array(["please", "excuse me", "sorry", "thank you"])
		3:
			vocabulary.append_array(["delicious", "comfortable", "interesting", "adventure"])
			pronunciation_threshold = 0.8
	
	evolution_ready.emit()
	play_evolution_effect()

func play_evolution_effect() -> void:
	particles.emitting = true
	play_animation("evolve")
	play_sound("evolve")
	
	# Visual transformation
	var flash := ColorRect.new()
	flash.color = Color.GREEN
	flash.size = Vector2(8, 8)
	flash.position = Vector2(-4, -4)
	add_child(flash)
	
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 1.0)
	await tween.finished
	flash.queue_free()

func get_vocabulary_size() -> int:
	return vocabulary.size()

func add_new_word(word: String) -> void:
	if not word in vocabulary:
		vocabulary.append(word)
		companion_spoke("New word learned: %s!" % word)
		play_celebration_effect()

func play_animation(anim_name: String) -> void:
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func play_sound(sound_name: String) -> void:
	if audio_player:
		var sound_path := "res://audio/companion/" + sound_name + ".ogg"
		if FileAccess.file_exists(sound_path):
			audio_player.stream = load(sound_path)
			audio_player.play()

func interact() -> void:
	companion_spoke("Hello! I'm %s, your language helper!" % companion_name)
	
	if practice_words.size() > 0:
		companion_spoke("Words we've practiced: %s" % ", ".join(practice_words))
	else:
		offer_language_help()

func help_with_pronunciation(word: String) -> void:
	companion_spoke("Let me help with: %s" % word)
	repeat_word(word)
	
	# Break down word phonetically
	var phonetics := break_into_phonetics(word)
	companion_spoke("Say it like: %s" % phonetics)

func break_into_phonetics(word: String) -> String:
	# Simple phonetic breakdown for common words
	match word.to_lower():
		"hello":
			return "heh-LOH"
		"thank":
			return "TH-ank"
		"please":
			return "PLEEZ"
		"help":
			return "HELP"
		_:
			return word.to_upper()  # Fallback
