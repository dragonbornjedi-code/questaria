extends Control
class_name SettingsMenu
## Settings Menu - Audio, accessibility, and game options
## Designed with a 6-year-old in mind: simple, visual, easy to understand

signal settings_closed()
signal setting_changed(setting: String, value: Variant)

@export_group("Audio Controls")
@export var music_slider: HSlider
@export var sfx_slider: HSlider
@export var voice_slider: HSlider

@export_group("Accessibility")
@export var text_size_option: OptionButton
@export var high_contrast_toggle: CheckButton
@export var screen_shake_toggle: CheckButton
@export var auto_read_toggle: CheckButton  # TTS reads quest text

@export_group("Game Options")
@export var difficulty_option: OptionButton
@export var show_hints_toggle: CheckButton
@export var celebration_intensity_slider: HSlider

@export_group("Parent Controls")
@export var parent_mode_button: Button
@export var parent_pin_entry: LineEdit

@export_group("Navigation")
@export var back_button: Button
@export var reset_button: Button

## Settings data
var settings := {
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"voice_volume": 1.0,
	"text_size": 1,  # 0=small, 1=normal, 2=large, 3=extra large
	"high_contrast": false,
	"screen_shake": true,
	"auto_read": false,
	"difficulty": 1,  # 0=easy, 1=normal, 2=challenge
	"show_hints": true,
	"celebration_intensity": 1.0,
}

const SETTINGS_PATH := "user://settings.json"


func _ready() -> void:
	_load_settings()
	_setup_ui()
	_connect_signals()


func _setup_ui() -> void:
	"""Initialize UI elements with current settings."""
	# Audio sliders
	if music_slider:
		music_slider.value = settings.music_volume
	if sfx_slider:
		sfx_slider.value = settings.sfx_volume
	if voice_slider:
		voice_slider.value = settings.voice_volume

	# Text size
	if text_size_option:
		text_size_option.clear()
		text_size_option.add_item("Small", 0)
		text_size_option.add_item("Normal", 1)
		text_size_option.add_item("Large", 2)
		text_size_option.add_item("Extra Large", 3)
		text_size_option.selected = settings.text_size

	# Toggles
	if high_contrast_toggle:
		high_contrast_toggle.button_pressed = settings.high_contrast
	if screen_shake_toggle:
		screen_shake_toggle.button_pressed = settings.screen_shake
	if auto_read_toggle:
		auto_read_toggle.button_pressed = settings.auto_read
	if show_hints_toggle:
		show_hints_toggle.button_pressed = settings.show_hints

	# Difficulty
	if difficulty_option:
		difficulty_option.clear()
		difficulty_option.add_item("Easy (More help)", 0)
		difficulty_option.add_item("Normal", 1)
		difficulty_option.add_item("Challenge (Less help)", 2)
		difficulty_option.selected = settings.difficulty

	# Celebration intensity
	if celebration_intensity_slider:
		celebration_intensity_slider.value = settings.celebration_intensity


func _connect_signals() -> void:
	"""Connect UI element signals."""
	if music_slider:
		music_slider.value_changed.connect(_on_music_changed)
	if sfx_slider:
		sfx_slider.value_changed.connect(_on_sfx_changed)
	if voice_slider:
		voice_slider.value_changed.connect(_on_voice_changed)
	if text_size_option:
		text_size_option.item_selected.connect(_on_text_size_changed)
	if high_contrast_toggle:
		high_contrast_toggle.toggled.connect(_on_high_contrast_toggled)
	if screen_shake_toggle:
		screen_shake_toggle.toggled.connect(_on_screen_shake_toggled)
	if auto_read_toggle:
		auto_read_toggle.toggled.connect(_on_auto_read_toggled)
	if difficulty_option:
		difficulty_option.item_selected.connect(_on_difficulty_changed)
	if show_hints_toggle:
		show_hints_toggle.toggled.connect(_on_hints_toggled)
	if celebration_intensity_slider:
		celebration_intensity_slider.value_changed.connect(_on_celebration_changed)
	if back_button:
		back_button.pressed.connect(_on_back_pressed)
	if reset_button:
		reset_button.pressed.connect(_on_reset_pressed)
	if parent_mode_button:
		parent_mode_button.pressed.connect(_on_parent_mode_pressed)


## Audio callbacks
func _on_music_changed(value: float) -> void:
	settings.music_volume = value
	if AudioManager:
		AudioManager.set_music_volume(value)
	_play_feedback_sound()
	setting_changed.emit("music_volume", value)


