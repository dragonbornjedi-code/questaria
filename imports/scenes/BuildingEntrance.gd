extends Area3D
class_name BuildingEntrance
## Handles building entrances - player can interact to enter or talk to NPC
## Attach to a building and set the category for quest filtering

signal player_entered(category: String)
signal player_exited()
signal interaction_available(category: String, building_name: String)
signal interaction_unavailable()

@export_group("Building Settings")
@export var category: String = "L"  # Category code: L, M, S, T, H, LC, PF, etc.
@export var building_name: String = "Literacy Hall"
@export var npc_name: String = "Lexia"

@export_group("Interaction")
@export var interaction_prompt: String = "Press E to enter"
@export var interaction_radius: float = 3.0

var player_in_range := false
var _player_ref: Node3D = null

const CATEGORY_NAMES := {
	"L": "Literacy",
	"M": "Math",
	"S": "Science",
	"T": "Tech",
	"H": "History",
	"LC": "Language",
	"PF": "Physical Fitness",
	"YM": "Yoga",
	"GM": "Gross Motor",
	"FM": "Fine Motor",
	"ER": "Emotional Regulation",
	"SS": "Social Skills",
	"SC": "Self-Care",
	"MM": "Meditation",
	"HS": "Household",
	"SA": "Safety",
	"MR": "Money",
	"TM": "Time Management",
	"VA": "Visual Arts",
	"MP": "Music"
}


func _ready() -> void:
	# Create collision shape if not present
	if not has_node("CollisionShape3D"):
		var collision := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = interaction_radius
		collision.shape = sphere
		collision.name = "CollisionShape3D"
		add_child(collision)

	# Connect signals
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	# Set collision layer/mask
	collision_layer = 0
	collision_mask = 2  # Player layer


func _input(event: InputEvent) -> void:
	if not player_in_range:
		return

	if event.is_action_pressed("interact"):  # E key by default
		_on_interact()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		_player_ref = body
		emit_signal("interaction_available", category, building_name)
		EventBus.emit_signal("ui_prompt", interaction_prompt)
		print("[BuildingEntrance] Player near %s" % building_name)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		_player_ref = null
		emit_signal("interaction_unavailable")
		EventBus.emit_signal("ui_prompt_hide")


func _on_interact() -> void:
	if not player_in_range:
		return

	print("[BuildingEntrance] Player interacting with %s" % building_name)
	emit_signal("player_entered", category)
	EventBus.emit_signal("building_entered", category, building_name)

	# Show quests for this category
	var quests := _get_available_quests()
	if quests.size() > 0:
		EventBus.emit_signal("show_quest_selection", category, quests)
	else:
		EventBus.emit_signal("show_npc_dialogue", npc_name, _get_no_quests_dialogue())


func _get_available_quests() -> Array:
	if not QuestManager:
		return []

	var all_quests: Array = []
	for quest_id in QuestManager.quest_database:
		var quest: Resource = QuestManager.quest_database[quest_id]
		if quest.category == category:
			if quest.can_start(GameManager.player_level, QuestManager.completed_quests):
				if not quest_id in QuestManager.completed_quests:
					if not quest_id in QuestManager.active_quests:
						all_quests.append(quest_id)
	return all_quests


func _get_no_quests_dialogue() -> String:
	var cat_name: String = CATEGORY_NAMES.get(category, category)
	return "Welcome to %s! You've completed all available quests here. Come back later for more!" % cat_name


func get_category_name() -> String:
	return CATEGORY_NAMES.get(category, category)
