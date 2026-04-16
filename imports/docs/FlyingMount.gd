extends Node3D
class_name FlyingMount
## Base class for all flying mounts
## Unlocked at level 100!

@export var mount_name := "Mount"
@export var flight_speed_multiplier := 1.0
@export var wing_flap_speed := 3.0
@export var idle_bob_speed := 1.5
@export var idle_bob_amount := 0.2

var is_flying := false
var time := 0.0

@onready var left_wing := get_node_or_null("LeftWing")
@onready var right_wing := get_node_or_null("RightWing")


func _ready() -> void:
	add_to_group("mounts")


func _process(delta: float) -> void:
	time += delta

	if is_flying:
		_animate_flying(delta)
	else:
		_animate_idle(delta)


func _animate_flying(delta: float) -> void:
	# Wing flapping
	if left_wing:
		left_wing.rotation.z = sin(time * wing_flap_speed * 2.0) * 0.5 + 0.3
	if right_wing:
		right_wing.rotation.z = -sin(time * wing_flap_speed * 2.0) * 0.5 - 0.3


func _animate_idle(delta: float) -> void:
	# Gentle bobbing
	position.y = sin(time * idle_bob_speed) * idle_bob_amount

	# Slow wing movement
	if left_wing:
		left_wing.rotation.z = sin(time * 0.5) * 0.1 + 0.3
	if right_wing:
		right_wing.rotation.z = -sin(time * 0.5) * 0.1 - 0.3


func start_flying() -> void:
	is_flying = true


func stop_flying() -> void:
	is_flying = false


func get_speed_multiplier() -> float:
	return flight_speed_multiplier
