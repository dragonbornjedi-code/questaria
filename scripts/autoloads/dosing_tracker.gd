extends Node
## DosingTracker — NMT Dosing Tracker Autoload
##
## Research basis: Dr. Bruce Perry's Neurosequential Model of Therapeutics.
## Rhythmic, patterned somatosensory input regulates the brainstem.
## After every 2 high-cognitive-demand quests, auto-suggests a 60-second
## movement activity. 30-second doses outperform one long gym class.
##
## HIGH_DEMAND realms: thinking_tower, life_lodge (cortical load)
## LOW_DEMAND realms: heart_garden, sensory_sanctuary, adventure_grounds, creation_studio
##
## Usage:
##   DosingTracker.record_quest_complete("thinking_tower")
##   DosingTracker.movement_needed  # → true after 2 high-demand
##   DosingTracker.get_movement_suggestion()  # → "star jumps"
##   DosingTracker.mark_movement_done()

signal movement_suggested(activity: String)

const HIGH_DEMAND_REALMS: Array[String] = ["thinking_tower", "life_lodge"]
const MOVEMENT_THRESHOLD: int = 2

# Rotation pool of 60-second movement activities
const MOVEMENT_ACTIVITIES: Array[String] = [
	"star jumps",
	"animal walks",
	"spinning with arms out",
	"knee drumming",
	"jumping like a frog",
	"bear crawl to the wall and back",
	"shake your whole body like jelly",
	"march in place with high knees",
	"do the robot dance",
	"stomp like a giant then tiptoe like a mouse",
	"spin slowly like a planet, then fast like a top",
	"push your palms together as hard as you can for 5 seconds"
]

var _high_demand_count: int = 0
var _movement_index: int = 0
var movement_needed: bool = false
var _session_log: Array[Dictionary] = []


func _ready() -> void:
	_high_demand_count = 0
	movement_needed = false


## Call after every quest completes.
func record_quest_complete(realm: String) -> void:
	var is_high_demand := realm in HIGH_DEMAND_REALMS
	_session_log.append({
		"realm": realm,
		"high_demand": is_high_demand,
		"timestamp": Time.get_ticks_msec()
	})

	if is_high_demand:
		_high_demand_count += 1
		if _high_demand_count >= MOVEMENT_THRESHOLD:
			movement_needed = true
			var suggestion := get_movement_suggestion()
			movement_suggested.emit(suggestion)


## Returns the next movement suggestion from the rotating pool.
func get_movement_suggestion() -> String:
	var activity := MOVEMENT_ACTIVITIES[_movement_index % MOVEMENT_ACTIVITIES.size()]
	return activity


## Call after player completes a movement break.
func mark_movement_done() -> void:
	_high_demand_count = 0
	movement_needed = false
	_movement_index = (_movement_index + 1) % MOVEMENT_ACTIVITIES.size()


## How many high-demand quests since last movement break.
func get_pending_demand() -> int:
	return _high_demand_count


## Full session log for parent dashboard.
func get_session_log() -> Array[Dictionary]:
	return _session_log.duplicate()
