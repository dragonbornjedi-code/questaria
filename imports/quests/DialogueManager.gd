extends Node
## DialogueManager - Handles NPC conversations with branching dialogue
## Autoload singleton
##
## EMOTION-AWARE: NPCs respond differently based on Ezra's emotional state!
## - Sad/Anxious: Extra encouragement and support
## - Happy/Excited: Celebration and enthusiasm
## - Frustrated: Patience and understanding

signal dialogue_started(npc_id: String)
signal dialogue_line(speaker: String, text: String, options: Array)
signal dialogue_ended(npc_id: String)
signal quest_offered(quest_id: String)

var current_npc_id := ""
var current_dialogue: Dictionary = {}
var current_node_id := ""
var is_active := false

# Dialogue database - loaded from files or defined here
var dialogues := {}

## Emotion-based greeting prefixes - NPCs acknowledge how Ezra feels
var emotion_greetings := {
	"happy": [
		"You're looking happy today! ",
		"What a wonderful smile! ",
		"I can see you're in great spirits! ",
	],
	"excited": [
		"Wow, you're full of energy! ",
		"Such excitement! I love it! ",
		"Ready for adventure, I see! ",
	],
	"calm": [
		"",  # No prefix needed for calm
	],
	"sad": [
		"Hey, is everything okay? ",
		"You seem a bit down today. ",
		"I'm here for you, friend. ",
	],
	"anxious": [
		"Take a deep breath, you're doing great. ",
		"No rush, we can take our time. ",
		"It's okay to feel nervous. ",
	],
	"frustrated": [
		"I can see you're working hard. ",
		"Let's slow down a bit. ",
		"Every challenge makes you stronger. ",
	],
	"withdrawn": [
		"It's good to see you. ",
		"I'm glad you came to visit. ",
		"Take all the time you need. ",
	],
}

## Supportive closing messages for negative emotions
var emotion_support := {
	"sad": "Remember, I believe in you! ",
	"anxious": "You've got this, one step at a time! ",
	"frustrated": "It's okay to take breaks. You're doing amazing! ",
	"withdrawn": "I'm always here when you need me. ",
}


func _ready() -> void:
	_load_dialogues()


func _load_dialogues() -> void:
	# Default dialogues - can be extended with JSON/Resource files
	dialogues = {
		"ignavarr_greeting": {
			"start": {
				"speaker": "Ignavarr",
				"text": "Greetings, young adventurer! I am Ignavarr, the Dragon of Words. Ready to embark on a literacy quest?",
				"options": [
					{"text": "Yes, I am ready!", "next": "accept_quest"},
					{"text": "Tell me more about you.", "next": "about"},
					{"text": "Maybe later.", "next": "decline"}
				]
			},
			"accept_quest": {
				"speaker": "Ignavarr",
				"text": "Excellent! Your courage will serve you well. Let us begin your journey through the realm of letters!",
				"action": "offer_quest:L001",
				"next": "end"
			},
			"about": {
				"speaker": "Ignavarr",
				"text": "I have guarded the secrets of language for a thousand years. Every word you learn is a treasure added to your hoard!",
				"options": [
					{"text": "Teach me!", "next": "accept_quest"},
					{"text": "Interesting!", "next": "end"}
				]
			},
			"decline": {
				"speaker": "Ignavarr",
				"text": "Return when your spirit calls for adventure, young one. The words will wait for you.",
				"next": "end"
			}
		},
		"numerius_greeting": {
			"start": {
				"speaker": "Numerius",
				"text": "Ah, a seeker of numerical wisdom! I am Numerius, the Math Wizard. Numbers dance at my command!",
				"options": [
					{"text": "Teach me math!", "next": "accept_quest"},
					{"text": "What kind of magic?", "next": "about"},
					{"text": "Not today.", "next": "decline"}
				]
			},
			"accept_quest": {
				"speaker": "Numerius",
				"text": "Your mind is sharp! Together we shall unlock the mysteries of mathematics!",
				"action": "offer_quest:M001",
				"next": "end"
			},
			"about": {
				"speaker": "Numerius",
				"text": "My magic turns confusion into clarity! Addition, subtraction, patterns - all bow before mathematical truth!",
				"options": [
					{"text": "Let us begin!", "next": "accept_quest"},
					{"text": "Amazing!", "next": "end"}
				]
			},
			"decline": {
				"speaker": "Numerius",
				"text": "Numbers are patient. They will be here when you return!",
				"next": "end"
			}
		},
		"default_greeting": {
			"start": {
				"speaker": "NPC",
				"text": "Hello there, adventurer! How can I help you today?",
				"options": [
					{"text": "Got any quests?", "next": "quest_offer"},
					{"text": "Just saying hi!", "next": "end"}
				]
			},
			"quest_offer": {
				"speaker": "NPC",
				"text": "Indeed I do! Are you ready for a challenge?",
				"options": [
					{"text": "Bring it on!", "next": "accept"},
					{"text": "Maybe later.", "next": "end"}
				]
			},
			"accept": {
				"speaker": "NPC",
				"text": "Wonderful! Here is your quest. Good luck!",
				"action": "offer_random_quest",
				"next": "end"
			}
		}
	}