func _on_sfx_changed(value: float) -> void:
	settings.sfx_volume = value
	if AudioManager:
		AudioManager.set_sfx_volume(value)
	_play_feedback_sound()
	setting_changed.emit("sfx_volume", value)


func _on_voice_changed(value: float) -> void:
	settings.voice_volume = value
	if AudioManager:
		AudioManager.set_voice_volume(value)
	_play_feedback_sound()
	setting_changed.emit("voice_volume", value)


## Accessibility callbacks
func _on_text_size_changed(index: int) -> void:
	settings.text_size = index
	_apply_text_size()
	setting_changed.emit("text_size", index)


func _on_high_contrast_toggled(enabled: bool) -> void:
	settings.high_contrast = enabled
	_apply_high_contrast()
	setting_changed.emit("high_contrast", enabled)


func _on_screen_shake_toggled(enabled: bool) -> void:
	settings.screen_shake = enabled
	setting_changed.emit("screen_shake", enabled)


func _on_auto_read_toggled(enabled: bool) -> void:
	settings.auto_read = enabled
	setting_changed.emit("auto_read", enabled)


## Game options callbacks
func _on_difficulty_changed(index: int) -> void:
	settings.difficulty = index
	if GameManager:
		GameManager.set_difficulty(index)
	setting_changed.emit("difficulty", index)


func _on_hints_toggled(enabled: bool) -> void:
	settings.show_hints = enabled
	setting_changed.emit("show_hints", enabled)


func _on_celebration_changed(value: float) -> void:
	settings.celebration_intensity = value
	setting_changed.emit("celebration_intensity", value)


## Navigation
func _on_back_pressed() -> void:
	_save_settings()
	settings_closed.emit()
	# Return to previous scene or hide
	if get_parent() is CanvasLayer:
		get_parent().visible = false
	else:
		visible = false


func _on_reset_pressed() -> void:
	# Reset to defaults
	settings = {
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"voice_volume": 1.0,
		"text_size": 1,
		"high_contrast": false,
		"screen_shake": true,
		"auto_read": false,
		"difficulty": 1,
		"show_hints": true,
		"celebration_intensity": 1.0,
	}
	_setup_ui()
	_apply_all_settings()


func _on_parent_mode_pressed() -> void:
	# Show parent PIN entry (for accessing parent dashboard)
	if parent_pin_entry:
		parent_pin_entry.visible = true
		parent_pin_entry.grab_focus()


## Apply settings
func _apply_text_size() -> void:
	"""Apply text size to game."""
	var scale := 1.0
	match settings.text_size:
		0: scale = 0.8   # Small
		1: scale = 1.0   # Normal
		2: scale = 1.3   # Large
		3: scale = 1.6   # Extra Large

	# Store in GameManager for other scenes to use
	if GameManager:
		GameManager.text_scale = scale


func _apply_high_contrast() -> void:
	"""Apply high contrast mode."""
	if GameManager:
		GameManager.high_contrast = settings.high_contrast


func _apply_all_settings() -> void:
	"""Apply all current settings."""
	if AudioManager:
		AudioManager.set_music_volume(settings.music_volume)
		AudioManager.set_sfx_volume(settings.sfx_volume)
		AudioManager.set_voice_volume(settings.voice_volume)
	_apply_text_size()
	_apply_high_contrast()


## Persistence
func _save_settings() -> void:
	"""Save settings to file."""
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(settings, "\t"))
		file.close()
		print("[SettingsMenu] Settings saved")


func _load_settings() -> void:
	"""Load settings from file."""
	if not FileAccess.file_exists(SETTINGS_PATH):
		return

	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file:
		var json := JSON.new()
		if json.parse(file.get_as_text()) == OK:
			var loaded: Dictionary = json.get_data()
			# Merge with defaults (in case new settings were added)
			for key in loaded:
				if key in settings:
					settings[key] = loaded[key]
		file.close()
		print("[SettingsMenu] Settings loaded")


## Utility
func _play_feedback_sound() -> void:
	"""Play a click sound for feedback."""
	if AudioManager:
		AudioManager.play_sfx("ui_click")


## Get a setting value (for other scripts)
func get_setting(key: String) -> Variant:
	return settings.get(key, null)


## Set a setting value (for other scripts)
func set_setting(key: String, value: Variant) -> void:
	if key in settings:
		settings[key] = value
		_save_settings()
