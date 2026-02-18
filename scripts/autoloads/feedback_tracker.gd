extends Node
## FeedbackTracker — Five-to-One Positive Feedback Engine Autoload
##
## Research basis: John Gottman's 5:1 positivity ratio.
## In healthy learning environments, every corrective prompt should be
## preceded by at least 5 positive interactions. Below 3:1 → alert parent.
##
## Tracks events in a sliding window of the last WINDOW_SIZE interactions
## so the ratio stays relevant during long sessions (not diluted by old events).
##
## Usage:
##   FeedbackTracker.record_positive("quest_complete")
##   FeedbackTracker.record_corrective("scaffolding_shown")
##   FeedbackTracker.get_ratio()  # → 4.5
##   FeedbackTracker.ratio_warning  # → true if ratio < 3.0

signal ratio_warning_triggered(ratio: float)
signal ratio_recovered(ratio: float)

const WINDOW_SIZE: int = 20       # Sliding window: last 20 interactions
const ALERT_THRESHOLD: float = 3.0
const RECOVERY_THRESHOLD: float = 4.0

var _events: Array[Dictionary] = []
var ratio_warning: bool = false


## Record a positive event.
## positive_type examples: "xp_earned", "encouragement", "quest_complete",
##   "celebration", "movement_complete", "regulation_checkin_done"
func record_positive(positive_type: String) -> void:
	_push_event("positive", positive_type)
	_check_ratio()


## Record a corrective event.
## corrective_type examples: "scaffolding_shown", "hint_offered", "step_retry"
## NOTE: NEVER record "wrong answer" or "failed" — use "scaffolding_shown" instead.
func record_corrective(corrective_type: String) -> void:
	_push_event("corrective", corrective_type)
	_check_ratio()


## Current positive-to-corrective ratio over the sliding window.
## Returns INF if no corrective events (all positive — ideal).
func get_ratio() -> float:
	var positives := _count_type("positive")
	var correctives := _count_type("corrective")
	if correctives == 0:
		return INF
	return float(positives) / float(correctives)


## Full event log for parent dashboard.
func get_event_log() -> Array[Dictionary]:
	return _events.duplicate()


## Summary counts for current window.
func get_summary() -> Dictionary:
	return {
		"positives": _count_type("positive"),
		"correctives": _count_type("corrective"),
		"ratio": get_ratio(),
		"window_size": _events.size(),
		"warning_active": ratio_warning
	}


func _push_event(event_type: String, label: String) -> void:
	_events.append({
		"type": event_type,
		"label": label,
		"timestamp": Time.get_ticks_msec()
	})
	# Keep only the last WINDOW_SIZE events
	while _events.size() > WINDOW_SIZE:
		_events.pop_front()


func _count_type(event_type: String) -> int:
	var count := 0
	for event in _events:
		if event.get("type", "") == event_type:
			count += 1
	return count


func _check_ratio() -> void:
	var current_ratio := get_ratio()
	var was_warning := ratio_warning

	if current_ratio < ALERT_THRESHOLD and not ratio_warning:
		ratio_warning = true
		ratio_warning_triggered.emit(current_ratio)
	elif current_ratio >= RECOVERY_THRESHOLD and ratio_warning:
		ratio_warning = false
		ratio_recovered.emit(current_ratio)