## Get current emotion from GameManager
func _get_current_emotion() -> String:
	if GameManager:
		return GameManager.current_emotion
	return "calm"


## Get emotion-appropriate greeting prefix
func _get_emotion_greeting() -> String:
	var emotion := _get_current_emotion()
	if emotion in emotion_greetings:
		var greetings: Array = emotion_greetings[emotion]
		return greetings[randi() % greetings.size()]
	return ""


## Check if emotion needs extra support
func _needs_support() -> bool:
	var emotion := _get_current_emotion()
	return emotion in ["sad", "anxious", "frustrated", "withdrawn"]


## Get supportive message for current emotion
func _get_support_message() -> String:
	var emotion := _get_current_emotion()
	if emotion in emotion_support:
		return emotion_support[emotion]
	return ""


## Start a dialogue
func start_dialogue(npc_id: String, dialogue_id: String) -> void:
	if is_active:
		return

	if not dialogue_id in dialogues:
		push_warning("[DialogueManager] Dialogue not found: %s" % dialogue_id)
		dialogue_id = "default_greeting"

	current_npc_id = npc_id
	current_dialogue = dialogues[dialogue_id].duplicate(true)  # Deep copy so we can modify
	current_node_id = "start"
	is_active = true

	# Add emotion-aware greeting to start node
	_apply_emotion_to_dialogue()

	emit_signal("dialogue_started", npc_id)
	_show_current_node()


## Modify dialogue based on Ezra's emotion
func _apply_emotion_to_dialogue() -> void:
	if not current_dialogue.has("start"):
		return

	var start_node: Dictionary = current_dialogue["start"]
	var emotion_prefix := _get_emotion_greeting()

	# Add emotion greeting prefix to first line
	if not emotion_prefix.is_empty() and start_node.has("text"):
		start_node["text"] = emotion_prefix + start_node["text"]

	# If Ezra needs support, add encouraging option
	if _needs_support() and start_node.has("options"):
		var options: Array = start_node["options"]
		# Add a supportive response option
		options.append({
			"text": "I'm feeling a bit off today...",
			"next": "emotion_support"
		})

		# Create support dialogue node
		current_dialogue["emotion_support"] = {
			"speaker": start_node.get("speaker", "NPC"),
			"text": _get_support_message() + "Would you still like to do a quest, or would you prefer to just talk?",
			"options": [
				{"text": "Let's do a quest!", "next": "accept_quest" if current_dialogue.has("accept_quest") else "end"},
				{"text": "Thanks, I feel better now.", "next": "end"}
			]
		}


## Show current dialogue node
func _show_current_node() -> void:
	if current_node_id == "end" or not current_node_id in current_dialogue:
		end_dialogue()
		return

	var node: Dictionary = current_dialogue[current_node_id]
	var speaker: String = node.get("speaker", "")
	var text: String = node.get("text", "")
	var options: Array = node.get("options", [])

	# Process actions
	if node.has("action"):
		_process_action(node.action)

	emit_signal("dialogue_line", speaker, text, options)

	# Auto-advance if no options
	if options.is_empty() and node.has("next"):
		await get_tree().create_timer(2.0).timeout
		select_option(-1)


## Process dialogue actions
func _process_action(action: String) -> void:
	var parts := action.split(":")
	var action_type := parts[0]
	var action_data := parts[1] if parts.size() > 1 else ""

	match action_type:
		"offer_quest":
			emit_signal("quest_offered", action_data)
			EventBus.emit_signal("quest_started", action_data)
		"offer_random_quest":
			# TODO: Get random quest from QuestManager
			pass
		"give_gold":
			GameManager.add_gold(int(action_data))
		"give_xp":
			GameManager.add_xp(int(action_data))


## Player selects a dialogue option
func select_option(option_index: int) -> void:
	if not is_active:
		return

	var node: Dictionary = current_dialogue.get(current_node_id, {})
	var options: Array = node.get("options", [])

	if option_index >= 0 and option_index < options.size():
		var selected := options[option_index] as Dictionary
		current_node_id = selected.get("next", "end")

		# Process option action if any
		if selected.has("action"):
			_process_action(selected.action)
	elif node.has("next"):
		current_node_id = node.next
	else:
		current_node_id = "end"

	_show_current_node()


## End current dialogue
func end_dialogue() -> void:
	if not is_active:
		return

	is_active = false
	emit_signal("dialogue_ended", current_npc_id)
	current_npc_id = ""
	current_dialogue = {}
	current_node_id = ""


## Add custom dialogue at runtime
func add_dialogue(dialogue_id: String, dialogue_data: Dictionary) -> void:
	dialogues[dialogue_id] = dialogue_data
