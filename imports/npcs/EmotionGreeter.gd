extends Node
## EmotionGreeter - Generates emotion-aware greetings for Ezra
## NOTE: This is an autoload singleton - access via EmotionGreeter global
## Integrates with AIProvider and HAConnector for full smart home support

signal greeting_ready(greeting: String, npc_name: String)

@onready var ai_provider: Node = get_node_or_null("/root/AIProvider")
@onready var ha_connector: Node = get_node_or_null("/root/HAConnector")

# NPC personalities for greeting generation
const NPC_PERSONALITIES := {
	"Ignavarr": {
		"role": "Elder Dragon Mentor",
		"style": "wise, warm, protective",
		"emoji_preference": ["fire", "dragon", "star"]
	},
	"Numerius": {
		"role": "Math Wizard",
		"style": "clever, encouraging, playful",
		"emoji_preference": ["sparkles", "numbers", "magic"]
	},
	"Lexia": {
		"role": "Literacy Fairy",
		"style": "gentle, patient, creative",
		"emoji_preference": ["book", "fairy", "rainbow"]
	},
	"Titan": {
		"role": "Fitness Champion",
		"style": "energetic, motivating, strong",
		"emoji_preference": ["muscle", "fire", "trophy"]
	},
	"Sage": {
		"role": "Emotional Elder",
		"style": "calm, understanding, supportive",
		"emoji_preference": ["heart", "leaf", "peace"]
	}
}

# Emotion-based greeting templates (offline fallback)
const EMOTION_GREETINGS := {
	"happy": {
		"morning": "Rise and shine, champion! The realm awaits your brilliance today!",
		"afternoon": "Your joy lights up the whole kingdom! Ready for more adventures?",
		"evening": "What a wonderful day you've had! Time to wind down, hero."
	},
	"calm": {
		"morning": "Good morning, brave one. A peaceful start to a great day.",
		"afternoon": "Your calm strength inspires us all. What shall we learn today?",
		"evening": "A serene evening to you. Rest well, young hero."
	},
	"frustrated": {
		"morning": "Even heroes have tough mornings. I'm here with you.",
		"afternoon": "I see the storm in your eyes. Let's work through it together.",
		"evening": "Tomorrow is a fresh start. You did your best today."
	},
	"anxious": {
		"morning": "Take a deep breath. Today, we go at YOUR pace.",
		"afternoon": "You're safe here. One small step at a time.",
		"evening": "The night brings peace. Tomorrow's worries can wait."
	},
	"withdrawn": {
		"morning": "Hey there. Just checking in. I'm here whenever you're ready.",
		"afternoon": "Sometimes quiet is okay. I'll be here when you need me.",
		"evening": "Even on quiet days, you matter. Rest well."
	},
	"peak": {
		"morning": "POWER LEVEL MAXIMUM! Today will be LEGENDARY!",
		"afternoon": "Your energy is incredible! The quests can barely keep up!",
		"evening": "What an AMAZING day! You've earned every bit of rest!"
	}
}

var current_emotion := "calm"
var previous_emotion := "calm"
var last_greeting_time := 0


func _ready() -> void:
	# Connect to emotion changes if available
	if GameManager:
		GameManager.emotion_changed.connect(_on_emotion_changed)

	# Connect to AI responses
	if ai_provider:
		ai_provider.response_received.connect(_on_ai_response)


func _on_emotion_changed(emotion: String, _intensity: float) -> void:
	previous_emotion = current_emotion
	current_emotion = emotion

	# If significant change, generate response
	if previous_emotion != current_emotion:
		_generate_emotion_transition_response()


func _generate_emotion_transition_response() -> void:
	if ai_provider:
		ai_provider.generate_emotion_response(current_emotion, previous_emotion)


## Generate a greeting from specific NPC
func generate_npc_greeting(npc_name: String) -> void:
	var time_of_day := _get_time_of_day()

	if ai_provider:
		ai_provider.generate_greeting(npc_name, current_emotion, time_of_day)
	else:
		# Use offline greeting
		var greeting := _get_offline_greeting(npc_name, current_emotion, time_of_day)
		greeting_ready.emit(greeting, npc_name)


## Generate morning greeting (called by daily scheduler)
func generate_morning_greeting() -> void:
	# Default to Ignavarr for morning
	generate_npc_greeting("Ignavarr")

	# Also notify HA to play TTS if connected
	if ha_connector and ha_connector.is_connected:
		var greeting := _get_offline_greeting("Ignavarr", current_emotion, "morning")
		ha_connector.announce(greeting, "dragon")


## Get time of day for context
func _get_time_of_day() -> String:
	var hour: int = int(Time.get_datetime_dict_from_system().hour)
	if hour < 12:
		return "morning"
	elif hour < 17:
		return "afternoon"
	else:
		return "evening"


## Get offline greeting when AI unavailable
func _get_offline_greeting(npc_name: String, emotion: String, time_of_day: String) -> String:
	var emotion_key := emotion
	if not EMOTION_GREETINGS.has(emotion_key):
		emotion_key = "calm"

	var time_greetings: Dictionary = EMOTION_GREETINGS.get(emotion_key, {})
	var base_greeting: String = time_greetings.get(time_of_day, "Hello, brave hero!")

	# Add NPC personality flavor
	var npc_data: Dictionary = NPC_PERSONALITIES.get(npc_name, {})
	if npc_data.has("emoji_preference"):
		var emojis: Array = npc_data.emoji_preference
		# Add thematic emoji based on NPC
		match npc_name:
			"Ignavarr":
				base_greeting += " 🐉"
			"Numerius":
				base_greeting += " ✨"
			"Lexia":
				base_greeting += " 📚"
			"Titan":
				base_greeting += " 💪"
			"Sage":
				base_greeting += " 💚"

	return base_greeting


func _on_ai_response(response: String, context: Dictionary) -> void:
	var response_type: String = context.get("type", "")

	match response_type:
		"greeting":
			var npc_name: String = context.get("npc", "")
			greeting_ready.emit(response, npc_name)

			# Also send to HA for TTS
			if ha_connector and ha_connector.is_connected:
				var voice := "dragon" if npc_name == "Ignavarr" else "default"
				ha_connector.announce(response, voice)

		"emotion_response":
			# Play emotion support message
			if ha_connector and ha_connector.is_connected:
				ha_connector.announce(response, "dragon")

		"completion":
			# Handle quest completion response
			pass


## Get current emotional state for external queries
func get_emotional_state() -> Dictionary:
	return {
		"current": current_emotion,
		"previous": previous_emotion,
		"time_of_day": _get_time_of_day()
	}


## Manually set emotion (for testing or external triggers)
func set_emotion(emotion: String) -> void:
	previous_emotion = current_emotion
	current_emotion = emotion

	if GameManager:
		GameManager.update_emotion(emotion, 1.0)
