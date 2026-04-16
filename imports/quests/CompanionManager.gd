extends Node
## Companion Manager - Tracks all owned companions across the game
## Autoload singleton

signal companion_acquired(companion_id: String)
signal companion_summoned(companion_id: String)
signal companion_dismissed(companion_id: String)
signal active_party_changed(party: Array)

## Maximum companions that can follow player at once
const MAX_PARTY_SIZE := 3

## All companion definitions
const COMPANION_DATABASE := {
	# ====== STARTER PETS ======
	"puppy_golden": {
		"id": "puppy_golden",
		"name": "Goldie",
		"species": "dog",
		"type": "pet",
		"description": "A loyal golden retriever puppy!",
		"scene_path": "res://scenes/companions/puppy_golden.tscn",
		"unlock_method": "starter",  # Given at start
		"abilities": ["fetch", "dig"]
	},

	"kitten_tabby": {
		"id": "kitten_tabby",
		"name": "Whiskers",
		"species": "cat",
		"type": "pet",
		"description": "A curious tabby kitten!",
		"scene_path": "res://scenes/companions/kitten_tabby.tscn",
		"unlock_method": "starter",
		"abilities": ["climb", "hunt_mice"]
	},

	# ====== QUEST REWARD COMPANIONS ======
	"bunny_white": {
		"id": "bunny_white",
		"name": "Snowball",
		"species": "rabbit",
		"type": "pet",
		"description": "A fluffy white bunny!",
		"scene_path": "res://scenes/companions/bunny_white.tscn",
		"unlock_method": "quest",
		"unlock_quest": "SC100",  # Self-Care quest
		"abilities": ["hop", "burrow"]
	},

	"parrot_rainbow": {
		"id": "parrot_rainbow",
		"name": "Echo",
		"species": "parrot",
		"type": "pet",
		"description": "A colorful talking parrot!",
		"scene_path": "res://scenes/companions/parrot_rainbow.tscn",
		"unlock_method": "quest",
		"unlock_quest": "LC200",  # Language quest
		"abilities": ["mimic", "fly_scout"]
	},

	"turtle_wise": {
		"id": "turtle_wise",
		"name": "Sheldon",
		"species": "turtle",
		"type": "pet",
		"description": "A slow but wise turtle!",
		"scene_path": "res://scenes/companions/turtle_wise.tscn",
		"unlock_method": "quest",
		"unlock_quest": "MM100",  # Meditation quest
		"abilities": ["shield", "swim"]
	},

	# ====== DRAGON BALL WISH COMPANIONS ======
	"dragon_mini": {
		"id": "dragon_mini",
		"name": "Draco Jr.",
		"species": "dragon",
		"type": "companion",
		"description": "A baby dragon! Breathes tiny flames!",
		"scene_path": "res://scenes/companions/dragon_mini.tscn",
		"unlock_method": "wish",
		"abilities": ["fire_breath", "fly", "treasure_sense"]
	},

	"phoenix_baby": {
		"id": "phoenix_baby",
		"name": "Ember",
		"species": "phoenix",
		"type": "companion",
		"description": "A baby phoenix that glows with warmth!",
		"scene_path": "res://scenes/companions/phoenix_baby.tscn",
		"unlock_method": "wish",
		"abilities": ["heal_aura", "fly", "rebirth"]
	},

	"unicorn_foal": {
		"id": "unicorn_foal",
		"name": "Sparkle",
		"species": "unicorn",
		"type": "companion",
		"description": "A magical unicorn foal!",
		"scene_path": "res://scenes/companions/unicorn_foal.tscn",
		"unlock_method": "wish",
		"abilities": ["magic_shield", "purify", "rainbow_trail"]
	},

	# ====== LEVEL MILESTONE COMPANIONS ======
	"owl_scholar": {
		"id": "owl_scholar",
		"name": "Professor Hoot",
		"species": "owl",
		"type": "helper",
		"description": "A scholarly owl that helps with learning!",
		"scene_path": "res://scenes/companions/owl_scholar.tscn",
		"unlock_method": "level",
		"unlock_level": 25,
		"abilities": ["hint", "night_vision", "wisdom"]
	},

	"fox_clever": {
		"id": "fox_clever",
		"name": "Sly",
		"species": "fox",
		"type": "helper",
		"description": "A clever fox that finds hidden treasures!",
		"scene_path": "res://scenes/companions/fox_clever.tscn",
		"unlock_method": "level",
		"unlock_level": 50,
		"abilities": ["treasure_hunt", "stealth", "agility"]
	},

	"wolf_guardian": {
		"id": "wolf_guardian",
		"name": "Luna",
		"species": "wolf",
		"type": "guardian",
		"description": "A protective wolf companion!",
		"scene_path": "res://scenes/companions/wolf_guardian.tscn",
		"unlock_method": "level",
		"unlock_level": 75,
		"abilities": ["protect", "howl", "pack_sense"]
	},

	# ====== SPECIAL EVENT COMPANIONS ======
	"penguin_winter": {
		"id": "penguin_winter",
		"name": "Waddles",
		"species": "penguin",
		"type": "pet",
		"description": "A winter event penguin!",
		"scene_path": "res://scenes/companions/penguin_winter.tscn",
		"unlock_method": "event",
		"unlock_event": "winter_festival",
		"abilities": ["slide", "swim", "fish"]
	},

	"firefly_swarm": {
		"id": "firefly_swarm",
		"name": "Glow Squad",
		"species": "fireflies",
		"type": "pet",
		"description": "A group of magical fireflies!",
		"scene_path": "res://scenes/companions/firefly_swarm.tscn",
		"unlock_method": "event",
		"unlock_event": "summer_nights",
		"abilities": ["light", "distract", "illuminate_path"]
	}
}

