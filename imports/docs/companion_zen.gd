extends CharacterBody3D
class_name CompanionZen

## Zen - The Calm Cloud Spirit
## Helps with emotional regulation and mindfulness
## Abilities: breathing exercises, calm aura, emotion sensing

signal companion_spoke(message: String)
signal breathing_started()
signal breathing_completed()
signal calm_aura_activated()
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Zen"
@export var companion_type: String = "Cloud Spirit"
@export var evolution_level: int = 1
@export var max_evolution: int = 3
@export var specialty: String = "Emotional Regulation"

@export_group("Following")
@export var follow_speed: float = 3.0
@export var follow_distance: float = 2.0
@export var float_height: float = 1.2
@export var drift_amount: float = 0.3

@export_group("Breathing Exercises")
@export var breath_in_seconds: float = 4.0
@export var breath_hold_seconds: float = 2.0
@export var breath_out_seconds: float = 4.0

@export_group("Calming Messages")
@export var calm_messages: Array[String] = [
	"Breathe in... breathe out...",
	"You are safe. You are loved.",
	"Let's float together in peace.",
	"Close your eyes and imagine clouds.",
	"Everything is going to be okay."
]

@export var emotion_responses: Dictionary = {
	"anxious": "Let's take some deep breaths together.",
	"frustrated": "It's okay to feel upset. Let's calm down together.",
	"sad": "Zen is here. You don't have to feel sad alone.",
	"angry": "Take a deep breath. Count to 5 with me.",
	"happy": "Your joy makes Zen glow brighter!"
}

var player: Node3D = null
var experience: int = 0
var exp_to_evolve: int = 100
var drift_time: float = 0.0
var is_breathing_exercise: bool = false

@onready var calm_particles: GPUParticles3D = $CalmParticles if has_node("CalmParticles") else null
@onready var glow_light: OmniLight3D = $GlowLight if has_node("GlowLight") else null

func _ready() -> void:
	add_to_group("companions")
	add_to_group("emotional_helpers")
	_find_player()
	print("[Companion] %s floats in peacefully!" % companion_name)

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
	_gentle_drift(delta)

func _follow_player(delta: float) -> void:
	var target_pos := player.global_position + Vector3(-1, float_height, 1)
	var distance := global_position.distance_to(target_pos)
	if distance > follow_distance:
		var direction := (target_pos - global_position).normalized()
		velocity = direction * follow_speed
		move_and_slide()

func _gentle_drift(delta: float) -> void:
	drift_time += delta
	var drift := sin(drift_time) * drift_amount
	# Apply gentle floating motion

func start_breathing_exercise() -> void:
	if is_breathing_exercise:
		return

	is_breathing_exercise = true
	breathing_started.emit()
	companion_spoke.emit("Let's breathe together...")

	# Breathing sequence
	await _breathing_sequence()

func _breathing_sequence() -> void:
	companion_spoke.emit("Breathe IN... 1... 2... 3... 4...")
	await get_tree().create_timer(breath_in_seconds).timeout

	companion_spoke.emit("HOLD... 1... 2...")
	await get_tree().create_timer(breath_hold_seconds).timeout

	companion_spoke.emit("Breathe OUT... 1... 2... 3... 4...")
	await get_tree().create_timer(breath_out_seconds).timeout

	companion_spoke.emit("Great job! Feel better?")
	is_breathing_exercise = false
	breathing_completed.emit()
	add_experience(15)

func activate_calm_aura() -> void:
	calm_aura_activated.emit()
	if calm_particles:
		calm_particles.emitting = true
	if glow_light:
		glow_light.light_energy = 2.0
	companion_spoke.emit("Zen's calm aura surrounds you...")
	add_experience(10)

func speak_calm() -> void:
	var msg: String = calm_messages[randi() % calm_messages.size()]
	companion_spoke.emit(msg)
	print("[%s] %s" % [companion_name, msg])

func celebrate() -> void:
	celebrated.emit()
	companion_spoke.emit("Peace and joy to you!")

func add_experience(amount: int) -> void:
	experience += amount
	if experience >= exp_to_evolve and evolution_level < max_evolution:
		evolution_ready.emit()

func evolve() -> void:
	if evolution_level < max_evolution:
		evolution_level += 1
		experience = 0
		exp_to_evolve = int(exp_to_evolve * 1.4)
		celebrate()
		companion_spoke.emit("Zen grows more peaceful... Level %d!" % evolution_level)

func react_to_emotion(emotion: String) -> void:
	if emotion in emotion_responses:
		companion_spoke.emit(emotion_responses[emotion])
		if emotion in ["anxious", "frustrated", "angry"]:
			start_breathing_exercise()
		elif emotion == "happy":
			celebrate()
