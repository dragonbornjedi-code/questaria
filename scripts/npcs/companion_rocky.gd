extends CharacterBody3D
class_name CompanionRocky

## Rocky - Golem Friend Companion
## Abilities: steady, protect, strength_boost
## Generated: 2025-12-27T14:22:54.706037

signal companion_spoke(message: String)
signal ability_used(ability_name: String)
signal evolution_ready()
signal celebrated()

@export_group("Companion Info")
@export var companion_name: String = "Rocky"
@export var companion_type: String = "Golem Friend"
@export var evolution_level: int = 1
@export var max_evolution: int = 3

@export_group("Following")
@export var follow_speed: float = 5.0
@export var follow_distance: float = 3.0
@export var stability: float = 10.0

@export_group("Golem Abilities")
@export var protection_radius: float = 3.0
@export var strength_boost: float = 1.5
@export var steady_duration: float = 5.0

var player: CharacterBody3D
var is_following: bool = true
var abilities: Array[String] = ["steady", "protect", "strength_boost"]
var is_protecting: bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var particles: GPUParticles3D = $RockParticles
@onready var audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D

func _ready() -> void:
	add_to_group("companions")
	add_to_group("golem_friends")
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("[CompanionRocky] No player found in group 'player'")
	
	# Connect to player for protection
	if player and player.has_signal("took_damage"):
		player.took_damage.connect(_on_player_took_damage)
	
	print("[CompanionRocky] %s the %s is ready!" % [companion_name, companion_type])

func _physics_process(delta: float) -> void:
	if not player or not is_following:
		return
	
	# Follow with heavy, steady movement
	var direction := player.global_position - global_position
	var distance := direction.length()
	
	if distance > follow_distance:
		direction = direction.normalized()
		velocity = direction * follow_speed
		
		# Heavy, grounded movement
		if is_on_floor():
			velocity.y = 0
		else:
			velocity.y -= 9.8 * delta  # Gravity
		
		move_and_slide()

func _on_player_took_damage(damage_amount: float) -> void:
	if is_protecting:
		# Reduce damage by golem's protection
		var reduced_damage := damage_amount * 0.5
		companion_spoke("I protected you! Damage reduced!")
		return
	
	companion_spoke("You took damage! Let me help!")
	offer_protection()

func offer_protection() -> void:
	if not is_protecting:
		companion_spoke("I'll protect you! Stay close to me.")
		activate_protection()

func activate_protection() -> void:
	is_protecting = true
	ability_used.emit("protect")
	play_animation("protect")
	particles.emitting = true
	
	# Create protection aura
	var protection_aura := preload("res://effects/rock_protection_aura.tscn").instantiate()
	add_child(protection_aura)
	
	await get_tree().create_timer(steady_duration).timeout
	deactivate_protection()
	protection_aura.queue_free()

func deactivate_protection() -> void:
	is_protecting = false
	particles.emitting = false
	play_animation("idle")
	companion_spoke("Protection ended. Stay safe!")

func use_ability(ability_name: String) -> void:
	if not ability_name in abilities:
		return
	
	match ability_name:
		"steady":
			offer_steady_support()
		"protect":
			activate_protection()
		"strength_boost":
			offer_strength_boost()
	
	ability_used.emit(ability_name)

func offer_steady_support() -> void:
	companion_spoke("I'll help you stay steady and focused!")
	play_animation("steady")
	particles.emitting = true
	
	# Apply steady effect to player
	if player and player.has_method("apply_status_effect"):
		player.apply_status_effect("steady", steady_duration, {"stability_bonus": stability})
	
	await get_tree().create_timer(steady_duration).timeout
	particles.emitting = false
	play_animation("idle")

func offer_strength_boost() -> void:
	companion_spoke("Feel my strength! We can do this together!")
	play_animation("strength_boost")
	particles.emitting = true
	
	# Apply strength boost to player
	if player and player.has_method("apply_status_effect"):
		player.apply_status_effect("strength_boost", steady_duration, {"damage_multiplier": strength_boost})
	
	await get_tree().create_timer(steady_duration).timeout
	particles.emitting = false
	play_animation("idle")

func can_evolve() -> bool:
	return evolution_level < max_evolution

func evolve() -> void:
	if not can_evolve():
		return
	
	evolution_level += 1
	companion_spoke("Growing stronger! Rock form enhanced! Level %d!" % evolution_level)
	
	# Unlock new abilities
	match evolution_level:
		2:
			abilities.append("earth_shield")
			strength_boost = 2.0
		3:
			abilities.append("boulder_throw")
			protection_radius = 5.0
	
	evolution_ready.emit()
	play_evolution_effect()

func play_evolution_effect() -> void:
	particles.emitting = true
	play_animation("evolve")
	play_sound("rock_evolve")
	
	# Visual transformation
	var flash := ColorRect.new()
	flash.color = Color.BROWN
	flash.size = Vector2(12, 12)
	flash.position = Vector2(-6, -6)
	add_child(flash)
	
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 1.5)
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
	companion_spoke("Hello! I'm %s the %s. Need protection?" % [companion_name, companion_type])
	
	# Show current abilities
	var ability_text := "My abilities: " + ", ".join(abilities)
	companion_spoke(ability_text)

func take_damage_for_player(damage: float) -> void:
	if is_protecting:
		companion_spoke("I'll take that hit for you!")
		play_animation("take_hit")
		play_sound("rock_impact")
		# Visual damage effect
		var crack_effect := preload("res://effects/rock_crack.tscn").instantiate()
		add_child(crack_effect)
		await get_tree().create_timer(1.0).timeout
		crack_effect.queue_free()

func create_shelter() -> void:
	# Create a temporary shelter for the player
	companion_spoke("Making shelter! Stay safe!")
	play_animation("create_shelter")
	
	var shelter := preload("res://effects/rock_shelter.tscn").instantiate()
	get_tree().current_scene.add_child(shelter)
	shelter.global_position = global_position + Vector3.FORWARD * 2.0
	
	await get_tree().create_timer(10.0).timeout
	shelter.queue_free()
	companion_spoke("Shelter expired!")
