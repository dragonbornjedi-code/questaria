extends Node
class_name PlayerAnimationController
## Player Animation Controller - Handles all 19 movement state animations
## Uses AnimationTree with state machine for smooth transitions

signal animation_started(anim_name: String)
signal animation_finished(anim_name: String)

@export var animation_player: AnimationPlayer
@export var animation_tree: AnimationTree
@export var skeleton: Skeleton3D

## Reference to player controller for state info
var player: PlayerController

## Animation state machine playback
var state_machine: AnimationNodeStateMachinePlayback

## Current animation state
var current_anim: String = "idle"
var is_transitioning := false

## Animation speed modifiers
var speed_scale := 1.0
var movement_blend := 0.0  # 0 = idle, 1 = full run

## State to animation mapping
const STATE_ANIMATIONS := {
	# From PlayerController.State enum
	0: "idle",           # IDLE
	1: "walk",           # WALK
	2: "run",            # RUN
	3: "jump",           # JUMP
	4: "double_jump",    # DOUBLE_JUMP
	5: "triple_jump",    # TRIPLE_JUMP
	6: "dive",           # DIVE
	7: "ground_pound",   # GROUND_POUND
	8: "long_jump",      # LONG_JUMP
	9: "wall_slide",     # WALL_SLIDE
	10: "wall_jump",     # WALL_JUMP
	11: "backflip",      # BACKFLIP
	12: "sidehop",       # SIDEHOP
	13: "roll",          # ROLL
	14: "spin_attack",   # SPIN_ATTACK
	15: "swim_idle",     # SWIMMING (idle in water)
	16: "climb_idle",    # CLIMBING (idle on wall)
	17: "fly",           # FLYING
	18: "mount_summon",  # MOUNT_SUMMONING
}

## One-shot animations (play once, don't loop)
const ONESHOT_ANIMS := [
	"jump", "double_jump", "triple_jump", "dive", "ground_pound",
	"long_jump", "wall_jump", "backflip", "sidehop", "roll",
	"spin_attack", "mount_summon"
]

## Looping animations
const LOOPING_ANIMS := [
	"idle", "walk", "run", "wall_slide", "swim_idle", "swim_move",
	"climb_idle", "climb_move", "fly"
]


func _ready() -> void:
	# Find player controller in parent
	if get_parent() is PlayerController:
		player = get_parent() as PlayerController

	# Setup animation tree state machine
	if animation_tree:
		animation_tree.active = true
		state_machine = animation_tree.get("parameters/playback")

	# Connect to animation player signals
	if animation_player:
		animation_player.animation_finished.connect(_on_animation_finished)


func _process(delta: float) -> void:
	if not player:
		return

	# Update animation based on player state
	_update_animation_state()

	# Update blend parameters
	_update_blend_parameters(delta)


func _update_animation_state() -> void:
	var target_anim := _get_animation_for_state(player.current_state)

	if target_anim != current_anim:
		play_animation(target_anim)


func _get_animation_for_state(state: int) -> String:
	# Special handling for movement states
	if state == 15:  # SWIMMING
		if player.velocity.length() > 0.5:
			return "swim_move"
		return "swim_idle"

	if state == 16:  # CLIMBING
		if player.velocity.length() > 0.1:
			return "climb_move"
		return "climb_idle"

	return STATE_ANIMATIONS.get(state, "idle")


func play_animation(anim_name: String, force: bool = false) -> void:
	if anim_name == current_anim and not force:
		return

	current_anim = anim_name
	is_transitioning = true

	emit_signal("animation_started", anim_name)

	# Use state machine if available
	if state_machine:
		state_machine.travel(anim_name)
	elif animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

	is_transitioning = false


func _update_blend_parameters(delta: float) -> void:
	if not animation_tree:
		return

	# Calculate movement blend (0 = idle, 1 = running)
	var target_blend := 0.0
	if player:
		var speed := player.velocity.length()
		var max_speed := player.run_speed if player else 10.0
		target_blend = clamp(speed / max_speed, 0.0, 1.0)

	movement_blend = lerp(movement_blend, target_blend, 10.0 * delta)

	# Set blend parameters on animation tree
	animation_tree.set("parameters/movement_blend/blend_amount", movement_blend)

	# Set animation speed based on actual movement
	if current_anim in ["walk", "run"]:
		var anim_speed: float = clamp(movement_blend * 1.5, 0.5, 2.0)
		animation_tree.set("parameters/TimeScale/scale", anim_speed)


func _on_animation_finished(anim_name: String) -> void:
	emit_signal("animation_finished", anim_name)

	# Return to idle after one-shot animations
	if anim_name in ONESHOT_ANIMS:
		# Let player controller handle state transition
		pass


