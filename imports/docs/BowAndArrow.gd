extends ProjectileWeapon
class_name BowAndArrow
## Bow and Arrow - Advanced ranged weapon
## Requires higher level, more accurate, affected more by wind

signal arrow_nocked()
signal bowstring_drawn(amount: float)

@export_category("Bow Specific")
## Maximum draw distance for string
@export var max_draw_distance: float = 0.5
## Time to reach full draw
@export var full_draw_time: float = 1.2
## Stamina cost per second while drawn
@export var draw_stamina_cost: float = 5.0
## Arrow types available
@export var arrow_types: Array[PackedScene] = []

@export_category("Arrow Physics")
## Arrows are more affected by wind
@export var arrow_wind_multiplier: float = 1.5
## Arrow flight stabilization time
@export var stabilization_time: float = 0.3

## Visual components
@onready var bowstring: Node3D = $Bowstring if has_node("Bowstring") else null
@onready var arrow_nock: Marker3D = $ArrowNock if has_node("ArrowNock") else null
@onready var bow_limb_top: Node3D = $LimbTop if has_node("LimbTop") else null
@onready var bow_limb_bottom: Node3D = $LimbBottom if has_node("LimbBottom") else null

## State
var current_arrow: Node3D = null
var arrow_type_index: int = 0
var draw_time: float = 0.0
var is_fully_drawn: bool = false

## Arrow types
enum ArrowType { STANDARD, FIRE, ICE, SHOCK, ROPE }


func _ready() -> void:
	super._ready()

	# Bow defaults - more powerful but requires skill
	weapon_type = WeaponType.BOW
	weapon_name = "Longbow"
	unlock_level = 15  # Unlock at level 15
	base_damage = 20.0
	launch_speed = 35.0
	max_charge_multiplier = 2.5
	base_accuracy = 0.9  # More accurate than slingshot
	gravity_scale = 0.7  # Arrows fly farther
	uses_ammo = true
	max_ammo = 25
	reload_time = 0.8


func _process(delta: float) -> void:
	super._process(delta)

	if is_charging:
		draw_time += delta
		_update_draw_visuals()

		# Check for full draw
		if draw_time >= full_draw_time and not is_fully_drawn:
			is_fully_drawn = true
			_on_full_draw()


func start_aim() -> void:
	super.start_aim()

	# Nock arrow when aiming
	_nock_arrow()


func start_charge() -> void:
	super.start_charge()

	draw_time = 0.0
	is_fully_drawn = false


func _nock_arrow() -> void:
	if current_arrow or not arrow_nock:
		return

	# Get arrow scene
	var arrow_scene: PackedScene
	if arrow_types.size() > arrow_type_index:
		arrow_scene = arrow_types[arrow_type_index]
	elif projectile_scene:
		arrow_scene = projectile_scene

	if arrow_scene:
		current_arrow = arrow_scene.instantiate()
		arrow_nock.add_child(current_arrow)

		# Position arrow
		current_arrow.rotation = Vector3.ZERO

		emit_signal("arrow_nocked")


func _update_draw_visuals() -> void:
	# Calculate draw amount (0-1)
	var draw_amount: float = min(draw_time / full_draw_time, 1.0)
	charge_amount = draw_amount

	emit_signal("bowstring_drawn", draw_amount)

	# Pull bowstring back
	if bowstring and arrow_nock:
		var pull_offset: Vector3 = Vector3.BACK * max_draw_distance * draw_amount
		bowstring.position = pull_offset
		arrow_nock.position = pull_offset

	# Bend bow limbs
	if bow_limb_top:
		bow_limb_top.rotation.x = deg_to_rad(-15 * draw_amount)
	if bow_limb_bottom:
		bow_limb_bottom.rotation.x = deg_to_rad(15 * draw_amount)

	# Camera shake at full draw (tension)
	if is_fully_drawn:
		EventBus.emit_signal("camera_shake", 0.02)


func _on_full_draw() -> void:
	# Play tension sound
	EventBus.emit_signal("sfx_requested", "bow_tension", global_position)

	# Haptic feedback on mobile
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(30)


func fire() -> void:
	if not is_aiming or is_reloading:
		return

	# Remove arrow from nock
	if current_arrow:
		current_arrow.queue_free()
		current_arrow = null

	# Calculate arrow-specific physics
	var base_wind := wind_vector
	wind_vector = base_wind * arrow_wind_multiplier

	# Call parent fire
	super.fire()

	# Restore wind
	wind_vector = base_wind

	# Reset visuals
	_reset_bow_visuals()

	# Play release sound
	EventBus.emit_signal("sfx_requested", "bow_release", global_position)


func cancel_aim() -> void:
	super.cancel_aim()

	# Remove nocked arrow
	if current_arrow:
		current_arrow.queue_free()
		current_arrow = null

	_reset_bow_visuals()
	draw_time = 0.0
	is_fully_drawn = false


func _reset_bow_visuals() -> void:
	if bowstring:
		bowstring.position = Vector3.ZERO
	if arrow_nock:
		arrow_nock.position = Vector3.ZERO
	if bow_limb_top:
		bow_limb_top.rotation.x = 0
	if bow_limb_bottom:
		bow_limb_bottom.rotation.x = 0


## Switch arrow type
func cycle_arrow_type() -> void:
	arrow_type_index = (arrow_type_index + 1) % max(arrow_types.size(), 1)

	# Re-nock with new arrow type
	if current_arrow:
		current_arrow.queue_free()
		current_arrow = null
		_nock_arrow()


## Get current arrow type
func get_current_arrow_type() -> ArrowType:
	return arrow_type_index as ArrowType


## Special shot: Aimed shot (slower but perfect accuracy)
func aimed_shot() -> void:
	# Require full draw
	if not is_fully_drawn:
		return

	# Perfect accuracy shot
	var old_accuracy := base_accuracy
	base_accuracy = 1.0

	fire()

	base_accuracy = old_accuracy


## Special shot: Quick shot (less damage, faster)
func quick_shot() -> void:
	if charge_amount < 0.3:
		return

	# Fire with current charge even if not full
	fire()


## Get draw percentage for UI
func get_draw_percentage() -> float:
	return min(draw_time / full_draw_time, 1.0) * 100.0


## Calculate wind compensation angle
func get_wind_compensation() -> Vector2:
	# Help player compensate for wind
	var wind_effect := wind_vector * arrow_wind_multiplier

	# Calculate angle adjustment needed
	var compensation := Vector2(
		-wind_effect.x / launch_speed * 0.1,
		-wind_effect.z / launch_speed * 0.1
	)

	return compensation
