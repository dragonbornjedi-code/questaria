extends Node3D
class_name Shield
## Shield - Defensive equipment tied to Physical Fitness (PF) category
## Blocking teaches timing, stamina management, and physical awareness

signal block_started()
signal block_ended()
signal block_successful(damage_blocked: float)
signal parry_successful(attacker: Node3D)
signal shield_broken()
signal stamina_depleted()

## Shield tiers matching Physical Fitness progression
enum ShieldTier {
	WOODEN,     # PF001-099 - Basic blocking
	IRON,       # PF100-199 - Stronger blocks
	STEEL,      # PF200-299 - Can parry
	LEGENDARY   # PF300+ - Perfect blocks
}

@export_category("Shield Stats")
@export var shield_id: String = ""
@export var shield_name: String = "Wooden Shield"
@export var tier: ShieldTier = ShieldTier.WOODEN
@export var unlock_level: int = 1

@export_category("Defense")
## Percentage of damage blocked (0.0 - 1.0)
@export_range(0.0, 1.0) var block_percentage: float = 0.5
## Shield durability (0 = broken)
@export var max_durability: float = 100.0
## Damage taken per block
@export var durability_cost_per_block: float = 5.0

@export_category("Stamina")
## Stamina cost to raise shield
@export var stamina_cost_raise: float = 5.0
## Stamina cost per second while blocking
@export var stamina_cost_hold: float = 10.0
## Stamina cost on successful block
@export var stamina_cost_block: float = 15.0

@export_category("Parry")
## Can this shield parry? (Steel+ tier)
@export var can_parry: bool = false
## Parry window in seconds
@export var parry_window: float = 0.2
## Parry stuns attacker for this long
@export var parry_stun_duration: float = 1.0

@export_category("Physical")
## How much the shield slows movement while raised
@export_range(0.0, 1.0) var movement_penalty: float = 0.3
## Shield collision shape for blocking
@export var block_area: Area3D

@export_category("Visual")
@export var shield_mesh: MeshInstance3D
@export var animator: AnimationPlayer

## State
var is_blocking: bool = false
var block_start_time: float = 0.0
var current_durability: float = 100.0
var is_broken: bool = false

## Reference to player
var player: Node = null
var player_stamina: float = 100.0


func _ready() -> void:
	current_durability = max_durability

	if block_area:
		block_area.area_entered.connect(_on_area_entered)
		block_area.body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if is_blocking and not is_broken:
		# Drain stamina while blocking
		_consume_stamina(stamina_cost_hold * delta)

		if player_stamina <= 0:
			end_block()
			emit_signal("stamina_depleted")


## Start blocking
func start_block() -> bool:
	if is_broken:
		EventBus.emit_signal("notification", "Shield is broken!", "error")
		return false

	if player_stamina < stamina_cost_raise:
		EventBus.emit_signal("notification", "Not enough stamina!", "warning")
		return false

	is_blocking = true
	block_start_time = Time.get_ticks_msec() / 1000.0

	_consume_stamina(stamina_cost_raise)

	if animator:
		animator.play("block_raise")

	# Enable block collision
	if block_area:
		block_area.monitoring = true

	# Apply movement penalty
	if player and player.has_method("apply_movement_modifier"):
		player.apply_movement_modifier("shield_block", 1.0 - movement_penalty)

	emit_signal("block_started")
	return true


## End blocking
func end_block() -> void:
	if not is_blocking:
		return

	is_blocking = false

	if animator:
		animator.play("block_lower")

	if block_area:
		block_area.monitoring = false

	# Remove movement penalty
	if player and player.has_method("remove_movement_modifier"):
		player.remove_movement_modifier("shield_block")

	emit_signal("block_ended")


## Process incoming attack
func receive_attack(damage: float, attacker: Node3D = null) -> Dictionary:
	if not is_blocking:
		return {"blocked": false, "damage_taken": damage}

	# Check for parry (early in block window)
	var time_blocking: float = Time.get_ticks_msec() / 1000.0 - block_start_time
	var is_parry: bool = can_parry and time_blocking <= parry_window

	if is_parry:
		return _handle_parry(attacker)
	else:
		return _handle_block(damage)


