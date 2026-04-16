extends ProjectileWeapon
class_name Slingshot
## Slingshot - First ranged weapon, unlocked at level 1
## Shoots rocks with simple physics, good for learning aim

@export_category("Slingshot Specific")
## Pull back distance visualization
@export var max_pull_distance: float = 0.3
## Rock variations for visual variety
@export var rock_variations: Array[PackedScene] = []

## Visual components
@onready var band_left: Node3D = $BandLeft if has_node("BandLeft") else null
@onready var band_right: Node3D = $BandRight if has_node("BandRight") else null
@onready var rock_holder: Marker3D = $RockHolder if has_node("RockHolder") else null

## Currently loaded rock
var loaded_rock: Node3D = null


func _ready() -> void:
	super._ready()

	# Slingshot defaults
	weapon_type = WeaponType.SLINGSHOT
	weapon_name = "Slingshot"
	unlock_level = 1
	base_damage = 8.0
	launch_speed = 15.0
	max_charge_multiplier = 1.8
	base_accuracy = 0.7  # Less accurate than bow
	uses_ammo = true
	max_ammo = 30
	reload_time = 0.3

	# Load first rock
	_load_rock()


func _process(delta: float) -> void:
	super._process(delta)

	# Update band stretch based on charge
	if is_charging:
		_update_band_stretch()


func _load_rock() -> void:
	if not rock_holder:
		return

	# Choose random rock variation or use default
	var rock_scene: PackedScene
	if rock_variations.size() > 0:
		rock_scene = rock_variations[randi() % rock_variations.size()]
	elif projectile_scene:
		rock_scene = projectile_scene

	if rock_scene:
		loaded_rock = rock_scene.instantiate()
		rock_holder.add_child(loaded_rock)

		# Scale down for holding
		loaded_rock.scale = Vector3.ONE * 0.5


func _update_band_stretch() -> void:
	if not rock_holder:
		return

	# Pull rock back based on charge
	var pull_offset: Vector3 = Vector3.BACK * max_pull_distance * charge_amount
	rock_holder.position = pull_offset

	# Stretch bands (if using mesh deformation or bones)
	if band_left and band_right:
		# Simple scaling for now
		var stretch: float = 1.0 + charge_amount * 0.3
		band_left.scale.z = stretch
		band_right.scale.z = stretch


func fire() -> void:
	if not is_aiming or is_reloading:
		return

	# Remove rock from holder before spawning projectile
	if loaded_rock:
		loaded_rock.queue_free()
		loaded_rock = null

	# Call parent fire
	super.fire()

	# Reset bands
	if band_left:
		band_left.scale.z = 1.0
	if band_right:
		band_right.scale.z = 1.0

	if rock_holder:
		rock_holder.position = Vector3.ZERO

	# Load next rock after short delay
	await get_tree().create_timer(0.2).timeout
	_load_rock()


func cancel_aim() -> void:
	super.cancel_aim()

	# Reset visuals
	if rock_holder:
		rock_holder.position = Vector3.ZERO

	if band_left:
		band_left.scale.z = 1.0
	if band_right:
		band_right.scale.z = 1.0


## Special ability: Rapid fire (unlock later)
func rapid_fire_burst(count: int = 3) -> void:
	for i in count:
		if current_ammo < ammo_per_shot:
			break

		# Quick aim and fire
		charge_amount = 0.5  # Half charge for speed
		fire()

		await get_tree().create_timer(0.15).timeout


## Tutorial helper: Show aim guide for new players
func show_tutorial_aim() -> void:
	# Highlight trajectory path
	var points := get_trajectory_points(15)
	EventBus.emit_signal("show_trajectory_guide", points)
