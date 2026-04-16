extends CanvasLayer
class_name LockoutScreen
## LockoutScreen - Full screen lockout display when device restrictions are active
## Shows "Devices Locked - Complete your quest to unlock" with pulsing red background
## Only parent override code can dismiss the lockout

signal lockout_dismissed(by_override: bool)
signal override_attempted(success: bool)
signal quest_completed_unlock

const PULSE_SPEED := 2.0  # Speed of background pulse
const PULSE_MIN := 0.4  # Minimum pulse intensity
const PULSE_MAX := 0.7  # Maximum pulse intensity
const MAX_OVERRIDE_ATTEMPTS := 5
const LOCKOUT_DURATION_AFTER_MAX_ATTEMPTS := 300.0  # 5 minute lockout after max failed attempts

@export var parent_override_code: String = "1234"  # Default code, should be set by parent config
@export var show_override_input: bool = true
@export var pulse_enabled: bool = true

# Node references
@onready var background: ColorRect = $Background
@onready var main_message: Label = $VBoxContainer/MainMessage
@onready var sub_message: Label = $VBoxContainer/SubMessage
@onready var quest_info_label: Label = $VBoxContainer/QuestInfoLabel
@onready var override_container: VBoxContainer = $VBoxContainer/OverrideContainer
@onready var code_input: LineEdit = $VBoxContainer/OverrideContainer/CodeInputContainer/CodeInput
@onready var submit_button: Button = $VBoxContainer/OverrideContainer/CodeInputContainer/SubmitButton
@onready var error_label: Label = $VBoxContainer/OverrideContainer/ErrorLabel
@onready var pulse_timer: Timer = $PulseTimer

var is_active: bool = false
var current_quest_id: String = ""
var current_quest_name: String = ""
var override_attempts: int = 0
var is_override_locked: bool = false
var _pulse_time: float = 0.0
var _base_red_color := Color(0.6, 0.1, 0.1, 0.95)


func _ready() -> void:
	_connect_signals()
	_setup_styling()
	_load_override_code()
	hide_lockout()
	print("[LockoutScreen] Ready")


func _connect_signals() -> void:
	submit_button.pressed.connect(_on_submit_pressed)
	code_input.text_submitted.connect(_on_code_submitted)
	pulse_timer.timeout.connect(_on_pulse_tick)


func _setup_styling() -> void:
	# Style the submit button
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color(0.3, 0.3, 0.4, 1.0)
	btn_style.set_corner_radius_all(8)
	submit_button.add_theme_stylebox_override("normal", btn_style)

	var btn_hover := btn_style.duplicate()
	btn_hover.bg_color = Color(0.4, 0.4, 0.5, 1.0)
	submit_button.add_theme_stylebox_override("hover", btn_hover)

	# Style the code input
	var input_style := StyleBoxFlat.new()
	input_style.bg_color = Color(0.15, 0.15, 0.2, 1.0)
	input_style.border_color = Color(0.4, 0.4, 0.5, 1.0)
	input_style.set_border_width_all(2)
	input_style.set_corner_radius_all(8)
	code_input.add_theme_stylebox_override("normal", input_style)

	var input_focus := input_style.duplicate()
	input_focus.border_color = Color(0.6, 0.6, 0.8, 1.0)
	code_input.add_theme_stylebox_override("focus", input_focus)

	# Set override visibility
	override_container.visible = show_override_input


func _load_override_code() -> void:
	# Try to load parent override code from config or ParentalControls
	if has_node("/root/ParentalControls"):
		var parental := get_node("/root/ParentalControls")
		if parental.has_method("get_override_code"):
			parent_override_code = parental.get_override_code()

	# Also try loading from a config file
	var config := ConfigFile.new()
	var err := config.load("user://parental_config.cfg")
	if err == OK:
		parent_override_code = config.get_value("security", "override_code", parent_override_code)


func _on_pulse_tick() -> void:
	if not is_active or not pulse_enabled:
		return

	_pulse_time += pulse_timer.wait_time * PULSE_SPEED
	var pulse_value := (sin(_pulse_time) + 1.0) / 2.0  # 0.0 to 1.0
	var intensity := lerpf(PULSE_MIN, PULSE_MAX, pulse_value)

	# Pulse the red background
	background.color = Color(intensity, 0.05, 0.05, 0.95)


## Show the lockout screen
func show_lockout(quest_id: String = "", quest_name: String = "") -> void:
	current_quest_id = quest_id
	current_quest_name = quest_name

	# Update quest info
	if quest_name != "":
		quest_info_label.text = "Active Quest: %s" % quest_name
	else:
		quest_info_label.text = "Complete your assigned quest to unlock"

	# Reset input state
	code_input.text = ""
	error_label.text = ""

	# Show with animation
	_show_with_animation()

	is_active = true
	pulse_timer.start()

	# Grab focus for input if available
	if show_override_input and not is_override_locked:
		code_input.grab_focus()

	print("[LockoutScreen] Lockout activated for quest: %s" % quest_id)


