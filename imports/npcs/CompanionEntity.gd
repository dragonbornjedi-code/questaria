extends CharacterBody3D
class_name CompanionEntity
## Companion Entity - Pets/companions that roam the town and follow player
## Can be summoned from town to dungeons for special events

signal reached_destination()
signal started_activity(activity: String)
signal mood_changed(new_mood: String)

enum CompanionState {
	IDLE,
	ROAMING,
	FOLLOWING,
	PLAYING,
	SLEEPING,
	EATING,
	INTERACTING
}

enum CompanionMood {
	HAPPY,
	CONTENT,
	TIRED,
	HUNGRY,
	EXCITED,
	LONELY
}

@export_category("Companion Info")
@export var companion_id: String = ""
@export var companion_name: String = "Companion"
@export var companion_type: String = "pet"  # pet, mount, helper
@export var species: String = "dog"

@export_category("Stats")
@export var move_speed: float = 3.0
@export var run_speed: float = 6.0
@export var wander_radius: float = 20.0
@export var interaction_range: float = 2.0

@export_category("Needs")
@export var max_energy: float = 100.0
@export var max_hunger: float = 100.0
@export var max_happiness: float = 100.0

@export_category("Components")
@export var navigation_agent: NavigationAgent3D
@export var animator: AnimationPlayer
@export var mesh: Node3D

## Current state
var current_state: CompanionState = CompanionState.IDLE
var current_mood: CompanionMood = CompanionMood.CONTENT
var is_roaming_mode: bool = false
var roam_bounds: AABB = AABB()

## Needs
var energy: float = 100.0
var hunger: float = 100.0
var happiness: float = 100.0

## Movement
var target_position: Vector3 = Vector3.ZERO
var home_position: Vector3 = Vector3.ZERO
var follow_target: Node3D = null

## Timers
var idle_timer: float = 0.0
var activity_timer: float = 0.0
var needs_timer: float = 0.0

## Activity spots in town
var known_food_bowls: Array[Node3D] = []
var known_beds: Array[Node3D] = []
var known_play_areas: Array[Node3D] = []

const IDLE_MIN_TIME := 2.0
const IDLE_MAX_TIME := 8.0
const NEEDS_UPDATE_INTERVAL := 1.0


func _ready() -> void:
	home_position = global_position

	# Find activity spots
	_discover_activity_spots()

	# Start in idle
	_enter_state(CompanionState.IDLE)


func _physics_process(delta: float) -> void:
	# Update needs
	needs_timer += delta
	if needs_timer >= NEEDS_UPDATE_INTERVAL:
		needs_timer = 0.0
		_update_needs(NEEDS_UPDATE_INTERVAL)

	# State machine
	match current_state:
		CompanionState.IDLE:
			_process_idle(delta)
		CompanionState.ROAMING:
			_process_roaming(delta)
		CompanionState.FOLLOWING:
			_process_following(delta)
		CompanionState.PLAYING:
			_process_playing(delta)
		CompanionState.SLEEPING:
			_process_sleeping(delta)
		CompanionState.EATING:
			_process_eating(delta)
		CompanionState.INTERACTING:
			_process_interacting(delta)


func _enter_state(new_state: CompanionState) -> void:
	current_state = new_state

	match new_state:
		CompanionState.IDLE:
			idle_timer = randf_range(IDLE_MIN_TIME, IDLE_MAX_TIME)
			_play_animation("idle")

		CompanionState.ROAMING:
			_pick_random_destination()
			_play_animation("walk")

		CompanionState.FOLLOWING:
			_play_animation("run")

		CompanionState.PLAYING:
			activity_timer = randf_range(5.0, 15.0)
			_play_animation("play")
			emit_signal("started_activity", "playing")

		CompanionState.SLEEPING:
			activity_timer = randf_range(10.0, 30.0)
			_play_animation("sleep")
			emit_signal("started_activity", "sleeping")

		CompanionState.EATING:
			activity_timer = randf_range(3.0, 8.0)
			_play_animation("eat")
			emit_signal("started_activity", "eating")


