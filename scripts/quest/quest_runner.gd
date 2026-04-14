class_name QuestRunner
extends Node
## QuestRunner — executes quest steps, handles scaffolding, integrates DosingTracker
##
## Flow:
##   load_quest(data, profile) → regulation gate already passed by caller
##   → start() → step display loop → step_complete() → ...
##   → quest_complete() | scaffolding_triggered() | movement_break()
##
## Scaffolding mode: after MAX_ATTEMPTS failed/skipped steps, pulls
## scaffolding text from quest JSON and fires IGNAVAR dialogue.
## XP is NEVER penalized during scaffolding — it's the curriculum.
##
## Signals:
##   quest_started(quest_id)
##   step_changed(step_idx, step_data)
##   step_completed(step_idx)
##   scaffolding_triggered(text, step_idx)
##   movement_break_needed(activity)
##   quest_completed(quest_id, xp, profile)
##   quest_skipped(quest_id)

signal quest_started(quest_id: String)
signal step_changed(step_idx: int, step_data: Dictionary)
signal step_completed(step_idx: int)
signal scaffolding_triggered(scaffolding_text: String, step_idx: int)
signal movement_break_needed(activity: String)
signal quest_completed(quest_id: String, xp: int, profile: PlayerProfile)
signal quest_skipped(quest_id: String)

const MAX_ATTEMPTS := 3

var _quest_data: Dictionary = {}
var _profile: PlayerProfile
var _current_step: int = 0
var _step_attempts: Dictionary = {}  # step_idx → attempt count
var _regulation_state: String = "sunny"
var _started_at: int = 0
var _movement_break_inserted: bool = false
var _missing_autoload_warnings: Dictionary = {}


## Load quest data and player profile. Does not start yet.
func load_quest(quest_data: Dictionary, profile: PlayerProfile) -> bool:
	if quest_data == null or quest_data.is_empty():
		push_error("QuestRunner: null or empty quest data")
		return false
	if not quest_data.has("id") or not quest_data.has("steps"):
		push_error("QuestRunner: quest missing required fields")
		return false

	_quest_data = quest_data
	_profile = profile
	_current_step = 0
	_step_attempts.clear()
	_movement_break_inserted = false
	return true


## Start quest execution. Call after load_quest() and regulation check-in.
func start(regulation_state: String = "sunny") -> void:
	if _quest_data.is_empty():
		push_error("QuestRunner: call load_quest() before start()")
		return

	_regulation_state = regulation_state
	_started_at = Time.get_ticks_msec()

	var quest_id: String = _quest_data.get("id", "")
	var realm: String = _quest_data.get("realm", "")
	var feedback := _feedback_tracker()
	var bridge := _phoenix_bridge()
	quest_started.emit(quest_id)
	if feedback and feedback.has_method("record_positive"):
		feedback.record_positive("quest_started")
	
	if bridge and bridge.has_method("publish_quest_start"):
		bridge.publish_quest_start(quest_id, realm)

	# Check and publish regulation state if it's 'stormy'
	if _regulation_state == "stormy":
		if bridge and bridge.has_method("publish_regulation_change"):
			bridge.publish_regulation_change("stormy")

	# "partly_cloudy" → insert movement break at step 0 before any instruction
	if regulation_state == "partly_cloudy" and not _movement_break_inserted:
		_movement_break_inserted = true
		var suggestion := ""
		var dosing := _dosing_tracker()
		if dosing and dosing.has_method("get_movement_suggestion"):
			suggestion = str(dosing.get_movement_suggestion())
		movement_break_needed.emit(suggestion)
		if bridge and bridge.has_method("publish_movement_break"):
			bridge.publish_movement_break(suggestion)
		# After break, caller calls resume_after_break()
		return

	_show_current_step()

## Call after a movement break completes to continue quest.
func resume_after_break() -> void:
	_show_current_step()


## Call when the player completes the current step.
func step_complete() -> void:
	var feedback := _feedback_tracker()
	_step_attempts.erase(_current_step)
	step_completed.emit(_current_step)
	if feedback and feedback.has_method("record_positive"):
		feedback.record_positive("step_completed")

	_current_step += 1

	if _current_step >= _get_steps().size():
		_finish_quest()
	else:
		_show_current_step()


## Call when the player skips or struggles with current step.
## After MAX_ATTEMPTS, scaffolding fires.
func step_struggled() -> void:
	var feedback := _feedback_tracker()
	var attempts: int = _step_attempts.get(_current_step, 0) + 1
	_step_attempts[_current_step] = attempts

	if feedback and feedback.has_method("record_corrective"):
		feedback.record_corrective("scaffolding_shown")

	if attempts >= MAX_ATTEMPTS:
		var scaffolding: String = _quest_data.get("scaffolding", "")
		if not scaffolding.is_empty():
			scaffolding_triggered.emit(scaffolding, _current_step)
		else:
			# No scaffolding text — just advance with encouragement
			if feedback and feedback.has_method("record_positive"):
				feedback.record_positive("encouragement")
			step_complete()
	# else: just re-show the step (caller will re-display)