func _show_with_animation() -> void:
	visible = true
	# Note: CanvasLayer doesn't have modulate - just show immediately
	# Could animate child ColorRect/Panel if needed


## Hide the lockout screen
func hide_lockout() -> void:
	is_active = false
	pulse_timer.stop()

	# Note: CanvasLayer doesn't have modulate - just hide immediately
	visible = false
	_pulse_time = 0.0
	background.color = _base_red_color


func _on_submit_pressed() -> void:
	_validate_override_code()


func _on_code_submitted(_text: String) -> void:
	_validate_override_code()


func _validate_override_code() -> void:
	if is_override_locked:
		error_label.text = "Too many attempts. Please wait."
		return

	var entered_code := code_input.text.strip_edges()

	if entered_code == parent_override_code:
		# Correct code entered
		_on_override_success()
	else:
		# Wrong code
		_on_override_failure()


func _on_override_success() -> void:
	print("[LockoutScreen] Override code accepted")
	override_attempts = 0
	error_label.text = ""

	override_attempted.emit(true)
	lockout_dismissed.emit(true)

	# Notify ParentalControls if available
	if has_node("/root/ParentalControls"):
		var parental := get_node("/root/ParentalControls")
		if parental.has_method("on_override_used"):
			parental.on_override_used(current_quest_id)

	hide_lockout()


func _on_override_failure() -> void:
	override_attempts += 1
	print("[LockoutScreen] Override failed. Attempt %d/%d" % [override_attempts, MAX_OVERRIDE_ATTEMPTS])

	code_input.text = ""
	override_attempted.emit(false)

	if override_attempts >= MAX_OVERRIDE_ATTEMPTS:
		_enter_override_lockout()
	else:
		var remaining := MAX_OVERRIDE_ATTEMPTS - override_attempts
		error_label.text = "Incorrect code. %d attempts remaining." % remaining
		_shake_input()


func _enter_override_lockout() -> void:
	is_override_locked = true
	code_input.editable = false
	submit_button.disabled = true
	error_label.text = "Too many failed attempts. Locked for 5 minutes."

	print("[LockoutScreen] Override locked for %d seconds" % int(LOCKOUT_DURATION_AFTER_MAX_ATTEMPTS))

	# Start lockout timer
	var lockout_timer := get_tree().create_timer(LOCKOUT_DURATION_AFTER_MAX_ATTEMPTS)
	lockout_timer.timeout.connect(_on_override_lockout_expired)


func _on_override_lockout_expired() -> void:
	is_override_locked = false
	override_attempts = 0
	code_input.editable = true
	submit_button.disabled = false
	error_label.text = ""
	print("[LockoutScreen] Override lockout expired")


func _shake_input() -> void:
	var original_pos := code_input.position.x
	var tween := create_tween()
	tween.tween_property(code_input, "position:x", original_pos + 10, 0.05)
	tween.tween_property(code_input, "position:x", original_pos - 10, 0.05)
	tween.tween_property(code_input, "position:x", original_pos + 5, 0.05)
	tween.tween_property(code_input, "position:x", original_pos, 0.05)


## Called when the associated quest is completed - unlocks the screen
func on_quest_completed(quest_id: String) -> void:
	if quest_id == current_quest_id or current_quest_id == "":
		print("[LockoutScreen] Quest completed, unlocking: %s" % quest_id)
		quest_completed_unlock.emit()
		lockout_dismissed.emit(false)
		hide_lockout()


## Update the displayed quest info
func update_quest_info(quest_id: String, quest_name: String) -> void:
	current_quest_id = quest_id
	current_quest_name = quest_name
	if quest_name != "":
		quest_info_label.text = "Active Quest: %s" % quest_name


## Set a custom message
func set_message(main: String, sub: String = "") -> void:
	main_message.text = main
	if sub != "":
		sub_message.text = sub


## Check if lockout is currently active
func is_locked() -> bool:
	return is_active


## Set the override code programmatically (for parent setup)
func set_override_code(code: String) -> void:
	parent_override_code = code


## Toggle override input visibility
func set_override_visible(visible_flag: bool) -> void:
	show_override_input = visible_flag
	override_container.visible = visible_flag


## Static helper to show lockout from anywhere
static func activate_lockout(quest_id: String = "", quest_name: String = "") -> void:
	var screens: Array = Engine.get_main_loop().root.get_tree().get_nodes_in_group("lockout_screen")
	if screens.size() > 0:
		var screen: LockoutScreen = screens[0]
		screen.show_lockout(quest_id, quest_name)
	else:
		push_warning("[LockoutScreen] No lockout screen instance found in scene")


## Static helper to dismiss lockout
static func deactivate_lockout() -> void:
	var screens: Array = Engine.get_main_loop().root.get_tree().get_nodes_in_group("lockout_screen")
	if screens.size() > 0:
		var screen: LockoutScreen = screens[0]
		screen.hide_lockout()
