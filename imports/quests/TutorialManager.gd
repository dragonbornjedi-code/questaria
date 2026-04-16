extends Node
## TutorialManager - Guides Ezra through game mechanics step by step
## Autoload singleton
##
## DESIGN PHILOSOPHY FOR A 6-YEAR-OLD:
## - Large, colorful visual cues (arrows, highlights)
## - Short, simple text (read by Dad or TTS)
## - One step at a time
## - Celebrate every completion
## - Can repeat tutorials anytime
## - Voice guidance (when available)

signal tutorial_started(tutorial_id: String)
signal tutorial_step_changed(step: int, total: int)
signal tutorial_completed(tutorial_id: String)
signal tutorial_skipped(tutorial_id: String)

## Tutorial data structure
class TutorialStep:
	var instruction: String = ""  # What to tell Ezra
	var highlight_target: String = ""  # Node path to highlight
	var arrow_direction: String = "down"  # up, down, left, right
	var action_required: String = ""  # wait, click, move, talk, etc.
	var action_target: String = ""  # What to interact with
	var celebration_type: String = "small"  # small, medium, big
	var voice_line: String = ""  # Audio file to play
	var wait_time: float = 0.0  # Auto-advance after X seconds (0 = wait for action)

## Available tutorials
enum TutorialType {
	FIRST_TIME,  # Brand new player
	MOVEMENT,    # How to walk/run
	TALKING,     # How to talk to NPCs
	QUESTS,      # How quests work
	INVENTORY,   # Using items
	CRAFTING,    # Crafting basics
	FLYING,      # Mount controls
	DAILY,       # Daily routine
}

## Tutorial definitions - each is a series of steps
var tutorials := {
	"first_time": [],
	"movement": [],
	"talking": [],
	"quests": [],
	"inventory": [],
	"crafting": [],
	"flying": [],
	"daily": [],
}

## State
var current_tutorial: String = ""
var current_step: int = 0
var is_active := false
var completed_tutorials: Array[String] = []

## UI reference (set by TutorialUI when it loads)
var tutorial_ui: Control = null


func _ready() -> void:
	# Build tutorial content
	_build_tutorials()

	# Load completed tutorials from save
	_load_completed()

	# Connect to events
	if EventBus:
		EventBus.game_started.connect(_on_game_started)


func _build_tutorials() -> void:
	"""Define all tutorial content."""

	# === FIRST TIME TUTORIAL ===
	tutorials["first_time"] = [
		_step("Welcome to Ezra's Quest!", "", "down", "wait", "", "big", "welcome", 3.0),
		_step("This is your adventure world!", "", "none", "wait", "", "small", "", 2.5),
		_step("You can walk around using the joystick or arrow keys.", "MobileControls/Joystick", "down", "move", "", "small", "movement_intro", 0.0),
		_step("Great job! You moved!", "", "none", "wait", "", "medium", "good_job", 2.0),
		_step("See those buildings? Each one has fun quests!", "HubWorld/Buildings", "up", "wait", "", "small", "", 3.0),
		_step("Let's learn how to talk to people!", "", "none", "wait", "", "small", "", 2.0),
	]

	# === MOVEMENT TUTORIAL ===
	tutorials["movement"] = [
		_step("Let's learn to move!", "", "none", "wait", "", "small", "", 2.0),
		_step("Push the joystick to walk.", "MobileControls/Joystick", "down", "move", "", "small", "", 0.0),
		_step("Awesome! Now try running - push harder!", "", "none", "run", "", "small", "", 0.0),
		_step("You're so fast!", "", "none", "wait", "", "medium", "great_job", 2.0),
		_step("Press the JUMP button to jump!", "MobileControls/JumpButton", "left", "jump", "", "small", "", 0.0),
		_step("Woohoo! Great jump!", "", "none", "wait", "", "big", "celebration", 2.5),
	]

	# === TALKING TUTORIAL ===
	tutorials["talking"] = [
		_step("Let's learn to talk to friends!", "", "none", "wait", "", "small", "", 2.0),
		_step("Walk up to someone with a name above their head.", "", "none", "wait", "", "small", "", 3.0),
		_step("When you're close, you'll see 'Press E to Talk'.", "", "down", "wait", "", "small", "", 3.0),
		_step("Press E (or tap them) to start talking!", "", "none", "talk", "", "small", "", 0.0),
		_step("You did it! You made a friend!", "", "none", "wait", "", "big", "made_friend", 2.5),
	]

	# === QUESTS TUTORIAL ===
	tutorials["quests"] = [
		_step("Quests are fun missions for you!", "", "none", "wait", "", "small", "", 2.5),
		_step("Talk to someone to get a quest.", "", "none", "wait", "", "small", "", 2.5),
		_step("Read what they want you to do.", "DialoguePanel", "down", "wait", "", "small", "", 3.0),
		_step("Press ACCEPT to take the quest!", "DialoguePanel/AcceptButton", "right", "click", "AcceptButton", "small", "", 0.0),
		_step("Now do what the quest says!", "", "none", "wait", "", "small", "", 2.5),
		_step("When you finish, you get XP and Gold!", "", "none", "wait", "", "big", "quest_complete", 3.0),
	]

	# === DAILY ROUTINE TUTORIAL ===
	tutorials["daily"] = [
		_step("Every day has special quests!", "", "none", "wait", "", "small", "", 2.5),
		_step("Morning quests help you start the day right.", "", "none", "wait", "", "small", "", 3.0),
		_step("Brush your teeth, get dressed, eat breakfast!", "", "none", "wait", "", "small", "", 3.0),
		_step("The more quests you do, the more XP you earn!", "", "none", "wait", "", "medium", "", 3.0),
		_step("Get 80% done to pass the day!", "", "none", "wait", "", "small", "", 3.0),
		_step("Get 95% for a TOP TIER reward - YOUR choice!", "", "none", "wait", "", "big", "top_tier", 3.0),
	]


