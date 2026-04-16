extends Node
class_name BuildingDatabase
## Building Database - Registry of all building types and their scenes
## Used by TownManager for building placement and loading

## Building scene paths by type
const BUILDING_SCENES: Dictionary = {
	# Residential
	"house_small": "res://scenes/buildings/house_small.tscn",
	"house_medium": "res://scenes/buildings/house_medium.tscn",
	"house_large": "res://scenes/buildings/house_large.tscn",

	# Shops
	"shop_general": "res://scenes/buildings/shop_general.tscn",
	"shop_blacksmith": "res://scenes/buildings/shop_blacksmith.tscn",
	"shop_potion": "res://scenes/buildings/shop_potion.tscn",

	# Crafting
	"forge": "res://scenes/buildings/forge.tscn",
	"alchemy_lab": "res://scenes/buildings/alchemy_lab.tscn",

	# Decorations
	"fountain": "res://scenes/buildings/fountain.tscn",
	"statue": "res://scenes/buildings/statue.tscn",
	"garden": "res://scenes/buildings/garden.tscn",

	# Utility
	"storage": "res://scenes/buildings/storage.tscn",
	"well": "res://scenes/buildings/well.tscn",

	# Special
	"quest_hall": "res://scenes/buildings/quest_hall.tscn",
	"library": "res://scenes/buildings/library.tscn",
}

## Get building scene by type
static func get_building_scene(building_type: String) -> PackedScene:
	var path: String = BUILDING_SCENES.get(building_type, "")
	if path.is_empty():
		push_warning("[BuildingDatabase] Unknown building type: %s" % building_type)
		return null

	if not ResourceLoader.exists(path):
		push_warning("[BuildingDatabase] Scene not found: %s" % path)
		return null

	return load(path) as PackedScene


## Get all available building types
static func get_all_types() -> Array[String]:
	var types: Array[String] = []
	for key in BUILDING_SCENES.keys():
		types.append(key)
	return types


## Check if building type exists
static func has_building(building_type: String) -> bool:
	return BUILDING_SCENES.has(building_type)
