extends Area3D
class_name DragonBallReplica
## Dragon Ball Replica (Easter Egg) - NOT the real Dragon Balls!
## Real Dragon Balls are earned by passing testing levels every 5 levels.
## These replicas are hidden easter eggs that give bonus gold and hints!

@export_range(1, 7) var ball_number := 1
@export var gold_reward := 100
@export var spin_speed := 1.0
@export var float_speed := 0.8
@export var float_amount := 0.3
@export var glow_pulse_speed := 2.0

var initial_y := 0.0
var time := 0.0
var collected := false

@onready var mesh := $MeshInstance3D if has_node("MeshInstance3D") else null
@onready var light := $OmniLight3D if has_node("OmniLight3D") else null
@onready var stars := $Stars if has_node("Stars") else null


func _ready() -> void:
	initial_y = global_position.y
	body_entered.connect(_on_body_entered)
	add_to_group("dragon_ball_replicas")
	add_to_group("collectibles")
	add_to_group("easter_eggs")

	# Set up star display based on ball_number
	_setup_stars()


func _setup_stars() -> void:
	# Star meshes would be set up here based on ball_number
	# For now, handled visually in scene
	pass


func _process(delta: float) -> void:
	if collected:
		return

	time += delta

	# Slow majestic spin
	if mesh:
		mesh.rotate_y(spin_speed * delta)

	# Float up and down
	global_position.y = initial_y + sin(time * float_speed) * float_amount

	# Pulsing glow
	if light:
		light.light_energy = 1.0 + sin(time * glow_pulse_speed) * 0.3


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not collected:
		_collect()


func _collect() -> void:
	if collected:
		return

	collected = true

	# Give gold reward for finding the easter egg
	if GameManager:
		GameManager.add_gold(gold_reward)

	# Emit collectible event
	EventBus.emit_signal("collectible_picked", "dragon_ball_replica", gold_reward)

	# Play special sound
	EventBus.emit_signal("sfx_requested", "dragon_ball_collect", global_position)

	# Spawn legendary effect
	EventBus.emit_signal("spawn_effect", "dragon_ball_sparkle", global_position)

	# Easter egg notification with hint about real Dragon Balls
	var star_name := _get_star_name(ball_number)
	EventBus.emit_signal("notification",
		"Found a %s Dragon Ball Replica! +%d Gold\nReal Dragon Balls are earned at testing levels!" % [star_name, gold_reward],
		"discovery")

	# Easter egg found signal
	EventBus.emit_signal("easter_egg_found", "dragon_ball_replica_%d" % ball_number)

	# Camera focus for dramatic effect
	EventBus.emit_signal("camera_focus", self)
	await get_tree().create_timer(1.0).timeout
	EventBus.emit_signal("camera_release")

	# Remove ball
	queue_free()


func _get_star_name(ball: int) -> String:
	match ball:
		1: return "One-Star"
		2: return "Two-Star"
		3: return "Three-Star"
		4: return "Four-Star"
		5: return "Five-Star"
		6: return "Six-Star"
		7: return "Seven-Star"
		_: return "Mystery"


## Spawn a dragon ball replica at a hidden location
static func spawn_at(parent: Node, pos: Vector3, number: int) -> DragonBallReplica:
	var ball_scene := preload("res://scenes/world/DragonBall.tscn")
	var ball: DragonBallReplica = ball_scene.instantiate()
	ball.ball_number = number
	parent.add_child(ball)
	ball.global_position = pos
	EventBus.emit_signal("collectible_spawned", "dragon_ball_replica", pos)
	return ball
