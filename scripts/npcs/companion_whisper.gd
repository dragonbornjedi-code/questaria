extends CharacterBody3D
class_name CompanionWhisper

## Whisper - Wind Spirit Companion
## Abilities: calm, guide, wind_boost
## Generated: 2025-12-27T14:22:54.875499

signal companion_spoke(message: String)
signal ability_used(ability_name: String)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Whisper"
@export var companion_type: String = "Wind Spirit"
@export var evolution_level: int = 1
@export var max_evolution: int = 3

@export_group("Wind Abilities")
@export var calm_radius: float = 5.0
@export var wind_boost_power: float = 1.2
@export var guidance_range: float = 10.0

@export_group("Following")
@export var follow_speed: float = 7.0
@export var follow_distance: float = 2.0
@export var float_height: float = 1.0

var player: CharacterBody3D
var is_following: bool = true
var abilities: Array[String] = ["calm", "guide", "wind_boost"]
var wind_particles: Array[GPUParticles3D] = []

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var main_particles: GPUParticles3D = $WindParticles

func _ready() -> void:
	add_to_group("companions")
	add_to_group("wind_spirits")
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("[CompanionWhisper] No player found in group 'player'")
	
	# Connect to player emotions
	if player and player.has_signal("emotion_changed"):
		player.emotion_changed.connect(_on_player_emotion_changed)
	
	print("[CompanionWhisper] %s the %s is ready!" % [companion_name, companion_type])

func _physics_process(delta: float) -> void:
	if not player or not is_following:
		return
	
	# Follow with wind-like floating movement
	var direction := player.global_position - global_position
	var distance := direction.length()
	
	if distance > follow_distance:
		direction = direction.normalized()
		velocity = direction * follow_speed
		
		# Add wind floating effect
		if is_on_floor():
			velocity.y += float_height * sin(Time.get_time_dict().second * 1.5)
			velocity.x += sin(Time.get_time_dict().second * 2.0) * 0.5
			velocity.z += cos(Time.get_time_dict().second * 2.0) * 0.5
		
		move_and_slide()

func _on_player_emotion_changed(emotion_data: Dictionary) -> void:
	var current_emotion := emotion_data.get("state", "neutral")
	
	match current_emotion:
		"distressed":
			offer_calm_support()
		"anxious":
			offer_guidance()
		"low_energy":
			offer_wind_boost()
		_:
			idle_wind_behavior()

func offer_calm_support() -> void:
	companion_spoke("Let the wind carry away your troubles...")
	use_ability("calm")

func offer_guidance() -> void:
	companion_spoke("I'll guide you like the wind guides leaves...")
	use_ability("guide")

func offer_wind_boost() -> void:
	companion_spoke("Let the wind lift your spirits!")
	use_ability("wind_boost")

func use_ability(ability_name: String) -> void:
	if not ability_name in abilities:
		return
	
	match ability_name:
		"calm":
			play_calm_effect()
		"guide":
			play_guidance_effect()
		"wind_boost":
			play_wind_boost_effect()
	
	ability_used.emit(ability_name)

func play_calm_effect() -> void:
	play_animation("calm")
	main_particles.emitting = true
	play_sound("wind_calm")
	
	# Create calming wind aura
	var calm_aura := preload("res://effects/wind_calm_aura.tscn").instantiate()
	add_child(calm_aura)
	
	# Apply gentle wind force to nearby objects
	var space_state := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = SphereShape3D.new()
	query.shape.radius = calm_radius
	query.transform = Transform3D(Basis(), global_position)
	
	var results := space_state.intersect_shape(query)
	for result in results:
		if result.collider and result.collider.has_method("apply_force"):
			var wind_direction := Vector3.UP + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
			result.collider.apply_force(wind_direction * 0.5)
	
	await get_tree().create_timer(5.0).timeout
	calm_aura.queue_free()
	main_particles.emitting = false

