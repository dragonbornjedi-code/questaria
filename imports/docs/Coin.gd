extends Area3D
class_name Coin
## Collectible coin - SM64 style spinning coin

@export var coin_value := 1
@export var spin_speed := 2.0
@export var bob_speed := 1.5
@export var bob_amount := 0.2
@export var magnet_range := 3.0
@export var magnet_speed := 15.0

var initial_y := 0.0
var time := 0.0
var collected := false
var magnet_target: Node3D = null

@onready var mesh := $MeshInstance3D if has_node("MeshInstance3D") else null


func _ready() -> void:
	initial_y = global_position.y
	body_entered.connect(_on_body_entered)
	add_to_group("coins")
	add_to_group("collectibles")


func _process(delta: float) -> void:
	if collected:
		return

	time += delta

	# Spin animation
	if mesh:
		mesh.rotate_y(spin_speed * delta)

	# Bob up and down
	global_position.y = initial_y + sin(time * bob_speed) * bob_amount

	# Magnet towards player if close enough
	if magnet_target:
		var direction := (magnet_target.global_position - global_position).normalized()
		global_position += direction * magnet_speed * delta

		# Collect if very close
		if global_position.distance_to(magnet_target.global_position) < 0.5:
			_collect()


func _physics_process(_delta: float) -> void:
	if collected:
		return

	# Check for player in magnet range
	var player := get_tree().get_first_node_in_group("player")
	if player and player is Node3D:
		var dist := global_position.distance_to(player.global_position)
		if dist <= magnet_range and not magnet_target:
			magnet_target = player


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and not collected:
		_collect()


func _collect() -> void:
	if collected:
		return

	collected = true

	# Add gold to player
	if GameManager:
		GameManager.add_gold(coin_value)

	# Emit collectible event (for quest tracking)
	EventBus.emit_signal("collectible_picked", "coin", coin_value)

	# Play sound effect
	EventBus.emit_signal("sfx_requested", "coin_collect", global_position)

	# Spawn collection effect
	EventBus.emit_signal("spawn_effect", "coin_sparkle", global_position)

	# Remove coin
	queue_free()


## Spawn a coin at a position
static func spawn_at(parent: Node, pos: Vector3, value: int = 1) -> Coin:
	var coin_scene := preload("res://scenes/world/Coin.tscn")
	var coin: Coin = coin_scene.instantiate()
	coin.coin_value = value
	parent.add_child(coin)
	coin.global_position = pos
	EventBus.emit_signal("collectible_spawned", "coin", pos)
	return coin
