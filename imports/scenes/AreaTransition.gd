extends Area3D
class_name AreaTransition
## Handles zone transitions with fade effects
## Place at zone boundaries to trigger area changes

signal transition_started(target_area: String)
signal transition_completed(target_area: String)

@export_group("Transition Settings")
@export var target_scene: String = ""  # Path to target scene
@export var target_spawn_point: String = "SpawnPoint"  # Node name in target
@export var transition_type := TransitionType.FADE
@export var transition_duration := 0.5

@export_group("Visual")
@export var show_prompt := true
@export var prompt_text := "Press E to enter"
@export var prompt_action := "interact"

enum TransitionType { FADE, SLIDE, INSTANT }

var player_in_zone := false
var _is_transitioning := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	# Create collision shape if not present
	if get_child_count() == 0:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(3, 3, 1)
		collision.shape = shape
		add_child(collision)


func _process(_delta: float) -> void:
	if player_in_zone and not _is_transitioning:
		if Input.is_action_just_pressed(prompt_action):
			start_transition()


func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and body.name == "Player":
		player_in_zone = true
		if show_prompt:
			_show_interaction_prompt()
		EventBus.emit_signal("area_entered", name)


func _on_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D and body.name == "Player":
		player_in_zone = false
		_hide_interaction_prompt()
		EventBus.emit_signal("area_exited", name)


func start_transition() -> void:
	if _is_transitioning or target_scene.is_empty():
		return

	_is_transitioning = true
	emit_signal("transition_started", target_scene)

	match transition_type:
		TransitionType.FADE:
			await _fade_transition()
		TransitionType.SLIDE:
			await _slide_transition()
		TransitionType.INSTANT:
			_load_target_scene()

	emit_signal("transition_completed", target_scene)


func _fade_transition() -> void:
	# Create fade overlay
	var canvas := CanvasLayer.new()
	canvas.layer = 100
	add_child(canvas)

	var rect := ColorRect.new()
	rect.color = Color.BLACK
	rect.color.a = 0.0
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(rect)

	# Fade out
	var tween := create_tween()
	tween.tween_property(rect, "color:a", 1.0, transition_duration)
	await tween.finished

	# Load scene
	_load_target_scene()

	# Fade in happens in new scene


func _slide_transition() -> void:
	# TODO: Implement slide transition
	_load_target_scene()


func _load_target_scene() -> void:
	# Store spawn point for GameManager
	GameManager.set_spawn_point(target_spawn_point)

	# Request save before transition
	EventBus.emit_signal("save_requested")

	# Change scene
	get_tree().change_scene_to_file(target_scene)


func _show_interaction_prompt() -> void:
	# TODO: Show UI prompt
	pass


func _hide_interaction_prompt() -> void:
	# TODO: Hide UI prompt
	pass
