extends Control
class_name AimUI
## Aim UI - Shows trajectory, wind, distance, and charge
## Educational: Teaches physics concepts through gameplay

signal aim_assist_toggled(enabled: bool)

@export_category("Trajectory Display")
@export var trajectory_line: Line2D
@export var impact_marker: TextureRect
@export var trajectory_color: Color = Color(1, 0.8, 0.2, 0.7)
@export var trajectory_points: int = 30

@export_category("Wind Indicator")
@export var wind_arrow: TextureRect
@export var wind_label: Label
@export var wind_compass: Control

@export_category("Charge Meter")
@export var charge_bar: ProgressBar
@export var charge_label: Label
@export var power_indicator: TextureRect

@export_category("Distance/Info")
@export var distance_label: Label
@export var accuracy_label: Label
@export var damage_preview: Label

@export_category("Crosshair")
@export var crosshair: TextureRect
@export var crosshair_accuracy_ring: TextureRect

@export_category("Educational Mode")
## Show physics explanations for learning
@export var educational_mode: bool = true
@export var physics_tip_label: Label

## References
var current_weapon: ProjectileWeapon = null
var camera: Camera3D = null

## State
var is_active: bool = false
var aim_data: Dictionary = {}

## Physics tips for educational mode
const PHYSICS_TIPS := [
	"Higher power = farther distance!",
	"Wind pushes your shot sideways",
	"Aim higher for distant targets",
	"Gravity pulls projectiles down",
	"Heavier objects fall faster!",
	"Less wind = easier aiming",
	"Full charge = maximum power",
	"Arrows fly straighter than rocks"
]


func _ready() -> void:
	visible = false

	# Get camera reference
	camera = get_viewport().get_camera_3d()

	# Connect to weapon events
	EventBus.weapon_aim_started.connect(_on_aim_started)
	EventBus.weapon_aim_ended.connect(_on_aim_ended)


func _process(_delta: float) -> void:
	if not is_active or not current_weapon:
		return

	_update_trajectory()
	_update_wind_indicator()
	_update_charge_meter()
	_update_info_display()
	_update_crosshair()


func _on_aim_started(weapon: ProjectileWeapon) -> void:
	current_weapon = weapon
	is_active = true
	visible = true

	# Connect to weapon's aim signal
	if not weapon.weapon_aimed.is_connected(_on_weapon_aimed):
		weapon.weapon_aimed.connect(_on_weapon_aimed)

	# Show random physics tip
	if educational_mode and physics_tip_label:
		physics_tip_label.text = PHYSICS_TIPS[randi() % PHYSICS_TIPS.size()]
		physics_tip_label.visible = true


func _on_aim_ended() -> void:
	is_active = false
	visible = false

	if current_weapon and current_weapon.weapon_aimed.is_connected(_on_weapon_aimed):
		current_weapon.weapon_aimed.disconnect(_on_weapon_aimed)

	current_weapon = null


func _on_weapon_aimed(data: Dictionary) -> void:
	aim_data = data


func _update_trajectory() -> void:
	if not trajectory_line or aim_data.is_empty():
		return

	# Get trajectory points from weapon
	var world_points := current_weapon.get_trajectory_points(trajectory_points)

	# Convert to screen coordinates
	var screen_points := PackedVector2Array()
	for point in world_points:
		if camera:
			var screen_pos := camera.unproject_position(point)
			# Only add if in front of camera
			if camera.is_position_behind(point):
				break
			screen_points.append(screen_pos)

	trajectory_line.points = screen_points
	trajectory_line.default_color = trajectory_color

	# Position impact marker at end of trajectory
	if impact_marker and screen_points.size() > 0:
		impact_marker.position = screen_points[-1] - impact_marker.size / 2
		impact_marker.visible = true


func _update_wind_indicator() -> void:
	if not wind_arrow or not aim_data.has("wind"):
		return

	var wind: Vector3 = aim_data.wind

	# Calculate wind strength and direction
	var wind_strength := Vector2(wind.x, wind.z).length()
	var wind_direction := atan2(wind.x, wind.z)

	# Rotate arrow to show wind direction
	wind_arrow.rotation = wind_direction

	# Scale arrow based on strength
	var scale_factor: float = clamp(wind_strength / 10.0, 0.3, 1.5)
	wind_arrow.scale = Vector2.ONE * scale_factor

	# Color based on strength
	if wind_strength < 2.0:
		wind_arrow.modulate = Color.GREEN  # Light wind
	elif wind_strength < 5.0:
		wind_arrow.modulate = Color.YELLOW  # Moderate wind
	else:
		wind_arrow.modulate = Color.RED  # Strong wind

	# Update label
	if wind_label:
		wind_label.text = "Wind: %.1f m/s" % wind_strength

		# Educational: Direction in words
		if educational_mode:
			var direction_name := _get_wind_direction_name(wind_direction)
			wind_label.text += " (%s)" % direction_name


