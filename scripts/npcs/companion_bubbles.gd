extends CharacterBody3D
class_name CompanionBubbles

## Bubbles - Water Spirit Companion
## Abilities: refresh, clean, splash_fun
## Generated: 2025-12-27T14:22:54.875499

signal companion_spoke(message: String)
signal ability_used(ability_name: String)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Bubbles"
@export var companion_type: String = "Water Spirit"
@export var evolution_level: int = 1
@export var max_evolution: int = 3

@export_group("Following")
@export var follow_speed: float = 5.0
@export var follow_distance: float = 3.0
@export var bounce_height: float = 0.5

@export_group("Water Abilities")
@export var splash_radius: float = 2.0
@export var clean_duration: float = 3.0
@export var refresh_cooldown: float = 5.0

var player: CharacterBody3D
var is_following: bool = true
var abilities: Array[String] = ["splash", "clean", "refresh"]
var current_emotion: String = "happy"

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var particles: GPUParticles3D = $WaterParticles
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D

func _ready() -> void:
	add_to_group("companions")
	add_to_group("water_spirits")
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("[CompanionBubbles] No player found in group 'player'")
	
	# Connect to player emotions
	if player and player.has_signal("emotion_changed"):
		player.emotion_changed.connect(_on_player_emotion_changed)
	
	print("[CompanionBubbles] %s the %s is ready!" % [companion_name, companion_type])

func _physics_process(delta: float) -> void:
	if not player or not is_following:
		return
	
	# Follow player with water-like movement
	var direction := player.global_position - global_position
	var distance := direction.length()
	
	if distance > follow_distance:
		direction = direction.normalized()
		velocity = direction * follow_speed
		
		# Add water bounce effect
		if is_on_floor():
			velocity.y += bounce_height * sin(Time.get_time_dict().second * 2.0)
		
		move_and_slide()

func _on_player_emotion_changed(emotion_data: Dictionary) -> void:
	current_emotion = emotion_data.get("state", "neutral")
	
	match current_emotion:
		"distressed":
			offer_comfort()
		"low_energy":
			offer_refresh()
		"peak_performance":
			celebrate_with_player()
		_:
			idle_behavior()

func offer_comfort() -> void:
	if current_emotion == "distressed":
		companion_spoke("Don't worry, %s! Water washes away troubles." % player.name if player else "friend")
		play_animation("comfort")
		particles.emitting = true

func offer_refresh() -> void:
	if current_emotion == "low_energy":
		companion_spoke("Let me refresh you, %s!" % player.name if player else "friend")
		use_ability("refresh")

func celebrate_with_player() -> void:
	if current_emotion == "peak_performance":
		companion_spoke("You're amazing! Let's make a splash!")
		use_ability("splash")
		celebrated.emit()

func use_ability(ability_name: String) -> void:
	if not ability_name in abilities:
		return
	
	match ability_name:
		"splash":
			play_splash_effect()
		"clean":
			play_clean_effect()
		"refresh":
			play_refresh_effect()
	
	ability_used.emit(ability_name)

func play_splash_effect() -> void:
	particles.emitting = true
	play_animation("splash")
	play_sound("water_splash")
	
	# Apply small force to nearby objects
	var space_state := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = SphereShape3D.new()
	query.shape.radius = splash_radius
	query.transform = Transform3D(Basis(), global_position)
	
	var results := space_state.intersect_shape(query)
	for result in results:
		if result.collider and result.collider.has_method("apply_impulse"):
			var direction := (result.collider.global_position - global_position).normalized()
			result.collider.apply_impulse(direction * 2.0)

func play_clean_effect() -> void:
	play_animation("clean")
	particles.emitting = true
	play_sound("water_clean")
	
	# Visual effect: water cleaning aura
	var clean_aura := preload("res://effects/water_clean_aura.tscn").instantiate()
	add_child(clean_aura)
	await get_tree().create_timer(clean_duration).timeout
	clean_aura.queue_free()

func play_refresh_effect() -> void:
	play_animation("refresh")
	particles.emitting = true
	play_sound("water_refresh")
	
	# Restore small amount of player energy if possible
	if player and player.has_method("restore_energy"):
		player.restore_energy(10)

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
	# Random water spirit behaviors
	if randf() < 0.01:  # 1% chance per frame
		var behaviors := ["bounce", "spin", "float"]
		var behavior := behaviors[randi() % behaviors.size()]
		play_animation(behavior)

func can_evolve() -> bool:
	return evolution_level < max_evolution

func evolve() -> void:
	if not can_evolve():
		return
	
	evolution_level += 1
	companion_spoke("I'm evolving! Level %d!" % evolution_level)
	
	# Unlock new abilities
	match evolution_level:
		2:
			abilities.append("heal")
		3:
			abilities.append("tsunami")
	
	evolution_ready.emit()

func interact() -> void:
	companion_spoke("Hello! I'm %s the %s. Want to play?" % [companion_name, companion_type])
	
	# Show current abilities
	var ability_text := "My abilities: " + ", ".join(abilities)
	companion_spoke(ability_text)
