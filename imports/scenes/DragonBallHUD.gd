extends Control
class_name DragonBallHUD
## HUD element showing Dragon Ball collection status
## Shows 7 balls - collected ones glow, uncollected are dimmed

@export var ball_size := 48
@export var ball_spacing := 8
@export var collected_color := Color(1.0, 0.8, 0.2, 1.0)  # Golden glow
@export var uncollected_color := Color(0.3, 0.3, 0.3, 0.5)  # Dimmed gray

@onready var ball_container: HBoxContainer = $BallContainer
@onready var collection_label: Label = $CollectionLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var ball_nodes: Array[TextureRect] = []


func _ready() -> void:
	_create_ball_display()
	_connect_signals()
	_update_display()


func _create_ball_display() -> void:
	# Create 7 ball display nodes
	for i in range(7):
		var ball := TextureRect.new()
		ball.name = "Ball%d" % (i + 1)
		ball.custom_minimum_size = Vector2(ball_size, ball_size)
		ball.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ball.modulate = uncollected_color

		# Create star label overlay
		var star_label := Label.new()
		star_label.name = "StarCount"
		star_label.text = str(i + 1)
		star_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		star_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		star_label.add_theme_font_size_override("font_size", 20)
		star_label.add_theme_color_override("font_color", Color.WHITE)
		star_label.anchors_preset = Control.PRESET_FULL_RECT
		ball.add_child(star_label)

		ball_container.add_child(ball)
		ball_nodes.append(ball)


func _connect_signals() -> void:
	DragonBallSystem.dragon_ball_collected.connect(_on_dragon_ball_collected)
	DragonBallSystem.all_dragon_balls_collected.connect(_on_all_collected)
	DragonBallSystem.dragon_balls_scattered.connect(_on_balls_scattered)
	DragonBallSystem.shenron_summoned.connect(_on_shenron_summoned)


func _update_display() -> void:
	var collected: Array = DragonBallSystem.collected_balls

	for i in range(7):
		var ball_number := i + 1
		var is_collected := ball_number in collected

		if is_collected:
			ball_nodes[i].modulate = collected_color
			# Add glow effect
			_add_glow_to_ball(ball_nodes[i])
		else:
			ball_nodes[i].modulate = uncollected_color
			_remove_glow_from_ball(ball_nodes[i])

	# Update label
	collection_label.text = "%d / 7 Dragon Balls" % collected.size()

	if collected.size() >= 7:
		collection_label.text = "SUMMON SHENRON!"
		collection_label.add_theme_color_override("font_color", Color.GOLD)


func _add_glow_to_ball(ball: TextureRect) -> void:
	# Simple pulsing glow effect using a tween
	var tween := create_tween().set_loops()
	tween.tween_property(ball, "modulate:a", 0.7, 0.5)
	tween.tween_property(ball, "modulate:a", 1.0, 0.5)


func _remove_glow_from_ball(ball: TextureRect) -> void:
	# Stop any tweens on this ball
	pass  # Tweens auto-cleanup


func _on_dragon_ball_collected(ball_number: int, total: int) -> void:
	# Animate the newly collected ball
	var ball_idx := ball_number - 1
	if ball_idx >= 0 and ball_idx < ball_nodes.size():
		var ball := ball_nodes[ball_idx]

		# Flash effect
		var tween := create_tween()
		tween.tween_property(ball, "modulate", Color.WHITE, 0.1)
		tween.tween_property(ball, "modulate", collected_color, 0.3)
		tween.tween_property(ball, "scale", Vector2(1.5, 1.5), 0.2)
		tween.tween_property(ball, "scale", Vector2(1.0, 1.0), 0.2)

	_update_display()

	# Show collection message
	if animation_player and animation_player.has_animation("ball_collected"):
		animation_player.play("ball_collected")


func _on_all_collected() -> void:
	# Epic animation when all 7 collected
	var tween := create_tween()

	# All balls pulse together
	for ball in ball_nodes:
		tween.parallel().tween_property(ball, "modulate", Color.WHITE, 0.2)

	tween.tween_callback(func():
		for ball in ball_nodes:
			ball.modulate = Color.GOLD
	)

	# Flash the whole container
	tween.tween_property(self, "modulate", Color(2, 2, 0), 0.3)
	tween.tween_property(self, "modulate", Color.WHITE, 0.3)

	if animation_player and animation_player.has_animation("all_collected"):
		animation_player.play("all_collected")


func _on_balls_scattered() -> void:
	# Animate balls flying away/dimming
	var tween := create_tween()

	for i in range(ball_nodes.size()):
		var ball := ball_nodes[i]
		var delay := i * 0.1
		tween.parallel().tween_property(ball, "modulate", uncollected_color, 0.5).set_delay(delay)
		tween.parallel().tween_property(ball, "position:y", ball.position.y - 50, 0.3).set_delay(delay)
		tween.parallel().tween_property(ball, "position:y", ball.position.y, 0.2).set_delay(delay + 0.3)

	await tween.finished
	_update_display()


func _on_shenron_summoned() -> void:
	# Hide HUD during Shenron cutscene
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)


## Show/hide the Dragon Ball HUD
func show_hud() -> void:
	visible = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.3)


func hide_hud() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await tween.finished
	visible = false