func _get_wind_direction_name(angle: float) -> String:
	# Convert angle to compass direction
	var deg := rad_to_deg(angle)
	if deg < 0:
		deg += 360

	if deg < 22.5 or deg >= 337.5:
		return "N"
	elif deg < 67.5:
		return "NE"
	elif deg < 112.5:
		return "E"
	elif deg < 157.5:
		return "SE"
	elif deg < 202.5:
		return "S"
	elif deg < 247.5:
		return "SW"
	elif deg < 292.5:
		return "W"
	else:
		return "NW"


func _update_charge_meter() -> void:
	if not charge_bar or not aim_data.has("charge"):
		return

	var charge: float = aim_data.charge

	charge_bar.value = charge * 100

	# Color based on charge level
	if charge < 0.3:
		charge_bar.modulate = Color.RED
	elif charge < 0.7:
		charge_bar.modulate = Color.YELLOW
	else:
		charge_bar.modulate = Color.GREEN

	# Update label
	if charge_label:
		charge_label.text = "Power: %d%%" % int(charge * 100)

	# Power indicator animation
	if power_indicator:
		power_indicator.scale = Vector2.ONE * (0.8 + charge * 0.4)


func _update_info_display() -> void:
	# Distance to impact point
	if distance_label and aim_data.has("max_distance"):
		var dist: float = aim_data.max_distance
		distance_label.text = "Range: %.1fm" % dist

	# Accuracy percentage
	if accuracy_label and aim_data.has("accuracy"):
		var acc: float = aim_data.accuracy * 100
		accuracy_label.text = "Accuracy: %d%%" % int(acc)

		# Color based on accuracy
		if acc > 80:
			accuracy_label.modulate = Color.GREEN
		elif acc > 50:
			accuracy_label.modulate = Color.YELLOW
		else:
			accuracy_label.modulate = Color.RED

	# Damage preview
	if damage_preview and current_weapon:
		var charge: float = aim_data.get("charge", 0.0)
		var dmg := current_weapon.base_damage * (1.0 + charge)
		damage_preview.text = "Damage: %d" % int(dmg)


func _update_crosshair() -> void:
	if not crosshair:
		return

	# Center crosshair on screen
	var center := get_viewport_rect().size / 2
	crosshair.position = center - crosshair.size / 2

	# Accuracy ring expands based on inaccuracy
	if crosshair_accuracy_ring and aim_data.has("accuracy"):
		var acc: float = aim_data.accuracy
		var ring_scale := 1.0 + (1.0 - acc) * 2.0  # Larger ring = less accurate
		crosshair_accuracy_ring.scale = Vector2.ONE * ring_scale


## Toggle educational mode
func set_educational_mode(enabled: bool) -> void:
	educational_mode = enabled

	if physics_tip_label:
		physics_tip_label.visible = enabled


## Show specific physics lesson
func show_physics_lesson(lesson: String) -> void:
	if physics_tip_label:
		physics_tip_label.text = lesson
		physics_tip_label.visible = true

		# Auto-hide after delay
		await get_tree().create_timer(5.0).timeout
		physics_tip_label.visible = false


## Highlight trajectory for tutorial
func highlight_trajectory() -> void:
	if trajectory_line:
		# Flash the trajectory
		var tween := create_tween()
		tween.tween_property(trajectory_line, "modulate:a", 1.0, 0.2)
		tween.tween_property(trajectory_line, "modulate:a", 0.5, 0.2)
		tween.set_loops(3)


## Show wind compensation guide
func show_wind_compensation() -> void:
	if not current_weapon or not current_weapon is BowAndArrow:
		return

	var bow := current_weapon as BowAndArrow
	var compensation := bow.get_wind_compensation()

	# Show arrow pointing where to aim to compensate
	if physics_tip_label:
		physics_tip_label.text = "Aim slightly %s to compensate for wind!" % _get_compensation_direction(compensation)


func _get_compensation_direction(comp: Vector2) -> String:
	if comp.x > 0.01:
		return "right"
	elif comp.x < -0.01:
		return "left"
	elif comp.y > 0.01:
		return "up"
	elif comp.y < -0.01:
		return "down"
	else:
		return "straight"
