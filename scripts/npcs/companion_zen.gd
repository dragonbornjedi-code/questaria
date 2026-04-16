extends CharacterBody3D
class_name CompanionZen

## Zen - Meditation Master Companion
## Abilities: meditate, focus, inner_peace
## Generated: 2025-12-27T14:22:54.875499

signal companion_spoke(message: String)
signal ability_used(ability_name: String)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Zen"
@export var companion_type: String = "Meditation Master"
@export var evolution_level: int = 1
@export var max_evolution: int = 3

@export_group("Meditation Abilities")
@export var meditation_radius: float = 6.0
@export var focus_duration: float = 10.0
@export var peace_threshold: float = 0.8

@export_group("Following")
@export var follow_speed: float = 2.0
@export var follow_distance: float = 3.0
@export var float_height: float = 0.2

var player: CharacterBody3D
var is_following: bool = true
var abilities: Array[String] = ["meditate", "focus", "inner_peace"]
var current_meditation: String = ""
var meditation_time: float = 0.0

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var particles: GPUParticles3D = $PeaceParticles
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var aura: OmniLight3D = $OmniLight3D

func _ready() -> void:
	add_to_group("companions")
	add_to_group("meditation_masters")
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("[CompanionZen] No player found in group 'player'")
	
	# Connect to player emotions
	if player and player.has_signal("emotion_changed"):
		player.emotion_changed.connect(_on_player_emotion_changed)
	
	print("[CompanionZen] %s is ready!" % companion_name)

func _physics_process(delta: float) -> void:
	if not player or not is_following:
		return
	
	# Follow with peaceful floating movement
	var direction := player.global_position - global_position
	var distance := direction.length()
	
	if distance > follow_distance:
		direction = direction.normalized()
		velocity = direction * follow_speed
		
		# Add gentle floating effect
		if is_on_floor():
			velocity.y += float_height * sin(Time.get_time_dict().second * 0.5)
			
		move_and_slide()

func _on_player_emotion_changed(emotion_data: Dictionary) -> void:
	var current_emotion := emotion_data.get("state", "neutral")
	
	match current_emotion:
		"distressed":
			offer_meditation_support()
		"anxious":
			offer_focus_training()
		"overwhelmed":
			offer_inner_peace()
		_:
			idle_meditation()

func offer_meditation_support() -> void:
	if current_emotion == "distressed":
		companion_spoke("Let's find peace together. Breathe with me.")
		use_ability("meditate")

func offer_focus_training() -> void:
	if current_emotion == "anxious":
		companion_spoke("Focus your mind like still water. I'll guide you.")
		use_ability("focus")

func offer_inner_peace() -> void:
	if current_emotion == "overwhelmed":
		companion_spoke("Peace comes from within. Let me help you find it.")
		use_ability("inner_peace")

func use_ability(ability_name: String) -> void:
	if not ability_name in abilities:
		return
	
	match ability_name:
		"meditate":
			start_meditation_session()
		"focus":
			start_focus_training()
		"inner_peace":
			start_inner_peace_journey()
	
	ability_used.emit(ability_name)

func start_meditation_session() -> void:
	current_meditation = "meditation"
	meditation_time = 0.0
	
	companion_spoke("Close your eyes. Breathe in... breathe out...")
	play_animation("meditate")
	particles.emitting = true
	aura.light_energy = 1.5
	aura.light_color = Color.PURPLE
	
	# Apply meditation effect to player
	if player and player.has_method("apply_status_effect"):
		player.apply_status_effect("meditating", 30.0, {"peace_bonus": 0.3})
	
	# Guided meditation
	await guided_meditation_sequence()
	end_meditation_session()

func guided_meditation_sequence() -> void:
	var meditation_steps := [
		"Breathe in slowly through your nose...",
		"Hold for four counts...",
		"Breathe out slowly through your mouth...",
		"Feel your body relax...",
		"Notice the quiet around you...",
		"Find your inner calm...",
		"Stay in this peaceful moment..."
	]
	
	for step in meditation_steps:
		if current_meditation != "meditation":
			break
			
		companion_spoke(step)
		await get_tree().create_timer(3.0).timeout
		meditation_time += 3.0

func start_focus_training() -> void:
	current_meditation = "focus"
	meditation_time = 0.0
	
	companion_spoke("Focus on one thing. Let everything else fade away.")
	play_animation("focus")
	particles.emitting = true
	aura.light_energy = 2.0
	aura.light_color = Color.CYAN
	
	# Apply focus effect to player
	if player and player.has_method("apply_status_effect"):
		player.apply_status_effect("focused", focus_duration, {"concentration_bonus": 0.5})
	
	await guided_focus_sequence()
	end_focus_session()

func guided_focus_sequence() -> void:
	var focus_steps := [
		"Choose one thing to focus on...",
		"Let all other thoughts drift away...",
		"Notice details about your focus object...",
		"Stay present with this moment...",
		"If your mind wanders, gently return...",
		"You are in control of your attention..."
	]
	
	for step in focus_steps:
		if current_meditation != "focus":
			break
			
		companion_spoke(step)
		await get_tree().create_timer(2.0).timeout
		meditation_time += 2.0

