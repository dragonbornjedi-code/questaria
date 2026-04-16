extends Node3D
class_name HubWorldManager
## Manages the Hub World - spawns NPCs, handles building interactions
## Attach to HubWorld root node

signal world_ready()

@export_group("NPC Settings")
@export var spawn_npcs := true
@export var npc_scene: PackedScene

@export_group("Debug")
@export var show_building_labels := true

# Building to category mapping - NPCs loaded from NPCDatabase
const BUILDING_CATEGORIES := {
	"Building_Literacy": "L",
	"Building_Math": "M",
	"Building_Science": "S",
	"Building_Tech": "T",
	"Building_History": "H",
	"Building_Language": "LC",
	"Building_Physical": "PF",
	"Building_Yoga": "YM",
	"Building_GrossMotor": "GM",
	"Building_FineMotor": "FM",
	"Building_Emotional": "ER",
	"Building_Social": "SS",
	"Building_SelfCare": "SC",
	"Building_Meditation": "MM",
	"Building_Household": "HS",
	"Building_Safety": "SA",
	"Building_Money": "MR",
	"Building_Time": "TM",
	"Building_Arts": "VA",
	"Building_Music": "MP",
	"Building_Shop": "SHOP",
}

# Human-readable category names for signs
const CATEGORY_NAMES := {
	"L": "Literacy",
	"M": "Mathematics",
	"S": "Science",
	"T": "Technology",
	"H": "History",
	"LC": "Language",
	"PF": "Fitness",
	"YM": "Yoga",
	"GM": "Gross Motor",
	"FM": "Fine Motor",
	"ER": "Emotions",
	"SS": "Social Skills",
	"SC": "Self-Care",
	"MM": "Meditation",
	"HS": "Household",
	"SA": "Safety",
	"MR": "Money",
	"TM": "Time",
	"VA": "Arts",
	"MP": "Music",
	"SHOP": "Shop"
}

# Category colors for signs (matches building colors)
const CATEGORY_COLORS := {
	"L": Color(0.9, 0.3, 0.3),      # Red - Literacy
	"M": Color(0.3, 0.5, 0.9),      # Blue - Math
	"S": Color(0.3, 0.8, 0.4),      # Green - Science
	"T": Color(0.5, 0.5, 0.5),      # Gray - Tech
	"H": Color(0.6, 0.4, 0.2),      # Brown - History
	"LC": Color(0.8, 0.6, 0.9),     # Lavender - Language
	"PF": Color(1.0, 0.5, 0.0),     # Orange - Fitness
	"YM": Color(0.4, 0.8, 0.8),     # Teal - Yoga
	"GM": Color(0.9, 0.9, 0.3),     # Yellow - Gross Motor
	"FM": Color(0.7, 0.4, 0.6),     # Mauve - Fine Motor
	"ER": Color(1.0, 0.6, 0.7),     # Pink - Emotions
	"SS": Color(0.5, 0.7, 1.0),     # Light Blue - Social
	"SC": Color(0.8, 0.9, 0.8),     # Mint - Self-Care
	"MM": Color(0.6, 0.4, 0.8),     # Purple - Meditation
	"HS": Color(0.5, 0.35, 0.2),    # Dark Brown - Household
	"SA": Color(1.0, 0.8, 0.0),     # Gold - Safety
	"MR": Color(0.0, 0.7, 0.3),     # Money Green
	"TM": Color(0.9, 0.7, 0.5),     # Tan - Time
	"VA": Color(0.9, 0.4, 0.8),     # Magenta - Arts
	"MP": Color(0.3, 0.3, 0.7),     # Indigo - Music
	"SHOP": Color(1.0, 0.84, 0.0)   # Gold - Shop
}

# Category to NPC mapping - uses full personality from NPCDatabase
const CATEGORY_TO_NPC := {
	"L": "ignavarr",   # Dragon for Voice OR lexia for Reading
	"M": "numerius",   # Math wizard
	"S": "numerius",   # Science (shares with math)
	"T": "numerius",   # Tech (shares with math)
	"H": "sage",       # History (wisdom)
	"LC": "silentius", # Language/ASL
	"PF": "titan",     # Physical Fitness
	"YM": "sage",      # Yoga/Mindfulness
	"GM": "titan",     # Gross Motor
	"FM": "imaginara", # Fine Motor (creativity)
	"ER": "sage",      # Emotional Regulation
	"SS": "sage",      # Social Skills
	"SC": "sage",      # Self-Care
	"MM": "sage",      # Meditation
	"HS": "titan",     # Household (chores)
	"SA": "titan",     # Safety
	"MR": "numerius",  # Money (math)
	"TM": "sage",      # Time Management
	"VA": "imaginara", # Visual Arts
	"MP": "imaginara", # Music/Performing
	"SHOP": "merchant" # Special shop keeper
}

var buildings: Dictionary = {}  # Building name -> Node reference
var npcs: Dictionary = {}  # Building name -> NPC reference


