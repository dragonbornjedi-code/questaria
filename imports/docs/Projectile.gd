extends RigidBody3D
class_name Projectile
## Projectile - Physics-based projectile affected by wind and gravity
## Used for slingshot rocks, arrows, etc.

signal hit_target(target: Node3D, position: Vector3)
signal hit_ground(position: Vector3)
signal destroyed()

enum ProjectileType { ROCK, ARROW, BOLT }

@export_category("Projectile Properties")
@export var projectile_type: ProjectileType = ProjectileType.ROCK
@export var base_damage: float = 10.0
@export var lifetime: float = 10.0
@export var stick_on_hit: bool = false  # Arrows stick, rocks bounce

@export_category("Physics")
## Wind resistance (0 = no resistance, 1 = full wind effect)
@export_range(0.0, 1.0) var wind_resistance: float = 0.5
## Minimum speed before projectile is considered stopped
@export var min_speed: float = 0.5
## Rotation follows velocity
@export var rotate_to_velocity: bool = true

@export_category("Effects")
@export var trail_particles: GPUParticles3D
@export var hit_effect_scene: PackedScene
@export var hit_sound: String = "projectile_hit"

## Runtime values
var damage: float = 0.0
var wind_force: Vector3 = Vector3.ZERO
var has_hit: bool = false
var time_alive: float = 0.0

## Trail for trajectory visualization
var trail_points: PackedVector3Array = PackedVector3Array()
const MAX_TRAIL_POINTS := 50


func _ready() -> void:
	damage = base_damage

	# Set up collision detection
	body_entered.connect(_on_body_entered)

	# Enable trail if present
	if trail_particles:
		trail_particles.emitting = true


func _physics_process(delta: float) -> void:
	if has_hit:
		return

	time_alive += delta

	# Lifetime check
	if time_alive >= lifetime:
		_destroy()
		return

	# Apply continuous wind force
	if wind_force.length() > 0.1:
		apply_central_force(wind_force * wind_resistance)

	# Rotate to face velocity direction
	if rotate_to_velocity and linear_velocity.length() > min_speed:
		var look_dir := linear_velocity.normalized()
		var up := Vector3.UP
		if abs(look_dir.dot(up)) > 0.99:
			up = Vector3.FORWARD
		look_at(global_position + look_dir, up)

	# Record trail
	_update_trail()

	# Check if stopped (for ground hits)
	if linear_velocity.length() < min_speed and time_alive > 0.5:
		_on_ground_stop()


func _update_trail() -> void:
	trail_points.append(global_position)
	if trail_points.size() > MAX_TRAIL_POINTS:
		trail_points.remove_at(0)


func _on_body_entered(body: Node) -> void:
	if has_hit:
		return

	has_hit = true

	# Determine what we hit
	if body.is_in_group("damageable"):
		_hit_target(body)
	elif body.is_in_group("destructible"):
		_hit_destructible(body)
	else:
		_hit_surface(body)


func _hit_target(target: Node3D) -> void:
	# Apply damage
	if target.has_method("take_damage"):
		target.take_damage(damage, self)

	emit_signal("hit_target", target, global_position)

	# Spawn hit effect
	_spawn_hit_effect()

	# Play sound
	EventBus.emit_signal("sfx_requested", hit_sound, global_position)

	# Handle sticking or bouncing
	if stick_on_hit:
		_stick_to_target(target)
	else:
		_bounce_off()


func _hit_destructible(target: Node3D) -> void:
	# Destructibles like pots, crates
	if target.has_method("destroy"):
		target.destroy()

	emit_signal("hit_target", target, global_position)
	_spawn_hit_effect()

	_destroy()


func _hit_surface(surface: Node3D) -> void:
	emit_signal("hit_ground", global_position)

	# Different behavior based on projectile type
	match projectile_type:
		ProjectileType.ROCK:
			# Rocks bounce
			_bounce_off()
		ProjectileType.ARROW, ProjectileType.BOLT:
			# Arrows stick
			if stick_on_hit:
				_stick_to_surface()
			else:
				_destroy()

	_spawn_hit_effect()
	EventBus.emit_signal("sfx_requested", hit_sound, global_position)


func _on_ground_stop() -> void:
	# Projectile has stopped moving
	emit_signal("hit_ground", global_position)

	# Rocks just stay, arrows may despawn after time
	if projectile_type == ProjectileType.ROCK:
		# Make static after stopping
		freeze = true

		# Despawn after delay
		await get_tree().create_timer(5.0).timeout
		_destroy()
	else:
		_destroy()


func _stick_to_target(target: Node3D) -> void:
	# Parent to target so it moves with it
	var world_pos := global_position
	var world_rot := global_rotation

	get_parent().remove_child(self)
	target.add_child(self)

	global_position = world_pos
	global_rotation = world_rot

	# Disable physics
	freeze = true

	# Despawn after delay
	await get_tree().create_timer(3.0).timeout
	_destroy()


func _stick_to_surface() -> void:
	# Freeze in place
	freeze = true

	# Embed slightly into surface
	global_position -= linear_velocity.normalized() * 0.1

	# Despawn after delay
	await get_tree().create_timer(10.0).timeout
	_destroy()


func _bounce_off() -> void:
	# Reduce velocity on bounce
	linear_velocity *= 0.4

	# Add slight random rotation
	angular_velocity = Vector3(
		randf_range(-5, 5),
		randf_range(-5, 5),
		randf_range(-5, 5)
	)


func _spawn_hit_effect() -> void:
	if not hit_effect_scene:
		return

	var effect := hit_effect_scene.instantiate() as Node3D
	get_tree().current_scene.add_child(effect)
	effect.global_position = global_position

	# Auto-destroy effect
	if effect.has_method("play"):
		effect.play()


func _destroy() -> void:
	emit_signal("destroyed")

	if trail_particles:
		trail_particles.emitting = false

	queue_free()


## Set damage (called by weapon)
func set_damage(dmg: float) -> void:
	damage = dmg


## Set wind force (called by weapon or weather system)
func set_wind(wind: Vector3) -> void:
	wind_force = wind


## Get the trajectory trail for debugging/visualization
func get_trail() -> PackedVector3Array:
	return trail_points


## Calculate time to target at given distance
func get_time_to_target(distance: float) -> float:
	var speed := linear_velocity.length()
	if speed < 0.1:
		return 0.0
	return distance / speed


## Predict impact point (rough estimate)
func predict_impact_point(max_time: float = 5.0) -> Vector3:
	var pos := global_position
	var vel := linear_velocity
	var gravity := Vector3.DOWN * 9.8 * gravity_scale
	var dt := 0.05

	var time := 0.0
	while time < max_time:
		vel += gravity * dt
		vel += wind_force * wind_resistance * dt
		pos += vel * dt
		time += dt

		if pos.y <= 0:
			return Vector3(pos.x, 0, pos.z)

	return pos