## Owned companions
var owned_companions: Array[String] = []

## Currently active party (following player)
var active_party: Array[String] = []

## Companion instances in current scene
var companion_instances: Dictionary = {}  # id -> CompanionEntity


func _ready() -> void:
	# Connect to events
	EventBus.quest_completed.connect(_on_quest_completed)
	EventBus.level_up.connect(_on_level_up)

	# Give starter pets
	_check_starters()


func _check_starters() -> void:
	for comp_id in COMPANION_DATABASE.keys():
		var data: Dictionary = COMPANION_DATABASE[comp_id]
		if data.unlock_method == "starter":
			if not owned_companions.has(comp_id):
				acquire_companion(comp_id)


## Acquire a new companion
func acquire_companion(companion_id: String) -> bool:
	if not COMPANION_DATABASE.has(companion_id):
		return false

	if owned_companions.has(companion_id):
		return false  # Already owned

	owned_companions.append(companion_id)
	emit_signal("companion_acquired", companion_id)

	var data: Dictionary = COMPANION_DATABASE[companion_id]
	EventBus.emit_signal("notification", "New companion: %s!" % data.name, "discovery")

	return true


## Add companion to active party
func summon_to_party(companion_id: String) -> bool:
	if not owned_companions.has(companion_id):
		return false

	if active_party.has(companion_id):
		return false  # Already in party

	if active_party.size() >= MAX_PARTY_SIZE:
		EventBus.emit_signal("notification", "Party is full! (Max %d)" % MAX_PARTY_SIZE, "error")
		return false

	active_party.append(companion_id)
	emit_signal("companion_summoned", companion_id)
	emit_signal("active_party_changed", active_party)

	return true


## Remove companion from active party
func dismiss_from_party(companion_id: String) -> bool:
	if not active_party.has(companion_id):
		return false

	active_party.erase(companion_id)
	emit_signal("companion_dismissed", companion_id)
	emit_signal("active_party_changed", active_party)

	return true


## Get all owned companions
func get_owned_companions() -> Array:
	var companions := []
	for comp_id in owned_companions:
		if COMPANION_DATABASE.has(comp_id):
			companions.append(COMPANION_DATABASE[comp_id])
	return companions


## Get companions available for party
func get_available_for_party() -> Array:
	var available := []
	for comp_id in owned_companions:
		if not active_party.has(comp_id):
			available.append(COMPANION_DATABASE[comp_id])
	return available


## Get current party data
func get_party_data() -> Array:
	var party := []
	for comp_id in active_party:
		if COMPANION_DATABASE.has(comp_id):
			party.append(COMPANION_DATABASE[comp_id])
	return party


## Get companion by ID
func get_companion_data(companion_id: String) -> Dictionary:
	return COMPANION_DATABASE.get(companion_id, {})


## Check for quest reward companions
func _on_quest_completed(quest_id: String, _rewards: Dictionary) -> void:
	for comp_id in COMPANION_DATABASE.keys():
		var data: Dictionary = COMPANION_DATABASE[comp_id]
		if data.unlock_method == "quest" and data.unlock_quest == quest_id:
			acquire_companion(comp_id)


## Check for level milestone companions
func _on_level_up(new_level: int) -> void:
	for comp_id in COMPANION_DATABASE.keys():
		var data: Dictionary = COMPANION_DATABASE[comp_id]
		if data.unlock_method == "level" and data.unlock_level <= new_level:
			acquire_companion(comp_id)


## Spawn companion instance in scene
func spawn_companion(companion_id: String, position: Vector3, parent: Node) -> CompanionEntity:
	if not COMPANION_DATABASE.has(companion_id):
		return null

	var data: Dictionary = COMPANION_DATABASE[companion_id]
	var scene := load(data.scene_path) as PackedScene
	if not scene:
		push_warning("[CompanionManager] Failed to load: %s" % data.scene_path)
		return null

	var companion := scene.instantiate() as CompanionEntity
	companion.companion_id = companion_id
	companion.companion_name = data.name
	companion.companion_type = data.type
	companion.species = data.species
	companion.global_position = position

	parent.add_child(companion)
	companion_instances[companion_id] = companion

	return companion


## Get companion instance
func get_companion_instance(companion_id: String) -> CompanionEntity:
	return companion_instances.get(companion_id, null)


## Use companion ability
func use_ability(companion_id: String, ability_name: String) -> bool:
	if not COMPANION_DATABASE.has(companion_id):
		return false

	var data: Dictionary = COMPANION_DATABASE[companion_id]
	if not ability_name in data.abilities:
		return false

	var instance := get_companion_instance(companion_id)
	if not instance:
		return false

	# Execute ability
	match ability_name:
		"fetch":
			# Find nearby collectible
			EventBus.emit_signal("companion_ability", "fetch", instance.global_position)
		"dig":
			# Dig for buried treasure
			EventBus.emit_signal("companion_ability", "dig", instance.global_position)
		"fly_scout":
			# Reveal nearby area
			EventBus.emit_signal("companion_ability", "scout", instance.global_position)
		"treasure_sense":
			# Highlight nearby treasures
			EventBus.emit_signal("companion_ability", "treasure_sense", instance.global_position)
		"hint":
			# Give quest hint
			EventBus.emit_signal("hint_requested", "companion")
		_:
			pass

	return true


## Save/Load
func get_save_data() -> Dictionary:
	return {
		"owned": owned_companions,
		"party": active_party
	}


func load_save_data(data: Dictionary) -> void:
	if data.has("owned"):
		owned_companions = data.owned
	if data.has("party"):
		active_party = data.party
		emit_signal("active_party_changed", active_party)
