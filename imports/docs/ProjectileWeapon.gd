extends Node3D
class_name ProjectileWeapon
## Base class for all projectile weapons (slingshot, bow, etc.)
## Implements realistic physics: gravity, wind, distance

signal weapon_aimed(aim_data: Dictionary)
signal weapon_fired(projectile: Node3D)
signal weapon_reloaded()
signal ammo_changed(current: int, max_ammo: int)

## Weapon types for unlock progression
enum WeaponType { SLINGSHOT, BOW, CROSSBOW }

@export_category("Weapon Properties")
@export var weapon_type: WeaponType = WeaponType.SLINGSHOT
@export var weapon_name: String = "Slingshot"
@export var unlock_level: int = 1
@export var base_damage: float = 10.0
@export var max_range: float = 50.0
@export var reload_time: float = 0.5

@export_category("Projectile Physics")
## Base launch speed (m/s)
@export var launch_speed: float = 20.0
## Maximum draw/charge multiplier
@export var max_charge_multiplier: float = 2.0
## How fast the weapon charges
@export var charge_rate: float = 1.5
## Gravity multiplier for projectile
@export var gravity_scale: float = 1.0

@export_category("Ammo")
@export var uses_ammo: bool = true
@export var max_ammo: int = 20
@export var ammo_per_shot: int = 1
@export var projectile_scene: PackedScene

@export_category("Accuracy")
## Base accuracy (1.0 = perfect, 0.0 = wild)
@export_range(0.0, 1.0) var base_accuracy: float = 0.8
## Accuracy loss per second while aiming
@export var aim_fatigue_rate: float = 0.05
## Maximum fatigue penalty
@export var max_fatigue_penalty: float = 0.3

## State
var is_aiming: bool = false
var is_charging: bool = false
var charge_amount: float = 0.0
var current_ammo: int = 0
var aim_time: float = 0.0
var is_reloading: bool = false

## Calculated values
var current_accuracy: float = 1.0
var wind_vector: Vector3 = Vector3.ZERO
var aim_direction: Vector3 = Vector3.FORWARD

## References
@onready var aim_raycast: RayCast3D = $AimRaycast if has_node("AimRaycast") else null
@onready var muzzle_point: Marker3D = $MuzzlePoint if has_node("MuzzlePoint") else null
@onready var animation_player: AnimationPlayer = $AnimationPlayer if has_node("AnimationPlayer") else null


func _ready() -> void:
	current_ammo = max_ammo

	# Get wind from environment
	_update_wind()


func _process(delta: float) -> void:
	if is_aiming:
		aim_time += delta
		_update_accuracy(delta)
		_update_aim_prediction()

	if is_charging:
		charge_amount = min(charge_amount + charge_rate * delta, 1.0)


## Start aiming the weapon
func start_aim() -> void:
	if is_reloading:
		return

	is_aiming = true
	aim_time = 0.0
	current_accuracy = base_accuracy

	if animation_player and animation_player.has_animation("aim_start"):
		animation_player.play("aim_start")


## Stop aiming (cancel shot)
func cancel_aim() -> void:
	is_aiming = false
	is_charging = false
	charge_amount = 0.0

	if animation_player and animation_player.has_animation("aim_cancel"):
		animation_player.play("aim_cancel")


## Start charging/drawing the weapon
func start_charge() -> void:
	if not is_aiming or is_reloading:
		return

	is_charging = true
	charge_amount = 0.0

	if animation_player and animation_player.has_animation("draw"):
		animation_player.play("draw")


## Fire the weapon
func fire() -> void:
	if not is_aiming or is_reloading:
		return

	if uses_ammo and current_ammo < ammo_per_shot:
		# Out of ammo - play empty sound
		EventBus.emit_signal("sfx_requested", "weapon_empty", global_position)
		return

	# Calculate final launch parameters
	var launch_data := _calculate_launch()

	# Spawn projectile
	var projectile := _spawn_projectile(launch_data)
	if projectile:
		emit_signal("weapon_fired", projectile)

	# Consume ammo
	if uses_ammo:
		current_ammo -= ammo_per_shot
		emit_signal("ammo_changed", current_ammo, max_ammo)

	# Reset state
	is_aiming = false
	is_charging = false
	charge_amount = 0.0

	# Play fire animation
	if animation_player and animation_player.has_animation("fire"):
		animation_player.play("fire")

	# Start reload if using ammo
	if uses_ammo:
		_start_reload()


## Calculate launch parameters with physics
func _calculate_launch() -> Dictionary:
	# Base velocity from aim direction
	var base_velocity := aim_direction * launch_speed

	# Apply charge multiplier
	var charge_mult := 1.0 + (charge_amount * (max_charge_multiplier - 1.0))
	var charged_velocity := base_velocity * charge_mult

	# Apply accuracy spread
	var spread := _calculate_spread()
	var spread_rotation := Quaternion(Vector3.UP, spread.x) * Quaternion(Vector3.RIGHT, spread.y)
	var final_direction := spread_rotation * aim_direction

	# Calculate distance and travel time (for trajectory prediction)
	var distance := _calculate_max_distance(charged_velocity.length())

	return {
		"velocity": final_direction * charged_velocity.length(),
		"origin": muzzle_point.global_position if muzzle_point else global_position,
		"direction": final_direction,
		"speed": charged_velocity.length(),
		"charge": charge_amount,
		"accuracy": current_accuracy,
		"max_distance": distance,
		"damage": base_damage * charge_mult,
		"wind": wind_vector,
		"gravity_scale": gravity_scale
	}


