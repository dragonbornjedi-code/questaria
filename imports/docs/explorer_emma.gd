extends CharacterBody3D
class_name NPCExplorerEmma

## Explorer Emma - Curious, adventurous, nature lover
## Category: S
## Specialties: nature, experiments, animals
## Generated: 2025-12-27T14:22:53.206356

signal quest_offered(quest_data: Dictionary)
signal dialogue_started(npc_name: String)
signal dialogue_ended()
signal emotion_detected(emotion: String)

@export_group("NPC Settings")
@export var npc_name: String = "Explorer Emma"
@export var personality: String = "Curious, adventurous, nature lover"
@export var category: String = "S"
@export var is_interactable: bool = true

@export_group("Dialogue")
@export var greeting_happy: String = "Hello there, young hero! You look wonderful today!"
@export var greeting_sad: String = "Hey friend, I notice you seem a bit down. Want to talk?"
@export var greeting_default: String = "Welcome, adventurer! Ready for a quest?"

@export_group("Visual")
@export var idle_animation: String = "idle"
@export var talk_animation: String = "talking"

var current_emotion: String = "neutral"
var player_nearby: bool = false
var is_talking: bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer if has_node("AnimationPlayer") else null
@onready var interaction_area: Area3D = $InteractionArea if has_node("InteractionArea") else null
@onready var speech_bubble: Node3D = $SpeechBubble if has_node("SpeechBubble") else null

func _ready() -> void:
    add_to_group("npcs")
    add_to_group("interactable")
    _setup_interaction_area()
    print("[NPC] %s is ready!" % npc_name)

func _setup_interaction_area() -> void:
    if not interaction_area:
        interaction_area = Area3D.new()
        interaction_area.name = "InteractionArea"
        var collision = CollisionShape3D.new()
        var shape = SphereShape3D.new()
        shape.radius = 2.0
        collision.shape = shape
        interaction_area.add_child(collision)
        add_child(interaction_area)

    interaction_area.body_entered.connect(_on_player_entered)
    interaction_area.body_exited.connect(_on_player_exited)

func _on_player_entered(body: Node3D) -> void:
    if body.is_in_group("player"):
        player_nearby = true
        _show_interaction_prompt()

func _on_player_exited(body: Node3D) -> void:
    if body.is_in_group("player"):
        player_nearby = false
        _hide_interaction_prompt()

func _show_interaction_prompt() -> void:
    # Show "Press E to talk" or similar
    pass

func _hide_interaction_prompt() -> void:
    pass

func interact(player_emotion: String = "neutral") -> void:
    if not is_interactable or is_talking:
        return

    current_emotion = player_emotion
    emotion_detected.emit(player_emotion)
    start_dialogue()

func start_dialogue() -> void:
    is_talking = true
    dialogue_started.emit(npc_name)

    if animation_player:
        animation_player.play(talk_animation)

    var greeting := _get_greeting_for_emotion(current_emotion)
    _display_dialogue(greeting)

func _get_greeting_for_emotion(emotion: String) -> String:
    match emotion:
        "happy", "excited", "joyful":
            return greeting_happy
        "sad", "anxious", "frustrated":
            return greeting_sad
        _:
            return greeting_default

func _display_dialogue(text: String) -> void:
    # Connect to UI system
    print("[%s] %s" % [npc_name, text])

func offer_quest(quest_id: String, quest_data: Dictionary) -> void:
    quest_data["offered_by"] = npc_name
    quest_data["category"] = category
    quest_offered.emit(quest_data)

func end_dialogue() -> void:
    is_talking = false
    dialogue_ended.emit()

    if animation_player:
        animation_player.play(idle_animation)

func get_available_quests() -> Array[Dictionary]:
    # Override in specific NPC classes
    return []

func _process(_delta: float) -> void:
    if player_nearby and not is_talking:
        # Face player
        pass