func start_inner_peace_journey() -> void:
	current_meditation = "inner_peace"
	meditation_time = 0.0
	
	companion_spoke("Let's journey to your peaceful place inside.")
	play_animation("inner_peace")
	particles.emitting = true
	aura.light_energy = 2.5
	aura.light_color = Color.WHITE
	
	await guided_peace_journey()
	end_peace_session()

func guided_peace_journey() -> void:
	var peace_steps := [
		"Imagine a safe, peaceful place...",
		"Feel warmth spreading through your body...",
		"Release any tension you're holding...",
		"You are safe. You are calm.",
		"Peace flows through you like gentle water...",
		"Stay in this moment of perfect peace...",
		"Carry this peace with you..."
	]
	
	for step in peace_steps:
		if current_meditation != "inner_peace":
			break
			
		companion_spoke(step)
		await get_tree().create_timer(2.5).timeout
		meditation_time += 2.5

func end_meditation_session() -> void:
	current_meditation = ""
	particles.emitting = false
	aura.light_energy = 1.0
	aura.light_color = Color.WHITE
	play_animation("idle")
	
	companion_spoke("The session is complete. Carry this peace forward.")
	play_celebration_effect()

func end_focus_session() -> void:
	current_meditation = ""
	particles.emitting = false
	aura.light_energy = 1.0
	aura.light_color = Color.WHITE
	play_animation("idle")
	
	companion_spoke("Focus training complete. Your mind is clearer.")
	play_celebration_effect()

func end_peace_session() -> void:
	current_meditation = ""
	particles.emitting = false
	aura.light_energy = 1.0
	aura.light_color = Color.WHITE
	play_animation("idle")
	
	companion_spoke("You found your inner peace. It's always within you.")
	play_celebration_effect()

func play_celebration_effect() -> void:
	particles.emitting = true
	play_animation("celebrate")
	play_sound("peace_chime")
	
	# Visual peace effect
	var peace_symbol := preload("res://effects/peace_symbol.tscn").instantiate()
	add_child(peace_symbol)
	
	var tween := create_tween()
	tween.tween_property(peace_symbol, "position:y", peace_symbol.position.y + 2.0, 2.0)
	tween.tween_property(peace_symbol, "modulate:a", 0.0, 1.0)
	await tween.finished
	peace_symbol.queue_free()

func idle_meditation() -> void:
	# Random peaceful behaviors
	if randf() < 0.01:  # 1% chance per frame
		var behaviors := ["lotus", "breathe", "float"]
		var behavior := behaviors[randi() % behaviors.size()]
		play_animation(behavior)

func can_evolve() -> bool:
	return evolution_level < max_evolution

func evolve() -> void:
	if not can_evolve():
		return
	
	evolution_level += 1
	companion_spoke("Deeper understanding achieved. Level %d!" % evolution_level)
	
	# Unlock new abilities
	match evolution_level:
		2:
			abilities.append("group_meditation")
			meditation_radius = 8.0
		3:
			abilities.append("enlightenment")
			peace_threshold = 0.9
	
	evolution_ready.emit()
	play_evolution_effect()

func play_evolution_effect() -> void:
	particles.emitting = true
	play_animation("evolve")
	play_sound("enlightenment")
	
	# Visual transformation
	var flash := ColorRect.new()
	flash.color = Color.GOLD
	flash.size = Vector2(10, 10)
	flash.position = Vector2(-5, -5)
	add_child(flash)
	
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 2.0)
	await tween.finished
	flash.queue_free()

func get_meditation_time() -> float:
	return meditation_time

func play_animation(anim_name: String) -> void:
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func play_sound(sound_name: String) -> void:
	if audio_player:
		var sound_path := "res://audio/companion/" + sound_name + ".ogg"
		if FileAccess.file_exists(sound_path):
			audio_player.stream = load(sound_path)
			audio_player.play()

func interact() -> void:
	companion_spoke("Hello. I am %s. Would you like to find inner peace?" % companion_name)
	
	# Show current abilities
	var ability_text := "My meditation abilities: " + ", ".join(abilities)
	companion_spoke(ability_text)

func offer_group_meditation() -> void:
	if "group_meditation" in abilities:
		companion_spoke("Let us meditate together. Peace multiplies when shared.")
		play_animation("group_meditate")
		
		# Create meditation field
		var meditation_field := preload("res://effects/meditation_field.tscn").instantiate()
		get_tree().current_scene.add_child(meditation_field)
		meditation_field.global_position = global_position
		
		# Apply peace to all nearby companions
		var companions := get_tree().get_nodes_in_group("companions")
		for companion in companions:
			if companion != self and companion.has_method("apply_peace"):
				companion.apply_peace(0.2)
		
		await get_tree().create_timer(15.0).timeout
		meditation_field.queue_free()

func apply_peace(amount: float) -> void:
	# Apply peace effect from another companion's group meditation
	if player and player.has_method("apply_status_effect"):
		player.apply_status_effect("peace_bonus", 10.0, {"peace_amount": amount})
