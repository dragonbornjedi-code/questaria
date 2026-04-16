extends CanvasLayer
class_name PlayerHUD
## Displays player Level, XP bar, and Gold count
## Connects to GameManager signals for real-time updates

@onready var level_label: Label = $TopBar/LevelPanel/LevelLabel
@onready var xp_bar: ProgressBar = $TopBar/XPBar
@onready var xp_label: Label = $TopBar/XPBar/XPLabel
@onready var gold_label: Label = $TopBar/GoldPanel/GoldLabel
@onready var quest_label: Label = $ActiveQuest/QuestLabel


func _ready() -> void:
	# Connect to GameManager signals
	if GameManager:
		GameManager.xp_changed.connect(_on_xp_changed)
		GameManager.gold_changed.connect(_on_gold_changed)

	# Connect to QuestManager signals
	if QuestManager:
		QuestManager.quest_accepted.connect(_on_quest_accepted)
		QuestManager.quest_completed.connect(_on_quest_completed)

	# Initial update
	call_deferred("_update_all")


func _update_all() -> void:
	if not GameManager:
		return

	# Update level
	level_label.text = "Lv.%d" % GameManager.player_data.level

	# Update XP bar
	var progress := GameManager.get_xp_progress()
	xp_bar.value = progress * 100
	var current_xp: int = GameManager.player_data.xp
	var needed_xp: int = GameManager.get_xp_for_level(GameManager.player_data.level + 1)
	xp_label.text = "%d / %d" % [current_xp, needed_xp]

	# Update gold
	gold_label.text = "%d" % GameManager.player_data.gold

	# Update active quest
	_update_active_quest()


func _on_xp_changed(xp: int, level: int) -> void:
	# Animate level change
	var old_level_text := level_label.text
	level_label.text = "Lv.%d" % level

	if old_level_text != level_label.text:
		# Flash level label on level up
		_flash_label(level_label)

	# Update XP bar
	var progress := GameManager.get_xp_progress()
	var tween := create_tween()
	tween.tween_property(xp_bar, "value", progress * 100, 0.3)

	var needed_xp: int = GameManager.get_xp_for_level(level + 1)
	xp_label.text = "%d / %d" % [xp, needed_xp]


func _on_gold_changed(new_amount: int) -> void:
	var old_gold := int(gold_label.text)
	gold_label.text = "%d" % new_amount

	# Flash gold if gained
	if new_amount > old_gold:
		_flash_label(gold_label)


func _on_quest_accepted(quest_id: String) -> void:
	_update_active_quest()


func _on_quest_completed(_quest_id: String, _rewards: Dictionary) -> void:
	_update_active_quest()


func _update_active_quest() -> void:
	if not QuestManager:
		quest_label.text = ""
		return

	# Show first active quest
	if QuestManager.active_quests.size() > 0:
		var quest_id: String = QuestManager.active_quests.keys()[0]
		var quest = QuestManager.get_quest(quest_id)
		if quest:
			quest_label.text = quest.quest_name
		else:
			quest_label.text = ""
	else:
		quest_label.text = "No active quest"


func _flash_label(label: Label) -> void:
	"""Flash a label to draw attention to changes."""
	var original_color := label.modulate
	var tween := create_tween()
	tween.tween_property(label, "modulate", Color.YELLOW, 0.1)
	tween.tween_property(label, "modulate", original_color, 0.3)
