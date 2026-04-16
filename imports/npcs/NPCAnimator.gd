extends Node3D
class_name NPCAnimator
## NPC Animator - Handles animations for 20 specialists + Ignavarro
## Each NPC has unique idle, talk, react, and special animations

signal animation_started(npc_id: String, anim_name: String)
signal animation_finished(npc_id: String, anim_name: String)

@export var animation_player: AnimationPlayer
@export var npc_mesh: Node3D

## NPC identifier
var npc_id: String = ""
var npc_type: String = ""  # fairy, wizard, dragon, etc.

## Animation state
var current_anim := "idle"
var is_talking := false

## Base animations all NPCs share
const BASE_ANIMATIONS := [
	"idle",
	"idle_bored",
	"talk_start",
	"talk_loop",
	"talk_end",
	"react_happy",
	"react_sad",
	"react_surprised",
	"react_thinking",
	"wave",
	"nod",
	"shake_head",
	"point",
	"celebrate",
	"appear",
	"disappear"
]

## NPC-specific animations based on type
const TYPE_ANIMATIONS := {
	"dragon": {
		"special": ["roar", "breathe_fire", "wing_flap", "tail_swish"],
		"idle_variants": ["idle_sniff", "idle_smoke"]
	},
	"fairy": {
		"special": ["sprinkle_dust", "flutter", "spin", "glow"],
		"idle_variants": ["idle_float", "idle_twirl"]
	},
	"wizard": {
		"special": ["cast_spell", "wave_staff", "conjure", "think_hard"],
		"idle_variants": ["idle_read", "idle_stroke_beard"]
	},
	"sage": {
		"special": ["meditate", "heal_aura", "wisdom_glow", "peace_gesture"],
		"idle_variants": ["idle_contemplate", "idle_breathe"]
	},
	"champion": {
		"special": ["flex", "punch_combo", "victory_pose", "warm_up"],
		"idle_variants": ["idle_stretch", "idle_shadowbox"]
	},
	"robot": {
		"special": ["compute", "scan", "hologram", "beep_sequence"],
		"idle_variants": ["idle_process", "idle_lights"]
	},
	"explorer": {
		"special": ["examine", "magnify", "discover", "note_take"],
		"idle_variants": ["idle_look_around", "idle_adjust_hat"]
	},
	"timekeeper": {
		"special": ["tick_tock", "rewind", "fast_forward", "time_stop"],
		"idle_variants": ["idle_clock_check", "idle_pendulum"]
	},
	"owl": {
		"special": ["hoot", "rotate_head", "blink_wise", "spread_wings"],
		"idle_variants": ["idle_perch", "idle_ruffle"]
	},
	"bee": {
		"special": ["buzz_around", "dance_waggle", "pollinate", "sting_warning"],
		"idle_variants": ["idle_hover", "idle_clean_antenna"]
	},
	"star": {
		"special": ["sparkle_burst", "twinkle", "shine_bright", "constellation"],
		"idle_variants": ["idle_pulse", "idle_glow"]
	},
	"cloud": {
		"special": ["rain", "thunder", "rainbow", "fog"],
		"idle_variants": ["idle_drift", "idle_morph"]
	},
	"mouse": {
		"special": ["nibble", "sniff", "scurry", "whisker_twitch"],
		"idle_variants": ["idle_groom", "idle_stand_alert"]
	},
	"kangaroo": {
		"special": ["bounce_high", "kick", "pouch_peek", "hop_in_place"],
		"idle_variants": ["idle_ear_twitch", "idle_balance"]
	},
	"lotus_spirit": {
		"special": ["bloom", "meditate_float", "petal_shower", "om"],
		"idle_variants": ["idle_sway", "idle_breathe_glow"]
	},
	"raccoon": {
		"special": ["wash", "organize", "find_item", "tidy_up"],
		"idle_variants": ["idle_paw_rub", "idle_mask_adjust"]
	},
	"piggy_bank": {
		"special": ["coin_collect", "count", "savings_dance", "money_rain"],
		"idle_variants": ["idle_jingle", "idle_count_coins"]
	},
	"clock": {
		"special": ["alarm", "chime", "hands_spin", "cuckoo"],
		"idle_variants": ["idle_tick", "idle_tock"]
	},
	"dreamweaver": {
		"special": ["paint_air", "color_swirl", "dream_portal", "masterpiece"],
		"idle_variants": ["idle_muse", "idle_sketch"]
	},
	"songbird": {
		"special": ["sing", "whistle", "dance", "note_trail"],
		"idle_variants": ["idle_preen", "idle_chirp"]
	}
}


func _ready() -> void:
	if animation_player:
		animation_player.animation_finished.connect(_on_animation_finished)


func setup(id: String, type: String) -> void:
	npc_id = id
	npc_type = type


func play_animation(anim_name: String, force: bool = false) -> void:
	if anim_name == current_anim and not force:
		return

	# Check for type-specific animation
	var full_anim_name := _get_full_animation_name(anim_name)

	if animation_player and animation_player.has_animation(full_anim_name):
		current_anim = anim_name
		animation_player.play(full_anim_name)
		emit_signal("animation_started", npc_id, anim_name)
	else:
		# Fallback to base animation
		if animation_player and animation_player.has_animation(anim_name):
			current_anim = anim_name
			animation_player.play(anim_name)
			emit_signal("animation_started", npc_id, anim_name)


