extends Control
class_name QuestTimer
## Countdown timer for timed quests (physical activities, challenges)
## Shows big friendly numbers for kids

signal timer_completed
signal timer_cancelled

@onready var time_label: Label = $VBox/TimeLabel
@onready var quest_label: Label = $VBox/QuestLabel
@onready var progress_bar: ProgressBar = $VBox/ProgressBar
@onready var encouragement_label: Label = $VBox/EncouragementLabel
@onready var pause_button: Button = $VBox/ButtonRow/PauseButton
@onready var stop_button: Button = $VBox/ButtonRow/StopButton

var total_time := 60.0  # Default 1 minute
var remaining_time := 60.0
var is_running := false
var is_paused := false
var current_quest_id := ""
var current_quest_name := ""

# Encouragement messages (rotate through these)
var encouragements := [
	"You're doing great!",
	"Keep going!",
	"Almost there!",
	"You can do it!",
	"Fantastic effort!",
	"So strong!",
	"Amazing!",
	"Way to go!",
	"Super star!",
	"Hero in training!",
]
var encouragement_timer := 0.0
var encouragement_interval := 5.0


func _ready() -> void:
	visible = false
	add_to_group("quest_timer")

	if pause_button:
		pause_button.pressed.connect(_on_pause_pressed)
	if stop_button:
		stop_button.pressed.connect(_on_stop_pressed)


func _process(delta: float) -> void:
	if not is_running or is_paused:
		return

	remaining_time -= delta

	# Update display
	_update_display()

	# Rotate encouragement
	encouragement_timer += delta
	if encouragement_timer >= encouragement_interval:
		encouragement_timer = 0.0
		_show_random_encouragement()

	# Check completion
	if remaining_time <= 0:
		remaining_time = 0
		_timer_complete()


func start_timer(quest_id: String, quest_name: String, duration_seconds: float) -> void:
	"""Start a countdown timer for a quest."""
	current_quest_id = quest_id
	current_quest_name = quest_name
	total_time = duration_seconds
	remaining_time = duration_seconds
	is_running = true
	is_paused = false
	visible = true

	if quest_label:
		quest_label.text = quest_name

	if pause_button:
		pause_button.text = "⏸ Pause"

	_update_display()
	_show_random_encouragement()

	# Play start sound
	if AudioManager:
		AudioManager.play_sfx("quest_accept")

	print("[QuestTimer] Started: %s (%.0f seconds)" % [quest_name, duration_seconds])


func _update_display() -> void:
	"""Update timer display."""
	# Format time as M:SS
	var minutes := int(remaining_time) / 60
	var seconds := int(remaining_time) % 60

	if time_label:
		if minutes > 0:
			time_label.text = "%d:%02d" % [minutes, seconds]
		else:
			time_label.text = "%d" % seconds
			# Flash when under 10 seconds
			if seconds <= 10:
				time_label.modulate = Color.RED if fmod(remaining_time, 1.0) < 0.5 else Color.WHITE

	if progress_bar:
		progress_bar.value = (remaining_time / total_time) * 100.0


func _show_random_encouragement() -> void:
	"""Show a random encouragement message."""
	if encouragement_label:
		encouragement_label.text = encouragements[randi() % encouragements.size()]

		# Animate it
		var tween := create_tween()
		encouragement_label.modulate.a = 0.0
		tween.tween_property(encouragement_label, "modulate:a", 1.0, 0.3)


func _timer_complete() -> void:
	"""Timer finished successfully!"""
	is_running = false

	if time_label:
		time_label.text = "DONE!"
		time_label.modulate = Color.GREEN

	if encouragement_label:
		encouragement_label.text = "AMAZING JOB!"

	# Play celebration sound
	if AudioManager:
		AudioManager.play_sfx("quest_complete")

	# Hide after delay
	await get_tree().create_timer(2.0).timeout

	visible = false
	timer_completed.emit()

	print("[QuestTimer] Completed: %s" % current_quest_name)


func _on_pause_pressed() -> void:
	"""Toggle pause."""
	is_paused = not is_paused

	if pause_button:
		pause_button.text = "▶ Resume" if is_paused else "⏸ Pause"

	if encouragement_label:
		encouragement_label.text = "Paused - Take a breath!" if is_paused else encouragements[0]


func _on_stop_pressed() -> void:
	"""Cancel the timer."""
	is_running = false
	is_paused = false
	visible = false

	if AudioManager:
		AudioManager.play_sfx("error")

	timer_cancelled.emit()
	print("[QuestTimer] Cancelled: %s" % current_quest_name)


## Add extra time (mercy for struggling kids)
func add_time(seconds: float) -> void:
	remaining_time += seconds
	total_time += seconds

	if encouragement_label:
		encouragement_label.text = "+%d seconds! You got this!" % int(seconds)


## Check if timer is active
func is_active() -> bool:
	return is_running and visible