func _process_idle(delta: float) -> void:
	idle_timer -= delta

	if idle_timer <= 0:
		# Decide next action based on needs
		_decide_next_action()


func _process_roaming(delta: float) -> void:
	if not navigation_agent:
		return

	if navigation_agent.is_navigation_finished():
		emit_signal("reached_destination")
		_enter_state(CompanionState.IDLE)
		return

	# Move toward destination
	var next_pos := navigation_agent.get_next_path_position()
	var direction := (next_pos - global_position).normalized()
	direction.y = 0

	velocity = direction * move_speed
	move_and_slide()

	# Face movement direction
	if velocity.length() > 0.1:
		mesh.look_at(global_position + velocity, Vector3.UP)


func _process_following(delta: float) -> void:
	if not follow_target:
		_enter_state(CompanionState.IDLE)
		return

	var distance := global_position.distance_to(follow_target.global_position)

	# Stop if close enough
	if distance < interaction_range:
		velocity = Vector3.ZERO
		_play_animation("idle")
		return

	# Update navigation
	if navigation_agent:
		navigation_agent.target_position = follow_target.global_position

		var next_pos := navigation_agent.get_next_path_position()
		var direction := (next_pos - global_position).normalized()
		direction.y = 0

		# Run if far, walk if close
		var speed := run_speed if distance > 5.0 else move_speed
		velocity = direction * speed
		move_and_slide()

		# Face movement direction
		if velocity.length() > 0.1:
			mesh.look_at(global_position + velocity, Vector3.UP)
			_play_animation("run" if distance > 5.0 else "walk")


func _process_playing(delta: float) -> void:
	activity_timer -= delta
	happiness = min(happiness + delta * 5, max_happiness)
	energy -= delta * 2

	if activity_timer <= 0 or energy < 20:
		_enter_state(CompanionState.IDLE)


func _process_sleeping(delta: float) -> void:
	activity_timer -= delta
	energy = min(energy + delta * 10, max_energy)

	if activity_timer <= 0 or energy >= max_energy:
		_enter_state(CompanionState.IDLE)


func _process_eating(delta: float) -> void:
	activity_timer -= delta
	hunger = min(hunger + delta * 15, max_hunger)

	if activity_timer <= 0 or hunger >= max_hunger:
		_enter_state(CompanionState.IDLE)


func _process_interacting(_delta: float) -> void:
	# Handled by external interaction system
	pass


func _update_needs(delta: float) -> void:
	# Decrease needs over time
	energy -= delta * 0.5
	hunger -= delta * 1.0
	happiness -= delta * 0.3

	energy = max(energy, 0)
	hunger = max(hunger, 0)
	happiness = max(happiness, 0)

	# Update mood based on needs
	_update_mood()


func _update_mood() -> void:
	var old_mood := current_mood

	if energy < 20:
		current_mood = CompanionMood.TIRED
	elif hunger < 20:
		current_mood = CompanionMood.HUNGRY
	elif happiness < 30:
		current_mood = CompanionMood.LONELY
	elif happiness > 80 and energy > 60:
		current_mood = CompanionMood.EXCITED
	elif happiness > 50:
		current_mood = CompanionMood.HAPPY
	else:
		current_mood = CompanionMood.CONTENT

	if current_mood != old_mood:
		emit_signal("mood_changed", CompanionMood.keys()[current_mood])


func _decide_next_action() -> void:
	# Priority: hunger > tiredness > play > roam

	if hunger < 30 and known_food_bowls.size() > 0:
		# Go eat
		var bowl := known_food_bowls[randi() % known_food_bowls.size()]
		_go_to_position(bowl.global_position)
		current_state = CompanionState.ROAMING
		# Will transition to eating when arrived
		return

	if energy < 30 and known_beds.size() > 0:
		# Go sleep
		var bed := known_beds[randi() % known_beds.size()]
		_go_to_position(bed.global_position)
		current_state = CompanionState.ROAMING
		return

	if happiness < 50 and known_play_areas.size() > 0 and randf() < 0.5:
		# Go play
		var area := known_play_areas[randi() % known_play_areas.size()]
		_go_to_position(area.global_position)
		current_state = CompanionState.ROAMING
		return

	# Default: random roaming
	if is_roaming_mode and randf() < 0.7:
		_enter_state(CompanionState.ROAMING)
	else:
		_enter_state(CompanionState.IDLE)


