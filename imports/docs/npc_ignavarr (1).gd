# npc_ignavarr.gd
# Attach to Ignavarr (the Dragon) NPC node
# The main guide who exists in both the game world AND the real room

extends CharacterBody3D

# Node references
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var mesh: MeshInstance3D = $Mesh  # Or $Model depending on your setup

# Voice sync reference (set in editor or find at runtime)
var voice_sync: Node = null

# State
var is_speaking: bool = false
var current_emotion: String = "neutral"

# Animation mapping
var emotion_animations: Dictionary = {
    "neutral": "idle",
    "happy": "happy_idle",
    "speaking": "speaking",
    "excited": "celebrate",
    "encouraging": "encouraging",
    "pointing": "point",
    "quest_announce": "quest_announce",
    "celebrate": "celebrate",
    "reverence": "bow"
}

func _ready():
    # Find VoiceSync node in scene
    voice_sync = get_tree().get_first_node_in_group("voice_sync")
    if voice_sync == null:
        voice_sync = get_node_or_null("/root/Main/VoiceSync")

    # Start with idle animation
    if animation_player:
        animation_player.play("idle")

    print("[Ignavarr] Ready!")


# ============================================
# PUBLIC API
# ============================================

func speak(text: String) -> void:
    """Make Ignavarr speak - voice plays on room speakers too."""
    if voice_sync:
        voice_sync.speak(text, "ignavarr")
    else:
        # Fallback - just animate locally
        _do_speak_animation()


func announce_quest(quest_data: Dictionary) -> void:
    """Grand quest announcement."""
    if voice_sync:
        voice_sync.announce_quest(quest_data)
    _play_emotion("quest_announce")


func celebrate() -> void:
    """Celebration animation and sound."""
    if voice_sync:
        voice_sync.complete_quest({})
    _play_emotion("celebrate")


func point_to_station(station: String) -> void:
    """Point toward a station."""
    if voice_sync:
        voice_sync.guide_to_station(station)
    _play_emotion("pointing")


func encourage() -> void:
    """Encouraging words."""
    if voice_sync:
        voice_sync.encourage()
    _play_emotion("encouraging")


func set_emotion(emotion: String) -> void:
    """Set current emotional state."""
    current_emotion = emotion
    _play_emotion(emotion)


# ============================================
# INTERNAL
# ============================================

func _do_speak_animation() -> void:
    """Play speaking animation with mouth movement."""
    is_speaking = true
    _play_emotion("speaking")

    # Speaking duration (estimate based on text length)
    await get_tree().create_timer(3.0).timeout

    is_speaking = false
    _play_emotion("neutral")


func _play_emotion(emotion: String) -> void:
    """Play animation for emotion."""
    if animation_player == null:
        return

    var anim_name = emotion_animations.get(emotion, "idle")

    if animation_player.has_animation(anim_name):
        animation_player.play(anim_name)
    else:
        # Fallback
        animation_player.play("idle")


# ============================================
# EXAMPLE QUEST DIALOGUE
# ============================================

func quest_intro_literacy() -> void:
    """Example: Introduce a reading quest."""
    speak("A new quest awaits you, young hero!")
    await get_tree().create_timer(4.0).timeout

    speak("Head to the Reading Corner!")
    point_to_station("reading_corner")


func quest_intro_physical() -> void:
    """Example: Introduce a physical quest."""
    speak("Time to train your body, champion!")
    await get_tree().create_timer(4.0).timeout

    speak("To the Exercise Station!")
    point_to_station("exercise_station")


func quest_complete_celebration(xp: int, gold: int) -> void:
    """Example: Celebrate quest completion."""
    celebrate()
    speak("Quest complete! Plus " + str(xp) + " XP and " + str(gold) + " gold!")