func _get_full_animation_name(base_name: String) -> String:
	# Try type-prefixed version first
	return "%s_%s" % [npc_type, base_name]


func _on_animation_finished(anim_name: String) -> void:
	emit_signal("animation_finished", npc_id, anim_name)

	# Return to idle after one-shot animations
	if not anim_name.contains("idle") and not anim_name.contains("loop"):
		play_idle()


## Play idle animation with random variants
func play_idle() -> void:
	var variants: Array = TYPE_ANIMATIONS.get(npc_type, {}).get("idle_variants", [])

	# 80% chance of normal idle, 20% chance of variant
	if randf() < 0.8 or variants.is_empty():
		play_animation("idle")
	else:
		play_animation(variants[randi() % variants.size()])


## Start talking animation loop
func start_talking() -> void:
	is_talking = true
	play_animation("talk_start")
	await animation_finished
	if is_talking:
		play_animation("talk_loop")


## Stop talking
func stop_talking() -> void:
	is_talking = false
	play_animation("talk_end")


## Play reaction based on emotion
func react(emotion: String) -> void:
	match emotion:
		"happy", "joy", "excited":
			play_animation("react_happy")
		"sad", "disappointed":
			play_animation("react_sad")
		"surprised", "shocked":
			play_animation("react_surprised")
		"thinking", "pondering":
			play_animation("react_thinking")
		_:
			play_animation("nod")


## Play type-specific special animation
func play_special(index: int = 0) -> void:
	var specials: Array = TYPE_ANIMATIONS.get(npc_type, {}).get("special", [])
	if specials.is_empty():
		return

	index = clamp(index, 0, specials.size() - 1)
	play_animation(specials[index])


## Play greeting animation
func play_greeting() -> void:
	play_animation("wave")


## Play celebration
func play_celebration() -> void:
	play_animation("celebrate")


## Appear animation (when NPC spawns)
func play_appear() -> void:
	play_animation("appear")


## Disappear animation (when NPC leaves)
func play_disappear() -> void:
	play_animation("disappear")


## Point at something
func point_at(target_position: Vector3) -> void:
	# Rotate to face target
	if npc_mesh:
		var direction := (target_position - npc_mesh.global_position).normalized()
		var target_rotation := atan2(direction.x, direction.z)
		npc_mesh.rotation.y = target_rotation
	play_animation("point")


## Look at player/camera
func look_at_player(player_position: Vector3) -> void:
	if npc_mesh:
		var direction := (player_position - npc_mesh.global_position).normalized()
		direction.y = 0  # Keep upright
		if direction.length() > 0.1:
			npc_mesh.look_at(npc_mesh.global_position + direction, Vector3.UP)


# ============================================
# IGNAVARRO SPECIAL ANIMATIONS (Main Guide)
# ============================================

func play_ignavarro_roar() -> void:
	if npc_id == "ignavarr":
		play_animation("roar")
		EventBus.emit_signal("sfx_requested", "dragon_roar", global_position)


func play_ignavarro_fly_away() -> void:
	if npc_id == "ignavarr":
		play_animation("wing_flap")
		# Create flying away tween
		var tween := create_tween()
		tween.tween_property(npc_mesh, "position:y", npc_mesh.position.y + 20.0, 2.0)
		tween.parallel().tween_property(npc_mesh, "scale", Vector3.ZERO, 2.0)
		await tween.finished
		queue_free()


func play_ignavarro_land() -> void:
	if npc_id == "ignavarr":
		# Fly in from above
		if npc_mesh:
			npc_mesh.position.y = 20.0
			npc_mesh.scale = Vector3.ZERO
		var tween := create_tween()
		tween.tween_property(npc_mesh, "position:y", 0.0, 1.5).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(npc_mesh, "scale", Vector3.ONE, 1.5)
		await tween.finished
		play_animation("roar")


# ============================================
# FACIAL EXPRESSION SYNC
# ============================================

var face_blend_shapes: Dictionary = {}


func set_expression(expression: String) -> void:
	# Set blend shapes for facial expression if mesh supports it
	match expression:
		"happy":
			_set_blend_shape("smile", 1.0)
			_set_blend_shape("eye_happy", 0.5)
		"sad":
			_set_blend_shape("frown", 0.7)
			_set_blend_shape("eye_sad", 0.5)
		"surprised":
			_set_blend_shape("mouth_open", 0.8)
			_set_blend_shape("eye_wide", 1.0)
		"angry":
			_set_blend_shape("frown", 1.0)
			_set_blend_shape("brow_angry", 0.8)
		"neutral", _:
			_reset_blend_shapes()


func _set_blend_shape(shape_name: String, value: float) -> void:
	if npc_mesh and npc_mesh is MeshInstance3D:
		var mesh := npc_mesh as MeshInstance3D
		var blend_idx := mesh.find_blend_shape_by_name(shape_name)
		if blend_idx >= 0:
			mesh.set_blend_shape_value(blend_idx, value)


func _reset_blend_shapes() -> void:
	if npc_mesh and npc_mesh is MeshInstance3D:
		var mesh := npc_mesh as MeshInstance3D
		for i in mesh.get_blend_shape_count():
			mesh.set_blend_shape_value(i, 0.0)