func _pick_random_destination() -> void:
	if not navigation_agent:
		return

	# Pick random point in bounds
	var random_offset := Vector3(
		randf_range(-wander_radius, wander_radius),
		0,
		randf_range(-wander_radius, wander_radius)
	)

	target_position = home_position + random_offset

	# Clamp to roam bounds
	if roam_bounds.size.length() > 0:
		target_position.x = clamp(target_position.x, roam_bounds.position.x, roam_bounds.end.x)
		target_position.z = clamp(target_position.z, roam_bounds.position.z, roam_bounds.end.z)

	navigation_agent.target_position = target_position


func _go_to_position(pos: Vector3) -> void:
	if navigation_agent:
		target_position = pos
		navigation_agent.target_position = pos


func _play_animation(anim_name: String) -> void:
	if animator and animator.has_animation(anim_name):
		animator.play(anim_name)


func _discover_activity_spots() -> void:
	# Find food bowls
	known_food_bowls.clear()
	for node in get_tree().get_nodes_in_group("pet_food"):
		known_food_bowls.append(node)

	# Find beds
	known_beds.clear()
	for node in get_tree().get_nodes_in_group("pet_bed"):
		known_beds.append(node)

	# Find play areas
	known_play_areas.clear()
	for node in get_tree().get_nodes_in_group("pet_play"):
		known_play_areas.append(node)


## Set roaming mode (free in town)
func set_roaming_mode(enabled: bool) -> void:
	is_roaming_mode = enabled
	if enabled:
		follow_target = null
		_enter_state(CompanionState.IDLE)


## Set roaming bounds
func set_roam_bounds(bounds: AABB) -> void:
	roam_bounds = bounds


## Start following a target
func follow(target: Node3D) -> void:
	follow_target = target
	is_roaming_mode = false
	_enter_state(CompanionState.FOLLOWING)


## Stop following
func stop_following() -> void:
	follow_target = null
	_enter_state(CompanionState.IDLE)


## Pet interaction (player pets the companion)
func pet() -> void:
	happiness = min(happiness + 20, max_happiness)
	_play_animation("happy")
	EventBus.emit_signal("sfx_requested", "pet_happy", global_position)

	# Visual feedback
	# TODO: Spawn heart particles


## Feed the companion
func feed(food_value: float = 30.0) -> void:
	hunger = min(hunger + food_value, max_hunger)
	_play_animation("eat")


## Teleport to position (for dungeon summoning)
func teleport_to(pos: Vector3) -> void:
	global_position = pos

	# Play teleport effect
	EventBus.emit_signal("spawn_effect", "teleport_in", pos)


## Get companion info for UI
func get_info() -> Dictionary:
	return {
		"id": companion_id,
		"name": companion_name,
		"type": companion_type,
		"species": species,
		"mood": CompanionMood.keys()[current_mood],
		"energy": energy,
		"hunger": hunger,
		"happiness": happiness
	}


## Save/Load
func get_save_data() -> Dictionary:
	return {
		"id": companion_id,
		"position": {"x": global_position.x, "y": global_position.y, "z": global_position.z},
		"energy": energy,
		"hunger": hunger,
		"happiness": happiness
	}


func load_save_data(data: Dictionary) -> void:
	if data.has("position"):
		global_position = Vector3(data.position.x, data.position.y, data.position.z)
	energy = data.get("energy", max_energy)
	hunger = data.get("hunger", max_hunger)
	happiness = data.get("happiness", max_happiness)
