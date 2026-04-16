extends Node
class_name PlayerAnimationTree
## AnimationTree setup and controller for Player character
## States: Idle, Walk, Run, Jump, DoubleJump, TripleJump, Fall, Land

signal state_changed(from_state: String, to_state: String)

enum AnimState {
	IDLE,
	WALK,
	RUN,
	JUMP,
	DOUBLE_JUMP,
	TRIPLE_JUMP,
	FALL,
	LAND
}

const STATE_NAMES := {
	AnimState.IDLE: "idle",
	AnimState.WALK: "walk",
	AnimState.RUN: "run",
	AnimState.JUMP: "jump",
	AnimState.DOUBLE_JUMP: "double_jump",
	AnimState.TRIPLE_JUMP: "triple_jump",
	AnimState.FALL: "fall",
	AnimState.LAND: "land"
}

@export var animation_player: AnimationPlayer
@export var animation_tree: AnimationTree
@export var auto_setup := true

var current_state: AnimState = AnimState.IDLE
var state_machine: AnimationNodeStateMachinePlayback
var _is_grounded := true
var _jump_count := 0


func _ready() -> void:
	if auto_setup:
		call_deferred("_setup_animation_tree")


func _setup_animation_tree() -> void:
	"""Set up the AnimationTree with state machine."""
	if not animation_tree:
		animation_tree = _find_or_create_animation_tree()

	if not animation_tree:
		push_error("[PlayerAnimationTree] Could not find or create AnimationTree")
		return

	# Create the state machine
	var root = AnimationNodeStateMachine.new()
	_setup_state_machine(root)

	animation_tree.tree_root = root
	animation_tree.active = true

	# Get playback reference
	state_machine = animation_tree.get("parameters/playback")

	print("[PlayerAnimationTree] Animation tree setup complete")


func _find_or_create_animation_tree() -> AnimationTree:
	"""Find existing or create new AnimationTree."""
	# Try to find existing
	var parent = get_parent()
	if parent:
		var existing = parent.get_node_or_null("AnimationTree")
		if existing:
			return existing

		# Create new
		var new_tree = AnimationTree.new()
		new_tree.name = "AnimationTree"
		parent.add_child(new_tree)

		# Assign animation player
		if not animation_player:
			animation_player = parent.get_node_or_null("AnimationPlayer")

		if animation_player:
			new_tree.anim_player = animation_player.get_path()

		return new_tree

	return null


func _setup_state_machine(root: AnimationNodeStateMachine) -> void:
	"""Configure the state machine with all states and transitions."""
	# Add animation nodes for each state
	for state_id in STATE_NAMES:
		var state_name = STATE_NAMES[state_id]
		var anim_node = AnimationNodeAnimation.new()
		anim_node.animation = state_name  # Assumes animations are named same as states
		root.add_node(state_name, anim_node, _get_node_position(state_id))

	# Set up transitions
	_add_transitions(root)


func _get_node_position(state_id: AnimState) -> Vector2:
	"""Get visual position for state machine editor."""
	match state_id:
		AnimState.IDLE: return Vector2(0, 0)
		AnimState.WALK: return Vector2(200, -100)
		AnimState.RUN: return Vector2(200, 100)
		AnimState.JUMP: return Vector2(400, -150)
		AnimState.DOUBLE_JUMP: return Vector2(600, -150)
		AnimState.TRIPLE_JUMP: return Vector2(800, -150)
		AnimState.FALL: return Vector2(400, 150)
		AnimState.LAND: return Vector2(200, 200)
	return Vector2.ZERO