func _step(instruction: String, highlight: String, arrow: String,
		action: String, target: String, celebration: String,
		voice: String, wait: float) -> TutorialStep:
	"""Helper to create tutorial steps."""
	var step := TutorialStep.new()
	step.instruction = instruction
	step.highlight_target = highlight
	step.arrow_direction = arrow
	step.action_required = action
	step.action_target = target
	step.celebration_type = celebration
	step.voice_line = voice
	step.wait_time = wait
	return step


## Start a tutorial by ID
func start_tutorial(tutorial_id: String) -> void:
	if not tutorials.has(tutorial_id):
		push_warning("[TutorialManager] Unknown tutorial: %s" % tutorial_id)
		return

	if tutorials[tutorial_id].is_empty():
		push_warning("[TutorialManager] Tutorial has no steps: %s" % tutorial_id)
		return

	current_tutorial = tutorial_id
	current_step = 0
	is_active = true

	print("[TutorialManager] Starting tutorial: %s" % tutorial_id)
	tutorial_started.emit(tutorial_id)

	_show_current_step()


## Move to next step
func next_step() -> void:
	if not is_active:
		return

	current_step += 1
	var steps: Array = tutorials[current_tutorial]

	if current_step >= steps.size():
		# Tutorial complete!
		_complete_tutorial()
	else:
		_show_current_step()
		tutorial_step_changed.emit(current_step, steps.size())


## Show the current step
func _show_current_step() -> void:
	var steps: Array = tutorials[current_tutorial]
	if current_step >= steps.size():
		return

	var step: TutorialStep = steps[current_step]

	# Update UI
	if tutorial_ui:
		tutorial_ui.show_step(step)

	# Play voice line if available
	if step.voice_line and AudioManager:
		AudioManager.play_sfx("tutorial_%s" % step.voice_line)

	# Auto-advance if wait_time is set
	if step.wait_time > 0:
		await get_tree().create_timer(step.wait_time).timeout
		if is_active and current_step < steps.size():
			var current: TutorialStep = steps[current_step]
			if current.wait_time > 0:  # Still on a wait step
				next_step()


## Complete the current tutorial
func _complete_tutorial() -> void:
	print("[TutorialManager] Tutorial completed: %s" % current_tutorial)

	# Mark as completed
	if not current_tutorial in completed_tutorials:
		completed_tutorials.append(current_tutorial)
		_save_completed()

	# Play celebration
	if AudioManager:
		AudioManager.play_sfx("tutorial_complete")

	# Emit signal
	tutorial_completed.emit(current_tutorial)

	# Clean up
	if tutorial_ui:
		tutorial_ui.hide_tutorial()

	is_active = false
	current_tutorial = ""
	current_step = 0


## Skip tutorial
func skip_tutorial() -> void:
	if not is_active:
		return

	print("[TutorialManager] Tutorial skipped: %s" % current_tutorial)
	tutorial_skipped.emit(current_tutorial)

	if tutorial_ui:
		tutorial_ui.hide_tutorial()

	is_active = false
	current_tutorial = ""
	current_step = 0


## Check if action matches current step requirement
func check_action(action: String, target: String = "") -> void:
	if not is_active:
		return

	var steps: Array = tutorials[current_tutorial]
	if current_step >= steps.size():
		return

	var step: TutorialStep = steps[current_step]

	# Check if this action completes the step
	if step.action_required == action:
		if step.action_target.is_empty() or step.action_target == target:
			# Play small celebration
			if step.celebration_type == "small":
				if AudioManager:
					AudioManager.play_sfx("tutorial_ding")
			elif step.celebration_type == "medium":
				if AudioManager:
					AudioManager.play_sfx("tutorial_good")
			elif step.celebration_type == "big":
				if AudioManager:
					AudioManager.play_sfx("tutorial_amazing")

			next_step()


## Check if a tutorial has been completed
func is_completed(tutorial_id: String) -> bool:
	return tutorial_id in completed_tutorials


## Check if first time playing
func is_first_time() -> bool:
	return not is_completed("first_time")


## Start first-time tutorial if needed
func _on_game_started() -> void:
	if is_first_time():
		# Small delay to let scene load
		await get_tree().create_timer(1.0).timeout
		start_tutorial("first_time")


## Save completed tutorials
func _save_completed() -> void:
	# Save to GameManager's persistent data
	if GameManager:
		GameManager.set_meta("completed_tutorials", completed_tutorials)


## Load completed tutorials
func _load_completed() -> void:
	if GameManager and GameManager.has_meta("completed_tutorials"):
		completed_tutorials = GameManager.get_meta("completed_tutorials")


## Manually trigger a tutorial (for parent/testing)
func replay_tutorial(tutorial_id: String) -> void:
	# Remove from completed so it plays fully
	completed_tutorials.erase(tutorial_id)
	start_tutorial(tutorial_id)


## Get tutorial progress
func get_progress() -> Dictionary:
	return {
		"completed": completed_tutorials.size(),
		"total": tutorials.size(),
		"list": completed_tutorials.duplicate()
	}
