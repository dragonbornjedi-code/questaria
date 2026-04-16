extends CharacterBody3D
class_name CompanionSparky

## Sparky - Dragon Hatchling Companion
## Abilities: fire_encouragement, glow, celebrate
## Generated: 2025-12-27T14:22:54.288819

signal companion_spoke(message: String)
signal ability_used(ability_name: String)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Sparky"
@export var companion_type: String = "Dragon Hatchling"
@export var evolution_level: int = 1
@export var max_evolution: int = 3

@export_group("Following")
@export var follow_speed: float = 5.0
@export var follow_distance: float = 2.0
@export var bob_amplitude: float = 0.2
@export var bob_frequency: float = 2.0

@export_group("Personality")
@export var encouragement_messages: Array[String] = [
    "You can do it!",
    "I believe in you!",
    "You're doing great!",
    "Keep going, hero!",
    "That was amazing!"
]

var player: Node3D = null
var experience: int = 0
var exp_to_evolve: int = 100
var bob_time: float = 0.0
var current_emotion: String = "happy"

@onready var particles: GPUParticles3D = $Particles if has_node("Particles") else null
@onready var animation_player: AnimationPlayer = $AnimationPlayer if has_node("AnimationPlayer") else null

func _ready() -> void:
    add_to_group("companions")
    _find_player()
    print("[Companion] %s is ready to help!" % companion_name)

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
    _do_idle_bob(delta)

func _follow_player(delta: float) -> void:
    var target_pos := player.global_position + Vector3(-1, 1, -1)
    var distance := global_position.distance_to(target_pos)

    if distance > follow_distance:
        var direction := (target_pos - global_position).normalized()
        velocity = direction * follow_speed
        move_and_slide()
    else:
        velocity = Vector3.ZERO

func _do_idle_bob(delta: float) -> void:
    bob_time += delta * bob_frequency
    var bob_offset := sin(bob_time) * bob_amplitude
    # Apply to visual representation

func encourage() -> void:
    var message: String = encouragement_messages[randi() % encouragement_messages.size()]
    companion_spoke.emit(message)
    print("[%s] %s" % [companion_name, message])

func celebrate() -> void:
    celebrated.emit()
    if particles:
        particles.emitting = true
    if animation_player:
        animation_player.play("celebrate")
    # Spin and sparkle!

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
        print("[%s] EVOLVED to level %d!" % [companion_name, evolution_level])

func react_to_emotion(emotion: String) -> void:
    current_emotion = emotion
    match emotion:
        "sad", "frustrated", "anxious":
            encourage()
        "happy", "excited":
            celebrate()

func use_ability(ability_name: String) -> void:
    ability_used.emit(ability_name)
    print("[%s] Used ability: %s" % [companion_name, ability_name])