## Skip the entire quest.
func skip_quest() -> void:
	quest_skipped.emit(_quest_data.get("id", ""))


# ── Private ──────────────────────────────────────────────────────────────────

func _show_current_step() -> void:
	var steps := _get_steps()
	if _current_step >= steps.size():
		_finish_quest()
		return

	var step: Dictionary = steps[_current_step]
	var dosing := _dosing_tracker()
	var bridge := _phoenix_bridge()

	# Check if DosingTracker wants a movement break mid-quest
	var movement_needed := false
	if dosing:
		movement_needed = bool(dosing.get("movement_needed"))
	if movement_needed and not _is_movement_step(step):
		if dosing.has_method("mark_movement_done"):
			dosing.mark_movement_done()
		var suggestion := ""
		if dosing.has_method("get_movement_suggestion"):
			suggestion = str(dosing.get_movement_suggestion())
		movement_break_needed.emit(suggestion)
		if bridge and bridge.has_method("publish_movement_break"):
			bridge.publish_movement_break(suggestion)
		# After break, caller calls resume_after_break()
		return

	step_changed.emit(_current_step, step)


func _finish_quest() -> void:
	var quest_id: String = str(_quest_data.get("id", ""))
	var xp: int = int(_quest_data.get("xp", 30))
	var realm: String = str(_quest_data.get("realm", ""))
	var dosing := _dosing_tracker()
	var feedback := _feedback_tracker()
	var bridge := _phoenix_bridge()

	# DosingTracker: record cognitive demand
	if dosing and dosing.has_method("record_quest_complete"):
		dosing.record_quest_complete(realm)

	# FeedbackTracker: positive for completion
	if feedback and feedback.has_method("record_positive"):
		feedback.record_positive("quest_complete")

	# Update profile
	if _profile:
		_profile.add_quest_complete(quest_id, xp, _regulation_state)
		var current_progress: int = _profile.realm_progress.get(realm, 0)
		_profile.realm_progress[realm] = current_progress + 1

	quest_completed.emit(quest_id, xp, _profile)
	if bridge and bridge.has_method("publish_quest_complete"):
		bridge.publish_quest_complete(quest_id, xp, realm)

	# Log to Victoria AI Work Tracker (fire and forget via HTTP — non-blocking)
	_log_completion_to_victoria(quest_id, xp, realm)


func _log_completion_to_victoria(quest_id: String, xp: int, realm: String) -> void:
	var http := HTTPRequest.new()
	if get_tree() and get_tree().root:
		get_tree().root.add_child(http)
		http.timeout = 3.0
		http.request_completed.connect(func(_r, _c, _h, _b): http.queue_free())
		var body := JSON.stringify({
			"instanceId": "questaria-game",
			"action": "quest_complete",
			"description": "Completed quest " + quest_id + " in " + realm + " (+%d XP)" % xp,
			"tags": ["questaria", "quest", realm],
			"filesModified": []
		})
		http.request(
			"http://127.0.0.1:3001/api/ai-work/log",
			["Content-Type: application/json"],
			HTTPClient.METHOD_POST, body
		)


func _get_steps() -> Array:
	return _quest_data.get("steps", [])


func _is_movement_step(step: Dictionary) -> bool:
	var instruction: String = step.get("instruction", "").to_lower()
	return (instruction.contains("movement break") or
			instruction.contains("move") or
			instruction.contains("jump") or
			instruction.contains("shake") or
			step.get("is_movement_break", false))


func get_current_step_data() -> Dictionary:
	var steps := _get_steps()
	if _current_step < steps.size():
		return steps[_current_step]
	return {}


func get_quest_id() -> String:
	return _quest_data.get("id", "")


func get_progress() -> Dictionary:
	var steps := _get_steps()
	return {
		"current": _current_step,
		"total": steps.size(),
		"percent": (float(_current_step) / float(max(steps.size(), 1))) * 100.0
	}


func _get_autoload(name: String) -> Node:
	var tree := get_tree()
	if tree == null or tree.root == null:
		if not _missing_autoload_warnings.get(name, false):
			_missing_autoload_warnings[name] = true
			push_warning("QuestRunner: Tree/root unavailable while resolving autoload '%s'" % name)
		return null
	var autoload := tree.root.get_node_or_null(name)
	if autoload == null and not _missing_autoload_warnings.get(name, false):
		_missing_autoload_warnings[name] = true
		push_warning("QuestRunner: Missing autoload '%s'" % name)
	return autoload


func _feedback_tracker() -> Node:
	return _get_autoload("FeedbackTracker")


func _dosing_tracker() -> Node:
	return _get_autoload("DosingTracker")


func _phoenix_bridge() -> Node:
	return _get_autoload("PhoenixBridge")
