extends Control
class_name AchievementPopup
## Shows a popup when an achievement is unlocked

@onready var panel: PanelContainer = $Panel
@onready var icon_label: Label = $Panel/HBox/IconLabel
@onready var name_label: Label = $Panel/HBox/VBox/NameLabel
@onready var desc_label: Label = $Panel/HBox/VBox/DescLabel

var popup_queue: Array = []
var is_showing := false


func _ready() -> void:
	visible = false
	add_to_group("achievement_popup")

	# Connect to achievement manager
	if AchievementManager:
		AchievementManager.achievement_unlocked.connect(_on_achievement_unlocked)


func _on_achievement_unlocked(achievement_id: String, achievement_data: Dictionary) -> void:
	"""Queue an achievement popup."""
	popup_queue.append(achievement_data)

	if not is_showing:
		_show_next()


func _show_next() -> void:
	"""Show the next achievement in queue."""
	if popup_queue.is_empty():
		is_showing = false
		return

	is_showing = true
	var achievement = popup_queue.pop_front()

	# Set content
	if icon_label:
		icon_label.text = achievement.get("icon", "🏆")
	if name_label:
		name_label.text = "Achievement Unlocked!"
	if desc_label:
		desc_label.text = "%s\n%s" % [achievement.name, achievement.description]

	# Animate in
	visible = true
	modulate.a = 0.0

	if panel:
		panel.position.y = -100

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, 0.3)
	if panel:
		tween.tween_property(panel, "position:y", 0.0, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	# Wait then hide
	await get_tree().create_timer(3.0).timeout

	tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await tween.finished

	visible = false

	# Show next if any
	_show_next()
