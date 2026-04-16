extends CharacterBody3D
class_name BaseNPC
## Base NPC controller with interaction, animation, and dialogue
## Extend this for specific NPC types (quest givers, merchants, etc.)

signal interaction_started()
signal interaction_ended()
signal dialogue_requested(npc_id: String, dialogue_id: String)

@export_group("NPC Identity")
@export var npc_id := ""
@export var npc_name := "NPC"
@export var npc_title := ""  # "The Dragon Sage", "Math Wizard", etc.
@export var category := ""  # L, M, S, etc.

@export_group("Interaction")
@export var interaction_radius := 3.0
@export var can_interact := true
@export var auto_face_player := true
@export var greeting_dialogue := "default_greeting"

@export_group("Visuals")
@export var idle_animation := "idle"
@export var talk_animation := "talk"
@export var wave_animation := "wave"

@export_group("References")
@export var mesh: Node3D
@export var animation_player: AnimationPlayer
@export var interaction_area: Area3D
@export var speech_bubble: Node3D

var player_in_range := false
var is_talking := false
var _player_ref: Node3D
var _interaction_prompt: Label3D  # "Press E to Talk" floating label


func _ready() -> void:
	_setup_interaction_area()
	_setup_interaction_prompt()
	_play_animation(idle_animation)

	# Connect to EventBus
	EventBus.dialog_ended.connect(_on_dialog_ended)


func _setup_interaction_prompt() -> void:
	"""Create the floating 'Press E to Talk' label above NPC."""
	_interaction_prompt = Label3D.new()
	_interaction_prompt.text = "Talk" if OS.has_feature("mobile") else "Press E to Talk"
	_interaction_prompt.font_size = 48
	_interaction_prompt.modulate = Color(1, 1, 0.8)  # Warm white/yellow
	_interaction_prompt.outline_modulate = Color(0.2, 0.1, 0)  # Dark outline
	_interaction_prompt.outline_size = 8
	_interaction_prompt.position = Vector3(0, 2.5, 0)  # Float above NPC
	_interaction_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_interaction_prompt.no_depth_test = true  # Always visible
	_interaction_prompt.visible = false
	add_child(_interaction_prompt)

	# Add subtle bounce animation
	_animate_prompt()


func _process(delta: float) -> void:
	if player_in_range and auto_face_player and _player_ref:
		_face_target(_player_ref.global_position, delta)

	# Handle interaction input
	if player_in_range and can_interact and not is_talking:
		if Input.is_action_just_pressed("interact"):
			start_interaction()


func _setup_interaction_area() -> void:
	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)
	else:
		# Create interaction area
		interaction_area = Area3D.new()
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = interaction_radius
		collision.shape = shape
		interaction_area.add_child(collision)
		add_child(interaction_area)

		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and body.name == "Player":
		player_in_range = true
		_player_ref = body
		_show_interaction_prompt()
		_play_animation(wave_animation)
		await get_tree().create_timer(1.0).timeout
		if not is_talking:
			_play_animation(idle_animation)


func _on_body_exited(body: Node3D) -> void:
	if body is CharacterBody3D and body.name == "Player":
		player_in_range = false
		_player_ref = null
		_hide_interaction_prompt()
		if is_talking:
			end_interaction()


func _face_target(target_pos: Vector3, delta: float) -> void:
	var direction := target_pos - global_position
	direction.y = 0
	if direction.length() > 0.1:
		var target_rotation := atan2(direction.x, direction.z)
		if mesh:
			mesh.rotation.y = lerp_angle(mesh.rotation.y, target_rotation, 5.0 * delta)
		else:
			rotation.y = lerp_angle(rotation.y, target_rotation, 5.0 * delta)


func _play_animation(anim_name: String) -> void:
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)


func _show_interaction_prompt() -> void:
	"""Show the interaction prompt when player is nearby."""
	if _interaction_prompt:
		_interaction_prompt.visible = true
		# Play a little pop-in animation
		_interaction_prompt.scale = Vector3.ZERO
		var tween := create_tween()
		tween.tween_property(_interaction_prompt, "scale", Vector3.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	if speech_bubble:
		speech_bubble.visible = true

	# Play a notification sound
	if AudioManager:
		AudioManager.play_sfx("npc_notice")


func _hide_interaction_prompt() -> void:
	"""Hide the interaction prompt when player leaves."""
	if _interaction_prompt:
		_interaction_prompt.visible = false

	if speech_bubble:
		speech_bubble.visible = false


func _animate_prompt() -> void:
	"""Subtle floating animation for the prompt."""
	if not _interaction_prompt:
		return

	# Create looping bounce animation
	var tween := create_tween().set_loops()
	var start_y: float = _interaction_prompt.position.y
	tween.tween_property(_interaction_prompt, "position:y", start_y + 0.15, 0.6).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_interaction_prompt, "position:y", start_y, 0.6).set_ease(Tween.EASE_IN_OUT)


## Start talking to this NPC
func start_interaction() -> void:
	if is_talking:
		return

	is_talking = true
	emit_signal("interaction_started")
	_play_animation(talk_animation)

	# Notify systems
	EventBus.emit_signal("dialog_started", npc_id)
	emit_signal("dialogue_requested", npc_id, greeting_dialogue)

	# Lock player movement (via GameManager)
	GameManager.set_player_locked(true)


## End conversation
func end_interaction() -> void:
	is_talking = false
	emit_signal("interaction_ended")
	_play_animation(idle_animation)

	EventBus.emit_signal("dialog_ended", npc_id)
	GameManager.set_player_locked(false)


func _on_dialog_ended(ended_npc_id: String) -> void:
	if ended_npc_id == npc_id:
		end_interaction()


## Override in subclasses for custom behavior
func on_quest_given(quest_id: String) -> void:
	pass


func on_quest_completed(quest_id: String) -> void:
	# Celebration animation/effects
	_play_animation("celebrate")
	await get_tree().create_timer(2.0).timeout
	_play_animation(idle_animation)


## Get display info
func get_display_name() -> String:
	if npc_title.is_empty():
		return npc_name
	return "%s - %s" % [npc_name, npc_title]
