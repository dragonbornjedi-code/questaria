extends Control
## RegulationCheckIn — Daily check-in scene following SAGE/NMT principles.
##
## Ignivar asks Ezra how they feel today using weather metaphors.
## BANNED: bad, sad, wrong, failed.
## REQUIRED: growth framing, effort praise, choice.

signal checkin_completed(state: String)

@onready var prompt_label: Label = $VBoxContainer/PromptLabel
@onready var options_container: HBoxContainer = $VBoxContainer/OptionsContainer

const WEATHER_OPTIONS = {
	"sunny": {"label": "Energetic", "emoji": "☀️", "color": Color.YELLOW},
	"partly_cloudy": {"label": "Good", "emoji": "🌤️", "color": Color.LIGHT_BLUE},
	"cloudy": {"label": "Needs Movement", "emoji": "☁️", "color": Color.GRAY},
	"rainy": {"label": "Quiet Time", "emoji": "🌧️", "color": Color.CORNFLOWER_BLUE},
	"stormy": {"label": "Needs Calm First", "emoji": "⛈️", "color": Color.MEDIUM_PURPLE}
}


func _ready() -> void:
	prompt_label.text = "Hi Ezra! How is your inner weather today?"
	_setup_options()
	
	# Initial NPC greeting
	if TtsClient:
		TtsClient.speak("ignavar", "Hi Ezra! I'm so glad to see you. How is your inner weather feeling today? You can pick the one that matches your energy!")


func _setup_options() -> void:
	for key in WEATHER_OPTIONS:
		var data = WEATHER_OPTIONS[key]
		var btn := Button.new()
		btn.text = data.emoji + "\n" + data.label
		btn.custom_minimum_size = Vector2(120, 100)
		btn.add_theme_color_override("font_color", data.color)
		btn.pressed.connect(_on_option_selected.bind(key))
		options_container.add_child(btn)


func _on_option_selected(state: String) -> void:
	var response := ""
	match state:
		"sunny":
			response = "Warp speed! You've got so much energy for adventure today!"
		"partly_cloudy":
			response = "A wonderful day for exploring. What should we build first?"
		"cloudy":
			response = "I feel that too sometimes. Maybe a little movement will help us find our rhythm!"
		"rainy":
			response = "A cozy day for thinking and creating. I'm glad you're here with me."
		"stormy":
			response = "It's okay to feel like a big storm. Let's take a slow breath together before we start."

	if TtsClient:
		TtsClient.speak("ignavar", response)
	
	if PhoenixBridge:
		PhoenixBridge.publish_regulation_change(state)
	checkin_completed.emit(state)
	
	# Fade out or close
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	tween.finished.connect(queue_free)
