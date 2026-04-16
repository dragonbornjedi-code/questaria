extends Node
class_name EmotionAnimator
## Drives emotion-based animations in Animal Crossing style
## Connects to GameManager emotion signals for reactive animations

signal emotion_changed(from_emotion: String, to_emotion: String)
signal idle_animation_started(animation_name: String)
signal emote_triggered(emote_name: String)

# Emotion to idle animation mapping
const EMOTION_IDLE_MAP := {
	"happy": "idle_bounce",
	"excited": "idle_jump",
	"sad": "idle_slump",
	"tired": "idle_yawn",
	"angry": "idle_stomp",
	"scared": "idle_shiver",
	"proud": "idle_flex",
	"curious": "idle_look_around",
	"bored": "idle_sigh",
	"neutral": "idle_default"
}

# Emote animations (triggered actions)
const EMOTES := {
	"wave": "emote_wave",
	"dance": "emote_dance",
	"cheer": "emote_cheer",
	"cry": "emote_cry",
	"laugh": "emote_laugh",
	"clap": "emote_clap",
	"bow": "emote_bow",
	"spin": "emote_spin",
	"sit": "emote_sit",
	"sleep": "emote_sleep"
}

@export var animation_player: AnimationPlayer
@export var animation_tree: AnimationTree
@export var blend_time := 0.3
@export var idle_variation_chance := 0.1

var current_emotion := "neutral"
var current_idle_animation := "idle_default"
var _idle_timer: Timer
var _emote_queue: Array[String] = []
var _is_emoting := false

# Reference to GameManager for emotion state
var game_manager: Node


func _ready() -> void:
	_idle_timer = Timer.new()
	_idle_timer.timeout.connect(_on_idle_timer)
	add_child(_idle_timer)
	_idle_timer.start(randf_range(5.0, 10.0))

	# Try to find GameManager
	_connect_to_game_manager()


func _connect_to_game_manager() -> void:
	"""Connect to GameManager emotion signals."""
	game_manager = get_node_or_null("/root/GameManager")
	if game_manager:
		if game_manager.has_signal("emotion_changed"):
			game_manager.emotion_changed.connect(_on_emotion_changed)
		if game_manager.has_signal("quest_completed"):
			game_manager.quest_completed.connect(_on_quest_completed)
		print("[EmotionAnimator] Connected to GameManager")
	else:
		push_warning("[EmotionAnimator] GameManager not found")


func set_emotion(emotion: String) -> void:
	"""Set the current emotion and update idle animation."""
	var old_emotion = current_emotion
	current_emotion = emotion.to_lower()

	if current_emotion != old_emotion:
		emotion_changed.emit(old_emotion, current_emotion)
		_update_idle_animation()


func _update_idle_animation() -> void:
	"""Update idle animation based on current emotion."""
	var new_idle = EMOTION_IDLE_MAP.get(current_emotion, "idle_default")

	if new_idle != current_idle_animation:
		current_idle_animation = new_idle
		_play_idle(current_idle_animation)


func _play_idle(anim_name: String) -> void:
	"""Play an idle animation with blending."""
	if _is_emoting:
		return  # Don't interrupt emotes

	if animation_tree:
		# Use AnimationTree for smooth blending
		var state_machine = animation_tree.get("parameters/playback")
		if state_machine:
			state_machine.travel(anim_name)
	elif animation_player:
		# Fallback to AnimationPlayer
		if animation_player.has_animation(anim_name):
			animation_player.play(anim_name, blend_time)
		else:
			push_warning("[EmotionAnimator] Animation not found: %s" % anim_name)

	idle_animation_started.emit(anim_name)


func play_emote(emote_name: String) -> void:
	"""Play an emote animation."""
	var anim_name = EMOTES.get(emote_name.to_lower())
	if not anim_name:
		push_warning("[EmotionAnimator] Unknown emote: %s" % emote_name)
		return

	if _is_emoting:
		_emote_queue.append(emote_name)
		return

	_is_emoting = true
	emote_triggered.emit(emote_name)

	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)
		await animation_player.animation_finished

	_is_emoting = false
	_play_idle(current_idle_animation)

	# Process queued emotes
	if not _emote_queue.is_empty():
		var next_emote = _emote_queue.pop_front()
		play_emote(next_emote)


func trigger_reaction(event_type: String) -> void:
	"""Trigger a reaction animation based on game events."""
	match event_type:
		"quest_complete":
			play_emote("cheer")
			set_emotion("happy")
		"quest_failed":
			play_emote("cry")
			set_emotion("sad")
		"level_up":
			play_emote("dance")
			set_emotion("excited")
		"item_found":
			play_emote("clap")
			set_emotion("curious")
		"damage_taken":
			set_emotion("scared")
		"friend_nearby":
			play_emote("wave")
			set_emotion("happy")


func _on_idle_timer() -> void:
	"""Occasional idle variation."""
	if not _is_emoting and randf() < idle_variation_chance:
		# Small chance to do a random idle variation
		_play_idle_variation()

	_idle_timer.start(randf_range(5.0, 15.0))


func _play_idle_variation() -> void:
	"""Play a subtle idle variation animation."""
	var variations := ["idle_scratch", "idle_look_up", "idle_stretch", "idle_blink"]
	var variation = variations[randi() % variations.size()]

	if animation_player and animation_player.has_animation(variation):
		animation_player.queue(variation)


func _on_emotion_changed(new_emotion: String) -> void:
	"""Handle emotion change from GameManager."""
	set_emotion(new_emotion)


func _on_quest_completed(_quest_data: Dictionary) -> void:
	"""React to quest completion."""
	trigger_reaction("quest_complete")


func get_current_emotion() -> String:
	return current_emotion


func get_available_emotes() -> Array[String]:
	var emote_list: Array[String] = []
	for emote in EMOTES.keys():
		emote_list.append(emote)
	return emote_list