func _handle_parry(attacker: Node3D) -> Dictionary:
	# Perfect parry - no damage, stun attacker
	if animator:
		animator.play("parry")

	# Stun attacker
	if attacker and attacker.has_method("apply_stun"):
		attacker.apply_stun(parry_stun_duration)

	# Minimal stamina cost
	_consume_stamina(stamina_cost_block * 0.5)

	# Small durability hit
	_apply_durability_damage(durability_cost_per_block * 0.25)

	emit_signal("parry_successful", attacker)
	EventBus.emit_signal("sfx_requested", "shield_parry", global_position)

	# Award XP for Physical Fitness
	EventBus.emit_signal("quest_progress", "PF_parry", 1)

	return {
		"blocked": true,
		"parried": true,
		"damage_taken": 0,
		"stun_applied": true
	}


func _handle_block(damage: float) -> Dictionary:
	# Normal block - reduce damage
	var blocked_damage: float = damage * block_percentage
	var damage_taken: float = damage - blocked_damage

	if animator:
		animator.play("block_hit")

	# Consume stamina
	_consume_stamina(stamina_cost_block)

	# Apply durability damage
	_apply_durability_damage(durability_cost_per_block)

	emit_signal("block_successful", blocked_damage)
	EventBus.emit_signal("sfx_requested", "shield_block", global_position)

	# Award XP for Physical Fitness
	EventBus.emit_signal("quest_progress", "PF_block", 1)

	return {
		"blocked": true,
		"parried": false,
		"damage_taken": damage_taken,
		"damage_blocked": blocked_damage
	}


func _consume_stamina(amount: float) -> void:
	player_stamina = max(player_stamina - amount, 0)

	if player and player.has_method("consume_stamina"):
		player.consume_stamina(amount)


func _apply_durability_damage(damage: float) -> void:
	current_durability -= damage

	if current_durability <= 0:
		current_durability = 0
		_break_shield()


func _break_shield() -> void:
	is_broken = true
	end_block()

	if animator:
		animator.play("break")

	EventBus.emit_signal("sfx_requested", "shield_break", global_position)
	emit_signal("shield_broken")

	# Notify player
	EventBus.emit_signal("notification", "%s broke!" % shield_name, "warning")


## Repair shield (at blacksmith or with items)
func repair(amount: float = -1) -> void:
	if amount < 0:
		# Full repair
		current_durability = max_durability
	else:
		current_durability = min(current_durability + amount, max_durability)

	if current_durability > 0:
		is_broken = false


## Collision detection for blocking
func _on_area_entered(area: Area3D) -> void:
	if not is_blocking:
		return

	# Check if it's a projectile
	if area.is_in_group("projectile"):
		var projectile = area.get_parent() as Projectile
		if projectile:
			var damage: float = projectile.damage if projectile else 10.0
			receive_attack(damage, null)
			projectile.queue_free()  # Block destroys projectile


func _on_body_entered(body: Node3D) -> void:
	if not is_blocking:
		return

	# Check if it's an attack hitbox
	if body.is_in_group("enemy_attack"):
		var damage: float = body.get_meta("damage", 10.0)
		var attacker = body.get_meta("owner", null)
		receive_attack(damage, attacker)


## Get shield info for UI
func get_info() -> Dictionary:
	return {
		"id": shield_id,
		"name": shield_name,
		"tier": ShieldTier.keys()[tier],
		"durability": current_durability,
		"max_durability": max_durability,
		"durability_percent": current_durability / max_durability * 100,
		"block_percent": block_percentage * 100,
		"can_parry": can_parry,
		"is_broken": is_broken
	}


## Sync stamina with player
func sync_stamina(amount: float) -> void:
	player_stamina = amount


## Save/Load
func get_save_data() -> Dictionary:
	return {
		"id": shield_id,
		"durability": current_durability,
		"is_broken": is_broken
	}


func load_save_data(data: Dictionary) -> void:
	current_durability = data.get("durability", max_durability)
	is_broken = data.get("is_broken", false)
