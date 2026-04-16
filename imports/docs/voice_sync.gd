# voice_sync.gd
# Attach to a Node in your main scene (e.g., VoiceSync node)
# This syncs NPC animations with Voice Controller broadcasts

extends Node

# Configuration
var voice_controller_url: String = "http://CRUCIBLE_IP:8081"

# References to NPCs (set these in editor or find_node)
@export var ignavarr_path: NodePath
@export var lexia_path: NodePath
@export var numerius_path: NodePath
@export var titan_path: NodePath
@export var sage_path: NodePath

# NPC references
var npcs: Dictionary = {}

# HTTP request node for API calls
var http_request: HTTPRequest

func _ready():
    # Create HTTP request node
    http_request = HTTPRequest.new()
    add_child(http_request)
    http_request.request_completed.connect(_on_request_completed)

    # Get NPC references
    if ignavarr_path:
        npcs["ignavarr"] = get_node_or_null(ignavarr_path)
    if lexia_path:
        npcs["lexia"] = get_node_or_null(lexia_path)
    if numerius_path:
        npcs["numerius"] = get_node_or_null(numerius_path)
    if titan_path:
        npcs["titan"] = get_node_or_null(titan_path)
    if sage_path:
        npcs["sage"] = get_node_or_null(sage_path)

    print("[VoiceSync] Ready - Connected to: ", voice_controller_url)
    print("[VoiceSync] NPCs found: ", npcs.keys())


# ============================================
# PUBLIC API - Call these from your quest logic
# ============================================

func speak(text: String, npc_name: String = "ignavarr") -> void:
    """
    Make an NPC speak.
    Sends to Voice Controller which broadcasts to all devices.
    NPC animation plays locally while voice plays on room speakers.
    """
    var npc = npcs.get(npc_name)
    if npc:
        _start_speaking_animation(npc)

    _send_voice_request("/voice/speak", {
        "text": text,
        "npc": npc_name,
        "event_type": "npc_speak"
    })


func announce_quest(quest_data: Dictionary) -> void:
    """Announce a new quest - category determines which NPC speaks."""
    var category = quest_data.get("category", "")
    var npc_name = _get_npc_for_category(category)

    var npc = npcs.get(npc_name)
    if npc:
        _play_animation(npc, "quest_announce")

    _send_voice_request("/voice/quest/start", quest_data)


func complete_quest(quest_data: Dictionary) -> void:
    """Celebrate quest completion."""
    # Ignavarr celebrates all completions
    var npc = npcs.get("ignavarr")
    if npc:
        _play_animation(npc, "celebrate")

    _send_voice_request("/voice/quest/complete", quest_data)


func guide_to_station(station: String, quest_data: Dictionary = {}) -> void:
    """Guide Ezra to a specific station."""
    var npc = npcs.get("ignavarr")
    if npc:
        _play_animation(npc, "pointing")

    _send_voice_request("/voice/guidance", {
        "station": station,
        "quest": quest_data
    })


func arrived_at_station(station: String) -> void:
    """Confirm arrival at correct station."""
    var npc = npcs.get("ignavarr")
    if npc:
        _play_animation(npc, "happy")

    _send_voice_request("/voice/arrived", {"station": station})


func encourage() -> void:
    """Play encouragement message (for when struggling)."""
    var npc = npcs.get("sage")
    if npc:
        _play_animation(npc, "encouraging")

    _send_voice_request("/voice/encouragement", {})


func play_dad_moment(moment: String) -> void:
    """Play Dad's pre-recorded voice for special moments."""
    # Special - show all NPCs looking up/celebrating
    for npc_name in npcs:
        var npc = npcs[npc_name]
        if npc:
            _play_animation(npc, "reverence")

    _send_voice_request("/voice/dad/" + moment, {})


# ============================================
# INTERNAL HELPERS
# ============================================

func _get_npc_for_category(category: String) -> String:
    """Map quest category to NPC who should speak."""
    match category:
        "L", "LC":
            return "lexia"
        "M", "S", "T":
            return "numerius"
        "PF", "YM", "GM":
            return "titan"
        "ER", "MM", "FM":
            return "sage"
        _:
            return "ignavarr"


func _start_speaking_animation(npc: Node) -> void:
    """Start speaking animation on NPC."""
    _play_animation(npc, "speaking")

    # Stop after estimated duration (voice is generated externally)
    await get_tree().create_timer(3.0).timeout
    _play_animation(npc, "idle")


func _play_animation(npc: Node, anim_name: String) -> void:
    """Play animation on NPC if it has AnimationPlayer."""
    if npc == null:
        return

    var anim_player = npc.get_node_or_null("AnimationPlayer")
    if anim_player == null:
        anim_player = npc.find_child("AnimationPlayer", true, false)

    if anim_player and anim_player.has_animation(anim_name):
        anim_player.play(anim_name)
    elif anim_player and anim_player.has_animation("idle"):
        # Fallback to idle if animation doesn't exist
        anim_player.play("idle")


func _send_voice_request(endpoint: String, data: Dictionary) -> void:
    """Send request to Voice Controller."""
    var url = voice_controller_url + endpoint
    var body = JSON.stringify(data)
    var headers = ["Content-Type: application/json"]

    var error = http_request.request(url, headers, HTTPClient.METHOD_POST, body)
    if error != OK:
        push_warning("[VoiceSync] Failed to send request: " + str(error))


func _on_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
    """Handle response from Voice Controller."""
    if response_code == 200:
        # Voice was broadcast successfully
        pass
    else:
        push_warning("[VoiceSync] Request failed: " + str(response_code))