func _add_transitions(root: AnimationNodeStateMachine) -> void:
	"""Add transitions between states."""
	# From Idle
	root.add_transition("idle", "walk", _create_transition())
	root.add_transition("idle", "run", _create_transition())
	root.add_transition("idle", "jump", _create_transition(0.1))
	root.add_transition("idle", "fall", _create_transition(0.1))

	# From Walk
	root.add_transition("walk", "idle", _create_transition())
	root.add_transition("walk", "run", _create_transition())
	root.add_transition("walk", "jump", _create_transition(0.1))
	root.add_transition("walk", "fall", _create_transition(0.1))

	# From Run
	root.add_transition("run", "idle", _create_transition())
	root.add_transition("run", "walk", _create_transition())
	root.add_transition("run", "jump", _create_transition(0.1))
	root.add_transition("run", "fall", _create_transition(0.1))

	# From Jump
	root.add_transition("jump", "double_jump", _create_transition(0.05))
	root.add_transition("jump", "fall", _create_transition())
	root.add_transition("jump", "land", _create_transition(0.05))

	# From Double Jump
	root.add_transition("double_jump", "triple_jump", _create_transition(0.05))
	root.add_transition("double_jump", "fall", _create_transition())
	root.add_transition("double_jump", "land", _create_transition(0.05))

	# From Triple Jump
	root.add_transition("triple_jump", "fall", _create_transition())
	root.add_transition("triple_jump", "land", _create_transition(0.05))

	# From Fall
	root.add_transition("fall", "land", _create_transition(0.05))
	root.add_transition("fall", "double_jump", _create_transition(0.05))  # Coyote time double jump

	# From Land
	root.add_transition("land", "idle", _create_transition(0.2, true))  # Auto after landing


func _create_transition(xfade_time: float = 0.1, auto_advance: bool = false) -> AnimationNodeStateMachineTransition:
	"""Create a transition with given settings."""
	var transition = AnimationNodeStateMachineTransition.new()
	transition.xfade_time = xfade_time
	if auto_advance:
		transition.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	return transition


# Public API

func transition_to(new_state: AnimState) -> void:
	"""Transition to a new animation state."""
	if not state_machine:
		return

	var state_name = STATE_NAMES.get(new_state, "idle")
	var old_state = current_state

	state_machine.travel(state_name)
	current_state = new_state

	if old_state != new_state:
		state_changed.emit(STATE_NAMES[old_state], state_name)


func set_grounded(grounded: bool) -> void:
	"""Update grounded state."""
	var was_grounded = _is_grounded
	_is_grounded = grounded

	if grounded and not was_grounded:
		# Just landed
		transition_to(AnimState.LAND)
		_jump_count = 0
	elif not grounded and was_grounded:
		# Just left ground
		if current_state not in [AnimState.JUMP, AnimState.DOUBLE_JUMP, AnimState.TRIPLE_JUMP]:
			transition_to(AnimState.FALL)


func trigger_jump() -> bool:
	"""Trigger a jump animation. Returns true if jump was allowed."""
	if _is_grounded:
		_jump_count = 1
		transition_to(AnimState.JUMP)
		return true
	elif _jump_count == 1:
		_jump_count = 2
		transition_to(AnimState.DOUBLE_JUMP)
		return true
	elif _jump_count == 2:
		_jump_count = 3
		transition_to(AnimState.TRIPLE_JUMP)
		return true

	return false


func set_movement(velocity: Vector3) -> void:
	"""Update animation based on movement velocity."""
	if not _is_grounded:
		return  # Don't change ground animations while airborne

	var speed = Vector2(velocity.x, velocity.z).length()

	if speed < 0.1:
		if current_state != AnimState.LAND:  # Don't interrupt landing
			transition_to(AnimState.IDLE)
	elif speed < 5.0:
		transition_to(AnimState.WALK)
	else:
		transition_to(AnimState.RUN)


func get_current_state() -> String:
	"""Get current state name."""
	return STATE_NAMES.get(current_state, "idle")


func is_airborne() -> bool:
	"""Check if currently in an airborne state."""
	return current_state in [
		AnimState.JUMP,
		AnimState.DOUBLE_JUMP,
		AnimState.TRIPLE_JUMP,
		AnimState.FALL
	]


func get_jump_count() -> int:
	"""Get current jump count (0 = grounded, 1-3 = in air)."""
	return _jump_count


func reset_jump_count() -> void:
	"""Reset jump count (call when landing)."""
	_jump_count = 0