## Calculate accuracy spread in radians
func _calculate_spread() -> Vector2:
	var inaccuracy := 1.0 - current_accuracy
	var max_spread := deg_to_rad(10.0) * inaccuracy  # Max 10 degrees at 0 accuracy

	return Vector2(
		randf_range(-max_spread, max_spread),
		randf_range(-max_spread, max_spread)
	)


## Update accuracy based on aim fatigue
func _update_accuracy(delta: float) -> void:
	var fatigue: float = min(aim_time * aim_fatigue_rate, max_fatigue_penalty)
	current_accuracy = base_accuracy - fatigue


## Calculate maximum distance based on launch speed
func _calculate_max_distance(speed: float) -> float:
	# Simplified range calculation: R = v² * sin(2θ) / g
	# For 45° angle (optimal): R = v² / g
	var gravity := 9.8 * gravity_scale
	return (speed * speed) / gravity


## Update aim prediction for trajectory display
func _update_aim_prediction() -> void:
	var launch_data := _calculate_launch()

	# Emit for UI to display trajectory
	emit_signal("weapon_aimed", {
		"origin": launch_data.origin,
		"velocity": launch_data.velocity,
		"wind": wind_vector,
		"gravity": 9.8 * gravity_scale,
		"max_distance": launch_data.max_distance,
		"accuracy": current_accuracy,
		"charge": charge_amount
	})


## Spawn projectile with physics
func _spawn_projectile(launch_data: Dictionary) -> Node3D:
	if not projectile_scene:
		push_warning("[ProjectileWeapon] No projectile scene assigned!")
		return null

	var projectile := projectile_scene.instantiate() as RigidBody3D
	if not projectile:
		push_warning("[ProjectileWeapon] Projectile must be RigidBody3D!")
		return null

	# Add to scene
	get_tree().current_scene.add_child(projectile)

	# Set position and velocity
	projectile.global_position = launch_data.origin
	projectile.linear_velocity = launch_data.velocity

	# Configure projectile physics
	projectile.gravity_scale = gravity_scale

	# Pass damage data
	if projectile.has_method("set_damage"):
		projectile.set_damage(launch_data.damage)

	# Pass wind data for continuous effect
	if projectile.has_method("set_wind"):
		projectile.set_wind(wind_vector)

	return projectile


## Reload weapon
func _start_reload() -> void:
	if current_ammo >= max_ammo:
		return

	is_reloading = true

	if animation_player and animation_player.has_animation("reload"):
		animation_player.play("reload")

	await get_tree().create_timer(reload_time).timeout

	is_reloading = false
	emit_signal("weapon_reloaded")


## Add ammo
func add_ammo(amount: int) -> void:
	current_ammo = min(current_ammo + amount, max_ammo)
	emit_signal("ammo_changed", current_ammo, max_ammo)


## Set aim direction (from camera)
func set_aim_direction(direction: Vector3) -> void:
	aim_direction = direction.normalized()


## Update wind from environment
func _update_wind() -> void:
	# Get wind from WorldEnvironment or Weather system
	if has_node("/root/WeatherSystem"):
		var weather := get_node("/root/WeatherSystem")
		if weather.has_method("get_wind"):
			wind_vector = weather.get_wind()
	else:
		# Default light wind
		wind_vector = Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))


## Get trajectory points for visualization
func get_trajectory_points(num_points: int = 20) -> PackedVector3Array:
	var points := PackedVector3Array()
	var launch_data := _calculate_launch()

	var pos: Vector3 = launch_data.origin
	var vel: Vector3 = launch_data.velocity
	var gravity := Vector3.DOWN * 9.8 * gravity_scale
	var dt := 0.1  # Time step

	for i in num_points:
		points.append(pos)

		# Physics step
		vel += gravity * dt
		vel += wind_vector * dt * 0.1  # Wind has smaller effect
		pos += vel * dt

		# Stop if hit ground
		if pos.y < 0:
			points.append(Vector3(pos.x, 0, pos.z))
			break

	return points


## Check if player has required level
func is_unlocked(player_level: int) -> bool:
	return player_level >= unlock_level


## Get weapon data for save/load
func get_save_data() -> Dictionary:
	return {
		"weapon_type": weapon_type,
		"current_ammo": current_ammo
	}


func load_save_data(data: Dictionary) -> void:
	if data.has("current_ammo"):
		current_ammo = data.current_ammo
		emit_signal("ammo_changed", current_ammo, max_ammo)