func _ready() -> void:
	print("[HubWorldManager] Initializing...")
	_find_buildings()
	_setup_building_entrances()
	if show_building_labels:
		_create_building_signs()
	if spawn_npcs:
		_spawn_npcs()

	# Connect to events
	EventBus.building_entered.connect(_on_building_entered)

	emit_signal("world_ready")
	print("[HubWorldManager] Ready with %d buildings" % buildings.size())


func _find_buildings() -> void:
	for child in get_children():
		if child.name.begins_with("Building_"):
			buildings[child.name] = child
			print("[HubWorldManager] Found building: %s" % child.name)


func _create_building_signs() -> void:
	for building_name in buildings:
		var building: Node3D = buildings[building_name]
		var category: String = BUILDING_CATEGORIES.get(building_name, "")
		if category.is_empty():
			continue

		# Get friendly name and color for this category
		var friendly_name: String = CATEGORY_NAMES.get(category, building_name.replace("Building_", ""))
		var sign_color: Color = CATEGORY_COLORS.get(category, Color.WHITE)

		# Create sign
		var sign := BuildingSign.new()
		sign.name = "Sign"
		sign.sign_text = friendly_name
		sign.category_code = category
		sign.text_color = sign_color
		sign.sign_height = 10.0  # Float above buildings

		# Add to building
		building.add_child(sign)
		print("[HubWorldManager] Created sign for %s: %s [%s]" % [building_name, friendly_name, category])


func _setup_building_entrances() -> void:
	for building_name in buildings:
		var building: Node3D = buildings[building_name]
		var category: String = BUILDING_CATEGORIES.get(building_name, "")
		if category.is_empty():
			continue

		# Get NPC from database
		var npc_id: String = CATEGORY_TO_NPC.get(category, "")
		var npc_data: Dictionary = NPCDatabase.get_npc(npc_id)
		var npc_name: String = npc_data.get("name", "Guide") if not npc_data.is_empty() else "Guide"

		# Create entrance area if not exists
		var entrance := BuildingEntrance.new()
		entrance.name = "Entrance"
		entrance.category = category
		entrance.building_name = building_name.replace("Building_", "")
		entrance.npc_name = npc_name
		entrance.interaction_radius = 5.0

		# Position at front of building (facing center)
		var building_pos: Vector3 = building.global_position
		var direction_to_center := -building_pos.normalized()
		entrance.position = Vector3(direction_to_center.x * 5, 0, direction_to_center.z * 5)

		building.add_child(entrance)
		print("[HubWorldManager] %s entrance: %s with NPC %s" % [building_name, category, npc_name])


func _spawn_npcs() -> void:
	if not npc_scene:
		print("[HubWorldManager] No NPC scene set, skipping NPC spawn")
		return

	for building_name in buildings:
		var building: Node3D = buildings[building_name]
		var spawn_point: Marker3D = building.get_node_or_null("NPCSpawn")
		if not spawn_point:
			continue

		var category: String = BUILDING_CATEGORIES.get(building_name, "")
		if category.is_empty():
			continue

		var npc_id: String = CATEGORY_TO_NPC.get(category, "")
		var npc_data: Dictionary = NPCDatabase.get_npc(npc_id)

		var npc: Node3D = npc_scene.instantiate()
		npc.name = "NPC_" + npc_id
		npc.global_position = spawn_point.global_position

		# Set NPC properties from database
		if npc.has_method("setup_from_database"):
			npc.setup_from_database(npc_id)
		else:
			if npc.has_method("set_npc_id"):
				npc.set_npc_id(npc_id)
			if npc.has_method("set_npc_name"):
				npc.set_npc_name(npc_data.get("name", "Guide"))
			if npc.has_method("set_category"):
				npc.set_category(category)
			if npc.has_method("set_color") and npc_data.has("appearance"):
				npc.set_color(npc_data.appearance.get("color", Color.WHITE))

		add_child(npc)
		npcs[building_name] = npc
		print("[HubWorldManager] Spawned %s at %s" % [npc_data.get("name", npc_id), building_name])


func _on_building_entered(category: String, building_name: String) -> void:
	var npc_id: String = CATEGORY_TO_NPC.get(category, "")
	var npc_data: Dictionary = NPCDatabase.get_npc(npc_id)
	var greeting: String = NPCDatabase.get_random_greeting(npc_id)

	print("[HubWorldManager] Player entered %s (category: %s, NPC: %s)" % [building_name, category, npc_id])

	if category == "SHOP":
		EventBus.emit_signal("open_shop")
	else:
		# Show NPC greeting with their personality
		if not npc_data.is_empty():
			EventBus.emit_signal("show_npc_dialogue", npc_data.get("name", "Guide"), greeting)


## Get building by category code
func get_building_by_category(category: String) -> Node3D:
	for building_name in BUILDING_CATEGORIES:
		if BUILDING_CATEGORIES[building_name] == category:
			return buildings.get(building_name)
	return null


## Get all buildings in a ring (academic, physical, emotional, lifeskills, creative)
func get_buildings_in_group(group: String) -> Array[Node3D]:
	var result: Array[Node3D] = []
	for child in get_tree().get_nodes_in_group(group):
		if child is Node3D:
			result.append(child)
	return result
