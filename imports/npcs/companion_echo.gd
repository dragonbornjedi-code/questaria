extends CharacterBody3D
class_name CompanionEcho

## Echo - The Parrot Learning Buddy
## Helps with literacy and language learning
## Abilities: repeat words, teach phonics, celebrate reading

signal companion_spoke(message: String)
signal word_repeated(word: String)
signal phonics_taught(sound: String)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Echo"
@export var companion_type: String = "Learning Parrot"
@export var evolution_level: int = 1
@export var max_evolution: int = 3
@export var specialty: String = "Literacy"

@export_group("Following")
@export var follow_speed: float = 4.5
@export var follow_distance: float = 1.8
@export var hover_height: float = 1.5
@export var wing_flap_speed: float = 8.0

@export_group("Vocabulary")
@export var known_words: Array[String] = ["hello", "friend", "great", "amazing", "learn"]
@export var phonics_sounds: Dictionary = {
	"a": "ah - like in apple!",
	"b": "buh - like in ball!",
	"c": "kuh - like in cat!",
	"s": "sss - like a snake!"
}

@export_group("Encouragement")
@export var reading_encouragement: Array[String] = [
	"Great reading!",
	"You said that perfectly!",
	"Echo loves that word!",
	"Say it again, say it again!",
	"You're a word wizard!"
]

var player: Node3D = null
var experience: int = 0
var exp_to_evolve: int = 80
var wing_time: float = 0.0

@onready var particles: GPUParticles3D = $Particles if has_node("Particles") else null

func _ready() -> void:
	add_to_group("companions")
	add_to_group("literacy_helpers")
	_find_player()
	print("[Companion] %s is ready to help you read!" % companion_name)

func _find_player() -> void:
	await get_tree().process_frame
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]

func _physics_process(delta: float) -> void:
	if not player:
		_find_player()
		return
	_follow_player(delta)
	_animate_wings(delta)

func _follow_player(delta: float) -> void:
	var target_pos := player.global_position + Vector3(1.5, hover_height, 0)
	var distance := global_position.distance_to(target_pos)
	if distance > follow_distance:
		var direction := (target_pos - global_position).normalized()
		velocity = direction * follow_speed
		move_and_slide()

func _animate_wings(delta: float) -> void:
	wing_time += delta * wing_flap_speed

func repeat_word(word: String) -> void:
	var clean_word := word.to_lower().strip_edges()
	if clean_word not in known_words:
		known_words.append(clean_word)
	word_repeated.emit(clean_word)
	companion_spoke.emit("%s! %s!" % [clean_word.capitalize(), clean_word.capitalize()])
	add_experience(5)

func teach_phonics(letter: String) -> String:
	var l := letter.to_lower()
	if l in phonics_sounds:
		phonics_taught.emit(l)
		add_experience(10)
		return phonics_sounds[l]
	return "Let's learn that sound together!"

func encourage_reading() -> void:
	var msg: String = reading_encouragement[randi() % reading_encouragement.size()]
	companion_spoke.emit(msg)
	print("[%s] %s" % [companion_name, msg])

func celebrate() -> void:
	celebrated.emit()
	if particles:
		particles.emitting = true
	companion_spoke.emit("SQUAWK! Amazing job!")

func add_experience(amount: int) -> void:
	experience += amount
	if experience >= exp_to_evolve and evolution_level < max_evolution:
		evolution_ready.emit()

func evolve() -> void:
	if evolution_level < max_evolution:
		evolution_level += 1
		experience = 0
		exp_to_evolve = int(exp_to_evolve * 1.5)
		celebrate()
		match evolution_level:
			2:
				companion_spoke.emit("Echo is growing! Now I know MORE words!")
			3:
				companion_spoke.emit("Echo evolved to MASTER READER!")

func react_to_emotion(emotion: String) -> void:
	match emotion:
		"frustrated":
			companion_spoke.emit("Reading is hard sometimes. Echo believes in you!")
		"happy":
			celebrate()
		"sad":
			companion_spoke.emit("Echo is here for you, friend.")
