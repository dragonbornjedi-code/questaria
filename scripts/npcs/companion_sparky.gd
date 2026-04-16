extends CharacterBody3D
class_name CompanionSparky

## Sparky - Energy Spirit Companion
## Abilities: energize, illuminate, boost_motivation
## Generated: 2025-12-27T14:22:54.875499

signal companion_spoke(message: String)
signal ability_used(ability_name: String)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Sparky"
@export var companion_type: String = "Energy Spirit"
@export var evolution_level: int = 1
@export var max_evolution: int = 3

@export_group("Energy Abilities")
@export var energy_radius: float = 4.0
@export var illumination_range: float = 8.0
@export var motivation_boost: float = 1.3
@export var energy_cooldown: float = 4.0

@export_group("Following")
@export var follow_speed: float = 6.0
@export var follow_distance: float = 2.5
@export var float_height: float = 0.8

var player: CharacterBody3D
var is_following: bool = true
var abilities: Array[String] = ["energize", "illuminate", "boost_motivation"]
var current_energy: float = 100.0

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var particles: GPUParticles3D = $EnergyParticles
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var light: OmniLight3D = $OmniLight3D

func _ready() -> void:
	add_to_group("companions")
	add_to_group("energy_spirits")
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("[CompanionSparky] No player found in group 'player'")
	
	# Connect to player energy levels
	if player and player.has_signal("energy_changed"):
		player.energy_changed.connect(_on_player_energy_changed)
	
	print("[CompanionSparky] %s the %s is ready!" % [companion_name, companion_type])

func _physics_process(delta: float) -> void:
	if not player or not is_following:
		return
	
	# Follow with floating energy movement
	var direction := player.global_position - global_position
	var distance := direction.length()
	
	if distance > follow_distance:
		direction = direction.normalized()
		velocity = direction * follow_speed
		
		# Add floating effect
		if is_on_floor():
			velocity.y += float_height * sin(Time.get_time_dict().second * 2.5)
		
		move_and_slide()

func _on_player_energy_changed(energy_level: float) -> void:
	current_energy = energy_level
	
	if energy_level < 30.0:
		offer_energy_boost()
	elif energy_level < 60.0:
		offer_motivation()

func offer_energy_boost() -> void:
	if current_energy < 30.0:
		companion_spoke("You're running low on energy! Let me help!")
		use_ability("energize")

func offer_motivation() -> void:
	if current_energy < 60.0:
		companion_spoke("Keep going! You've got this!")
		use_ability("boost_motivation")

func use_ability(ability_name: String) -> void:
	if not ability_name in abilities:
		return
	
	match ability_name:
		"energize":
			play_energize_effect()
		"illuminate":
			play_illumination_effect()
		"boost_motivation":
			play_motivation_boost_effect()
	
	ability_used.emit(ability_name)

func play_energize_effect() -> void:
	particles.emitting = true
	play_animation("energize")
	play_sound("energy_boost")
	
	# Restore player energy
	if player and player.has_method("restore_energy"):
		player.restore_energy(20.0)
		companion_spoke("Energy restored! +20")

func play_illumination_effect() -> void:
	light.light_energy = 2.0
	light.omni_range = illumination_range
	play_animation("illuminate")
	play_sound("illuminate")
	
	# Create illumination effect
	var illumination_aura := preload("res://effects/energy_illumination.tscn").instantiate()
	add_child(illumination_aura)
	
	await get_tree().create_timer(8.0).timeout
	light.light_energy = 1.0
	light.omni_range = 5.0
	illumination_aura.queue_free()
	companion_spoke("Illumination ended!")

func play_motivation_boost_effect() -> void:
	particles.emitting = true
	play_animation("motivate")
	play_sound("motivation")
	
	# Apply motivation boost to player
	if player and player.has_method("apply_status_effect"):
		player.apply_status_effect("motivated", 30.0, {"motivation_multiplier": motivation_boost})
	
	companion_spoke("Motivation boost active! You can do this!")

func play_animation(anim_name: String) -> void:
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func play_sound(sound_name: String) -> void:
	if audio_player:
		var sound_path := "res://audio/companion/" + sound_name + ".ogg"
		if FileAccess.file_exists(sound_path):
			audio_player.stream = load(sound_path)
			audio_player.play()

func idle_behavior() -> void:
	# Random energy spirit behaviors
	if randf() < 0.02:  # 2% chance per frame
		var behaviors := ["sparkle", "pulse", "orbit"]
		var behavior := behaviors[randi() % behaviors.size()]
		play_animation(behavior)
		
		# Random sparkles
		if randf() < 0.01:
			create_sparkle_effect()

func create_sparkle_effect() -> void:
	var sparkle := preload("res://effects/energy_sparkle.tscn").instantiate()
	add_child(sparkle)
	
	# Random position around companion
	var offset := Vector3(
		randf_range(-1.0, 1.0),
		randf_range(0.0, 2.0),
		randf_range(-1.0, 1.0)
	)
	sparkle.global_position = global_position + offset
	
	await get_tree().create_timer(1.0).timeout
	sparkle.queue_free()

func can_evolve() -> bool:
	return evolution_level < max_evolution

func evolve() -> void:
	if not can_evolve():
		return
	
	evolution_level += 1
	companion_spoke("Evolving! Energy circuits enhanced! Level %d!" % evolution_level)
	
	# Unlock new abilities
	match evolution_level:
		2:
			abilities.append("area_heal")
			energy_radius = 6.0
		3:
			abilities.append("super_charge")
			motivation_boost = 1.5
	
	evolution_ready.emit()
	play_evolution_effect()

func play_evolution_effect() -> void:
	particles.emitting = true
	play_animation("evolve")
	play_sound("evolve")
	
	# Visual transformation
	var flash := ColorRect.new()
	flash.color = Color.YELLOW
	flash.size = Vector2(15, 15)
	flash.position = Vector2(-7.5, -7.5)
	add_child(flash)
	
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 1.5)
	await tween.finished
	flash.queue_free()

func interact() -> void:
	companion_spoke("Hello! I'm %s the %s. Need energy?" % [companion_name, companion_type])
	
	# Show current energy status
	var energy_status = "My energy: %.0f%%" % current_energy
	companion_spoke(energy_status)
	
	# Show available abilities
	var ability_text := "My abilities: " + ", ".join(abilities)
	companion_spoke(ability_text)

func emergency_illumination() -> void:
	# Bright flash for emergencies
	light.light_energy = 5.0
	light.omni_range = 15.0
	light.light_color = Color.WHITE
	
	play_animation("emergency_flash")
	play_sound("emergency")
	
	await get_tree().create_timer(2.0).timeout
	light.light_energy = 1.0
	light.omni_range = 5.0
	light.light_color = Color.WHITE
	
	companion_spoke("Emergency illumination used!")