## Play a specific animation override (for cutscenes, etc.)
func play_override(anim_name: String, blend_time: float = 0.2) -> void:
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name, blend_time)
		current_anim = anim_name


## Stop current animation
func stop_animation() -> void:
	if animation_player:
		animation_player.stop()


## Get current animation name
func get_current_animation() -> String:
	return current_anim


## Check if currently playing a one-shot animation
func is_playing_oneshot() -> bool:
	return current_anim in ONESHOT_ANIMS


## Set animation speed scale
func set_speed_scale(scale: float) -> void:
	speed_scale = scale
	if animation_player:
		animation_player.speed_scale = scale


## Trigger hit reaction animation
func play_hit_reaction(direction: Vector3 = Vector3.ZERO) -> void:
	# Determine hit direction for appropriate reaction
	if direction.length() > 0.1:
		var local_dir := direction.normalized()
		if abs(local_dir.x) > abs(local_dir.z):
			play_animation("hit_side", true)
		elif local_dir.z > 0:
			play_animation("hit_front", true)
		else:
			play_animation("hit_back", true)
	else:
		play_animation("hit_front", true)


## Trigger death animation
func play_death() -> void:
	play_animation("death", true)


## Trigger victory animation
func play_victory() -> void:
	play_animation("victory", true)


## Trigger emote animation
func play_emote(emote_name: String) -> void:
	var anim_name := "emote_" + emote_name
	if animation_player and animation_player.has_animation(anim_name):
		play_animation(anim_name, true)


# ============================================
# SPECIAL ANIMATION EFFECTS
# ============================================

## Add squash and stretch for jumps
func apply_jump_squash() -> void:
	if skeleton:
		# Squash on takeoff
		var tween := create_tween()
		tween.tween_property(skeleton, "scale", Vector3(0.8, 1.3, 0.8), 0.1)
		tween.tween_property(skeleton, "scale", Vector3(1, 1, 1), 0.2)


func apply_land_squash() -> void:
	if skeleton:
		# Squash on landing
		var tween := create_tween()
		tween.tween_property(skeleton, "scale", Vector3(1.2, 0.7, 1.2), 0.1)
		tween.tween_property(skeleton, "scale", Vector3(1, 1, 1), 0.15)


## Spin effect for spin attack
func apply_spin_effect() -> void:
	if skeleton:
		var tween := create_tween()
		tween.tween_property(skeleton, "rotation:y", skeleton.rotation.y + TAU * 2, 0.5)


## Trail effect trigger (for dash/roll)
func trigger_trail_effect() -> void:
	EventBus.emit_signal("sfx_requested", "whoosh", player.global_position if player else null)


# ============================================
# FACIAL ANIMATIONS (if model supports it)
# ============================================

var current_expression := "neutral"

const EXPRESSIONS := {
	"neutral": {"mouth": 0.0, "eyes": 0.0, "brows": 0.0},
	"happy": {"mouth": 1.0, "eyes": 0.5, "brows": 0.3},
	"sad": {"mouth": -0.5, "eyes": -0.3, "brows": -0.5},
	"angry": {"mouth": -0.3, "eyes": 0.2, "brows": -0.8},
	"surprised": {"mouth": 0.8, "eyes": 1.0, "brows": 0.8},
	"focused": {"mouth": 0.0, "eyes": 0.3, "brows": -0.2},
	"hurt": {"mouth": -0.7, "eyes": -0.5, "brows": -0.3}
}


func set_expression(expression_name: String, blend_time: float = 0.3) -> void:
	if expression_name == current_expression:
		return

	var expr: Dictionary = EXPRESSIONS.get(expression_name, EXPRESSIONS["neutral"])
	current_expression = expression_name

	# Blend to new expression using blend shapes if available
	if skeleton:
		var tween := create_tween()
		# These would be actual blend shape names on the mesh
		# tween.tween_method(_set_blend_shape.bind("mouth"), current_mouth, expr.mouth, blend_time)
		# etc.


# ============================================
# IK SETUP (for look-at, foot placement, etc.)
# ============================================

@export var enable_look_ik := true
@export var enable_foot_ik := true

var look_target: Vector3 = Vector3.ZERO
var ik_blend := 0.0


func set_look_target(target: Vector3) -> void:
	look_target = target


func update_ik(delta: float) -> void:
	if not skeleton:
		return

	# Look IK - make character look at target
	if enable_look_ik and look_target != Vector3.ZERO:
		# Would use SkeletonIK3D node
		pass

	# Foot IK - plant feet on ground
	if enable_foot_ik:
		# Would raycast and adjust foot bones
		pass
