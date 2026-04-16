extends Control
class_name MainMenu
## Main Menu - Entry point for the game
## Shows title, New Game, Continue, and links to Avatar Creation

signal start_new_game
signal continue_game
signal open_avatar_creator

@onready var title_label: Label = $VBox/TitleLabel
@onready var subtitle_label: Label = $VBox/SubtitleLabel
@onready var continue_button: Button = $VBox/ButtonContainer/ContinueButton
@onready var new_game_button: Button = $VBox/ButtonContainer/NewGameButton
@onready var avatar_button: Button = $VBox/ButtonContainer/AvatarButton
@onready var quit_button: Button = $VBox/ButtonContainer/QuitButton
@onready var version_label: Label = $VersionLabel

var has_save := false


func _ready() -> void:
	# Check for existing save
	has_save = SaveManager.has_save() if SaveManager else false

	# Play main menu music
	if AudioManager:
		AudioManager.play_music("main_menu")

	# Update Continue button visibility
	if continue_button:
		continue_button.visible = has_save
		continue_button.pressed.connect(_on_continue_pressed)

	if new_game_button:
		new_game_button.pressed.connect(_on_new_game_pressed)

	if avatar_button:
		avatar_button.pressed.connect(_on_avatar_pressed)

	if quit_button:
		quit_button.pressed.connect(_on_quit_pressed)
		# Hide quit on mobile (can't quit on Android)
		if OS.has_feature("mobile"):
			quit_button.visible = false

	# Set version
	if version_label:
		version_label.text = "v1.0.0 - Made with love for Ezra"

	# Animate title entrance
	_animate_entrance()


func _animate_entrance() -> void:
	"""Animate the menu appearing."""
	# Fade in
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.5)

	# Slide title down
	if title_label:
		var original_pos := title_label.position.y
		title_label.position.y -= 50
		tween.parallel().tween_property(title_label, "position:y", original_pos, 0.5).set_ease(Tween.EASE_OUT)


func _play_button_sound() -> void:
	"""Play UI button click sound."""
	if AudioManager:
		AudioManager.play_sfx("ui_click")


func _on_continue_pressed() -> void:
	"""Load existing save and start game."""
	_play_button_sound()
	print("[MainMenu] Continue game pressed")

	# Load the save
	if SaveManager:
		SaveManager.load_game()

	# Transition to hub world
	_transition_to_game()


func _on_new_game_pressed() -> void:
	"""Start a fresh game."""
	_play_button_sound()
	print("[MainMenu] New game pressed")

	# If save exists, confirm overwrite
	if has_save:
		# Simple confirmation for now (could add dialog later)
		# Delete old save
		if SaveManager:
			SaveManager.delete_save()

	# Reset game state
	if GameManager:
		GameManager.reset_to_default()

	# Go to avatar creation or straight to game
	start_new_game.emit()
	_transition_to_game()


func _on_avatar_pressed() -> void:
	"""Open avatar customization."""
	_play_button_sound()
	print("[MainMenu] Avatar creator pressed")
	open_avatar_creator.emit()
	_transition_to_avatar_creator()


func _transition_to_avatar_creator() -> void:
	"""Fade out and load avatar creator."""
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await tween.finished
	get_tree().change_scene_to_file("res://scenes/ui/AvatarCreator.tscn")


func _on_quit_pressed() -> void:
	"""Exit the game."""
	print("[MainMenu] Quit pressed")
	get_tree().quit()


func _transition_to_game() -> void:
	"""Fade out and load hub world."""
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await tween.finished

	# Load hub world
	get_tree().change_scene_to_file("res://scenes/world/HubWorld.tscn")


func _input(event: InputEvent) -> void:
	# Quick start with any button (for kids)
	if event is InputEventJoypadButton and event.pressed:
		if has_save:
			_on_continue_pressed()
		else:
			_on_new_game_pressed()