func play_guidance_effect() -> void:
	play_animation("guide")
	main_particles.emitting = true
	play_sound("wind_guidance")
	
	# Show path particles
	var path_particles := preload("res://effects/wind_path_particles.tscn").instantiate()
	add_child(path_particles)
	
	# Create a visible wind path toward next objective
	if QuestManager and QuestManager.active_quests.size() > 0:
		var first_quest_id := QuestManager.active_quests.keys()[0]
		var quest := QuestManager.get_quest(first_quest_id)
		if quest:
			# Create wind trail toward quest area
			create_wind_trail(quest)
	
	await get_tree().create_timer(8.0).timeout
	path_particles.queue_free()
	main_particles.emitting = false

func create_wind_trail(quest: Resource) -> void:
	# Create visual wind trail pointing to quest direction
	var trail_marker := preload("res://effects/wind_trail_marker.tscn").instantiate()
	get_tree().current_scene.add_child(trail_marker)
	
	# Position marker based on quest category
	var direction := Vector3.ZERO
	match quest.category:
		"L":
			direction = Vector3.FORWARD * 10.0  # Literacy Tower
		"M":
			direction = Vector3.RIGHT * 10.0   # Math Temple
		"S":
			direction = Vector3.BACK * 10.0    # Science Lab
		_:
			direction = Vector3.UP * 5.0      # Default upward
	
	trail_marker.global_position = global_position + direction
	trail_marker.emission = true
	
	await get_tree().create_timer(10.0).timeout
	trail_marker.queue_free()

func play_wind_boost_effect() -> void:
	play_animation("boost")
	main_particles.emitting = true
	play_sound("wind_boost")
	
	# Apply wind boost to player
	if player and player.has_method("apply_status_effect"):
		player.apply_status_effect("wind_boosted", 10.0, {"speed_multiplier": wind_boost_power})
	
	# Create visual boost effect
	var boost_effect := preload("res://effects/wind_boost_effect.tscn").instantiate()
	add_child(boost_effect)
	
	await get_tree().create_timer(3.0).timeout
	boost_effect.queue_free()
	main_particles.emitting = false

func idle_wind_behavior() -> void:
	# Random wind spirit behaviors
	if randf() < 0.015:  # 1.5% chance per frame
		var behaviors := ["swirl", "float", "dance"]
		var behavior := behaviors[randi() % behaviors.size()]
		play_animation(behavior)
		
		# Random wind puffs
		if randf() < 0.005:
			create_wind_puff()

func create_wind_puff() -> void:
	var puff := preload("res://effects/wind_puff.tscn").instantiate()
	add_child(puff)
	
	# Random position around companion
	var offset := Vector3(
		randf_range(-2.0, 2.0),
		randf_range(0.0, 3.0),
		randf_range(-2.0, 2.0)
	)
	puff.global_position = global_position + offset
	
	await get_tree().create_timer(2.0).timeout
	puff.queue_free()

func can_evolve() -> bool:
	return evolution_level < max_evolution

func evolve() -> void:
	if not can_evolve():
		return
	
	evolution_level += 1
	companion_spoke("The wind grows stronger! Evolution level %d!" % evolution_level)
	
	# Unlock new abilities
	match evolution_level:
		2:
			abilities.append("wind_shield")
			calm_radius = 8.0
		3:
			abilities.append("tornado")
			wind_boost_power = 1.5
	
	evolution_ready.emit()
	play_evolution_effect()

func play_evolution_effect() -> void:
	main_particles.emitting = true
	play_animation("evolve")
	play_sound("wind_evolve")
	
	# Visual transformation
	var flash := ColorRect.new()
	flash.color = Color.CYAN
	flash.size = Vector2(12, 12)
	flash.position = Vector2(-6, -6)
	add_child(flash)
	
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 2.0)
	await tween.finished
	flash.queue_free()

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
	companion_spoke("Hello! I'm %s the %s. Need the wind's help?" % [companion_name, companion_type])
	
	# Show current abilities
	var ability_text := "My wind abilities: " + ", ".join(abilities)
	companion_spoke(ability_text)

func create_wind_shield() -> void:
	if "wind_shield" in abilities:
		companion_spoke("Creating wind shield for protection!")
		play_animation("shield")
		
		var shield := preload("res://effects/wind_shield.tscn").instantiate()
		add_child(shield)
		
		await get_tree().create_timer(5.0).timeout
		shield.queue_free()
