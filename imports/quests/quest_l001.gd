extends Resource
class_name QuestL001

## Letter Adventure
## Category: Literacy
## Generated: 2025-12-27T14:22:55.046469

signal objective_completed(objective_id: String)
signal quest_completed(quest_id: String, rewards: Dictionary)
signal progress_updated(completed: int, total: int)

@export var quest_id: String = "L001"
@export var quest_name: String = "Letter Adventure"
@export var category: String = "Literacy"
@export var xp_reward: int = 20
@export var gold_reward: int = 10

var objectives: Dictionary = {
        "find_letter_A": false,
        "trace_letter": false,
        "say_sound": false,
}

var is_active: bool = false
var is_completed: bool = false
var started_at: String = ""
var completed_at: String = ""

func start_quest() -> void:
    is_active = true
    started_at = Time.get_datetime_string_from_system()
    print("[Quest] Started: %s" % quest_name)

func complete_objective(objective_id: String) -> bool:
    if objective_id in objectives and not objectives[objective_id]:
        objectives[objective_id] = true
        objective_completed.emit(objective_id)
        _update_progress()
        _check_completion()
        return true
    return false

func _update_progress() -> void:
    var completed := 0
    var total := objectives.size()
    for obj in objectives.values():
        if obj:
            completed += 1
    progress_updated.emit(completed, total)

func _check_completion() -> void:
    for obj in objectives.values():
        if not obj:
            return

    # All objectives complete!
    is_completed = true
    is_active = false
    completed_at = Time.get_datetime_string_from_system()

    var rewards := {
        "xp": xp_reward,
        "gold": gold_reward,
        "quest_id": quest_id
    }

    quest_completed.emit(quest_id, rewards)
    print("[Quest] COMPLETED: %s! +%d XP, +%d Gold!" % [quest_name, xp_reward, gold_reward])

func get_progress() -> Dictionary:
    var completed := 0
    for obj in objectives.values():
        if obj:
            completed += 1
    return {
        "completed": completed,
        "total": objectives.size(),
        "percent": float(completed) / float(objectives.size()) * 100.0
    }

func reset() -> void:
    for key in objectives.keys():
        objectives[key] = false
    is_active = false
    is_completed = false
    started_at = ""
    completed_at = ""
