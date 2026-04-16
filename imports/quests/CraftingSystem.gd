extends Node
## Crafting System - Visual recipe-based crafting with educational elements
## NOTE: This is an autoload singleton - access via CraftingSystem global
## Better than Minecraft: No grid puzzles, just collect materials and craft!

signal recipe_discovered(recipe_id: String)
signal item_crafted(item_id: String, amount: int)
signal crafting_started(recipe_id: String)
signal crafting_completed(recipe_id: String)
signal crafting_failed(recipe_id: String, reason: String)
signal skill_leveled_up(station_type: String, new_level: int)

## Crafting station types
enum StationType {
	WORKBENCH,    # Basic tools, equipment
	FORGE,        # Weapons, armor, metal items
	ALCHEMY,      # Potions, elixirs, magical items
	KITCHEN,      # Food, drinks, buffs
	TAILORING,    # Clothing, bags, cosmetics
	ENCHANTING    # Upgrades, magical enhancements
}

## Crafting difficulty levels
enum Difficulty { EASY, MEDIUM, HARD, MASTER }

## All recipes in the game
var recipes: Dictionary = {}
## Discovered recipes (unlocked for player)
var discovered_recipes: Array[String] = []
## Crafting skill levels per station
var skill_levels: Dictionary = {}
## Currently active crafting
var active_crafting: Dictionary = {}

## Educational category mappings
const STATION_CATEGORIES := {
	StationType.WORKBENCH: "T",   # Technology
	StationType.FORGE: "S",       # Science (metallurgy)
	StationType.ALCHEMY: "S",     # Science (chemistry)
	StationType.KITCHEN: "HS",    # Household Skills
	StationType.TAILORING: "FM",  # Fine Motor
	StationType.ENCHANTING: "M"   # Math (magical formulas)
}


func _ready() -> void:
	_init_skill_levels()
	_load_recipes()


func _init_skill_levels() -> void:
	for station in StationType.values():
		skill_levels[station] = 1


func _load_recipes() -> void:
	# =====================
	# SLINGSHOT RECIPES
	# =====================
	recipes["slingshot_basic"] = {
		"id": "slingshot_basic",
		"name": "Basic Slingshot",
		"description": "A simple Y-shaped slingshot. Perfect for beginners!",
		"station": StationType.WORKBENCH,
		"difficulty": Difficulty.EASY,
		"materials": {
			"wood_branch": 1,
			"rubber_band": 1,
			"leather_strip": 1
		},
		"result": "weapon_slingshot",
		"result_amount": 1,
		"craft_time": 2.0,
		"xp_reward": 15,
		"unlock_level": 1,
		"educational_tip": "The Y-shape helps hold the rubber band!",
		"category_quest": "T001"  # Technology beginner quest
	}

	recipes["slingshot_improved"] = {
		"id": "slingshot_improved",
		"name": "Improved Slingshot",
		"description": "Stronger rubber for more power!",
		"station": StationType.WORKBENCH,
		"difficulty": Difficulty.MEDIUM,
		"materials": {
			"wood_branch": 2,
			"elastic_cord": 1,
			"leather_strip": 2,
			"metal_ring": 1
		},
		"result": "weapon_slingshot_improved",
		"result_amount": 1,
		"craft_time": 4.0,
		"xp_reward": 30,
		"unlock_level": 5,
		"requires_recipe": "slingshot_basic",
		"educational_tip": "Elastic materials store energy when stretched!",
		"category_quest": "S050"  # Science - elasticity
	}

	# =====================
	# BOW RECIPES
	# =====================
	recipes["bow_basic"] = {
		"id": "bow_basic",
		"name": "Wooden Bow",
		"description": "A simple hunting bow. Requires arrows!",
		"station": StationType.WORKBENCH,
		"difficulty": Difficulty.MEDIUM,
		"materials": {
			"wood_flexible": 1,
			"string_fiber": 2,
			"leather_strip": 1
		},
		"result": "weapon_bow",
		"result_amount": 1,
		"craft_time": 5.0,
		"xp_reward": 40,
		"unlock_level": 10,
		"educational_tip": "The curve of the bow stores energy like a spring!",
		"category_quest": "S100"  # Science - potential energy
	}

	recipes["arrows_basic"] = {
		"id": "arrows_basic",
		"name": "Wooden Arrows",
		"description": "Basic arrows for your bow. Craft 10 at a time!",
		"station": StationType.WORKBENCH,
		"difficulty": Difficulty.EASY,
		"materials": {
			"wood_straight": 2,
			"feather": 3,
			"stone_sharp": 1
		},
		"result": "ammo_arrow",
		"result_amount": 10,
		"craft_time": 3.0,
		"xp_reward": 20,
		"unlock_level": 10,
		"educational_tip": "Feathers help arrows fly straight through the air!",
		"category_quest": "S105"  # Science - aerodynamics
	}

	# =====================
	# SHIELD RECIPES (Physical category)
	# =====================
	recipes["shield_wooden"] = {
		"id": "shield_wooden",
		"name": "Wooden Shield",
		"description": "A sturdy wooden shield for blocking!",
		"station": StationType.WORKBENCH,
		"difficulty": Difficulty.EASY,
		"materials": {
			"wood_plank": 3,
			"leather_strip": 2,
			"metal_nail": 4
		},
		"result": "shield_wooden",
		"result_amount": 1,
		"craft_time": 4.0,
		"xp_reward": 25,
		"unlock_level": 5,
		"educational_tip": "Shields spread out the force of impacts!",
		"category_quest": "PF100"  # Physical - blocking
	}

	recipes["shield_metal"] = {
		"id": "shield_metal",
		"name": "Iron Shield",
		"description": "A heavy metal shield. Strong but slow!",
		"station": StationType.FORGE,
		"difficulty": Difficulty.HARD,
		"materials": {
			"iron_ingot": 4,
			"leather_thick": 2,
			"metal_rivets": 6
		},
		"result": "shield_iron",
		"result_amount": 1,
		"craft_time": 8.0,
		"xp_reward": 60,
		"unlock_level": 20,
		"requires_recipe": "shield_wooden",
		"educational_tip": "Iron is strong but heavy - trade-offs matter!",
		"category_quest": "PF200"  # Physical - strength
	}

	# =====================
	# ALCHEMY RECIPES
	# =====================
	recipes["potion_health"] = {
		"id": "potion_health",
		"name": "Health Potion",
		"description": "Restores health when consumed.",
		"station": StationType.ALCHEMY,
		"difficulty": Difficulty.EASY,
		"materials": {
			"herb_healing": 2,
			"water_pure": 1,
			"bottle_empty": 1
		},
		"result": "potion_health_small",
		"result_amount": 1,
		"craft_time": 3.0,
		"xp_reward": 20,
		"unlock_level": 3,
		"educational_tip": "Mixing ingredients creates something new!",
		"category_quest": "S200"  # Science - chemistry
	}

	recipes["potion_speed"] = {
		"id": "potion_speed",
		"name": "Speed Potion",
		"description": "Makes you run faster for a short time!",
		"station": StationType.ALCHEMY,
		"difficulty": Difficulty.MEDIUM,
		"materials": {
			"herb_swift": 2,
			"sugar_crystal": 1,
			"water_pure": 1,
			"bottle_empty": 1
		},
		"result": "potion_speed",
		"result_amount": 1,
		"craft_time": 4.0,
		"xp_reward": 30,
		"unlock_level": 8,
		"educational_tip": "Some substances give us more energy!",
		"category_quest": "S210"
	}

	# =====================
	# COMPANION ITEMS
	# =====================
	recipes["pet_bed"] = {
		"id": "pet_bed",
		"name": "Cozy Pet Bed",
		"description": "A comfortable bed for your companion!",
		"station": StationType.TAILORING,
		"difficulty": Difficulty.EASY,
		"materials": {
			"cloth_soft": 3,
			"cotton_stuffing": 2,
			"thread_strong": 1
		},
		"result": "furniture_pet_bed",
		"result_amount": 1,
		"craft_time": 3.0,
		"xp_reward": 20,
		"unlock_level": 2,
		"educational_tip": "Pets need comfy places to rest too!",
		"category_quest": "SS100"  # Social Skills - caring for others
	}

	recipes["pet_food_bowl"] = {
		"id": "pet_food_bowl",
		"name": "Pet Food Bowl",
		"description": "A bowl to feed your companion.",
		"station": StationType.WORKBENCH,
		"difficulty": Difficulty.EASY,
		"materials": {
			"clay": 2,
			"paint": 1
		},
		"result": "furniture_pet_bowl",
		"result_amount": 1,
		"craft_time": 2.0,
		"xp_reward": 15,
		"unlock_level": 2,
		"educational_tip": "Taking care of pets is a big responsibility!",
		"category_quest": "SS105"
	}


## Check if player can craft a recipe
func can_craft(recipe_id: String, inventory: Dictionary) -> Dictionary:
	if not recipes.has(recipe_id):
		return {"can_craft": false, "reason": "Recipe not found"}

	var recipe: Dictionary = recipes[recipe_id]

	# Check if discovered
	if not discovered_recipes.has(recipe_id):
		return {"can_craft": false, "reason": "Recipe not discovered"}

	# Check level requirement
	var player_level: int = GameManager.get_level()
	if player_level < recipe.unlock_level:
		return {"can_craft": false, "reason": "Level %d required" % recipe.unlock_level}

	# Check prerequisite recipe
	if recipe.has("requires_recipe"):
		if not discovered_recipes.has(recipe.requires_recipe):
			return {"can_craft": false, "reason": "Learn %s first" % recipes[recipe.requires_recipe].name}

	# Check materials
	var missing := []
	for material_id in recipe.materials.keys():
		var required: int = recipe.materials[material_id]
		var have: int = inventory.get(material_id, 0)
		if have < required:
			missing.append("%s (%d/%d)" % [material_id, have, required])

	if missing.size() > 0:
		return {"can_craft": false, "reason": "Missing: " + ", ".join(missing), "missing": missing}

	return {"can_craft": true, "reason": "Ready to craft!"}


## Start crafting an item
func start_crafting(recipe_id: String, inventory: Dictionary) -> bool:
	var check := can_craft(recipe_id, inventory)
	if not check.can_craft:
		emit_signal("crafting_failed", recipe_id, check.reason)
		return false

	var recipe: Dictionary = recipes[recipe_id]

	# Consume materials
	for material_id in recipe.materials.keys():
		var amount: int = recipe.materials[material_id]
		EventBus.emit_signal("remove_from_inventory", material_id, amount)

	# Start crafting timer
	active_crafting[recipe_id] = {
		"start_time": Time.get_ticks_msec(),
		"duration": recipe.craft_time * 1000
	}

	emit_signal("crafting_started", recipe_id)

	# Wait for completion
	await get_tree().create_timer(recipe.craft_time).timeout

	_complete_crafting(recipe_id)
	return true


func _complete_crafting(recipe_id: String) -> void:
	if not active_crafting.has(recipe_id):
		return

	active_crafting.erase(recipe_id)

	var recipe: Dictionary = recipes[recipe_id]

	# Add result to inventory
	EventBus.emit_signal("add_to_inventory", recipe.result, recipe.result_amount)

	# Award XP
	EventBus.emit_signal("xp_gained", recipe.xp_reward, "crafting")

	# Level up crafting skill
	_add_crafting_xp(recipe.station, recipe.xp_reward)

	# Trigger educational quest progress if applicable
	if recipe.has("category_quest"):
		EventBus.emit_signal("quest_progress", recipe.category_quest, 1)

	emit_signal("item_crafted", recipe.result, recipe.result_amount)
	emit_signal("crafting_completed", recipe_id)


func _add_crafting_xp(station: StationType, xp: int) -> void:
	var current_level: int = skill_levels.get(station, 1)
	var xp_needed := current_level * 100  # Simple scaling

	# This would need a proper XP tracking system
	# For now, level up every 5 crafts
	# TODO: Implement proper crafting XP system


## Discover a new recipe
func discover_recipe(recipe_id: String) -> void:
	if discovered_recipes.has(recipe_id):
		return

	if not recipes.has(recipe_id):
		return

	discovered_recipes.append(recipe_id)
	emit_signal("recipe_discovered", recipe_id)

	# Notify player
	var recipe: Dictionary = recipes[recipe_id]
	EventBus.emit_signal("notification", "New Recipe: %s" % recipe.name, "discovery")


## Get all recipes for a station
func get_recipes_for_station(station: StationType) -> Array:
	var station_recipes := []
	for recipe_id in recipes.keys():
		if recipes[recipe_id].station == station:
			station_recipes.append(recipes[recipe_id])
	return station_recipes


## Get discovered recipes for a station
func get_discovered_recipes_for_station(station: StationType) -> Array:
	var station_recipes := []
	for recipe_id in discovered_recipes:
		if recipes.has(recipe_id) and recipes[recipe_id].station == station:
			station_recipes.append(recipes[recipe_id])
	return station_recipes


## Get recipe by ID
func get_recipe(recipe_id: String) -> Dictionary:
	return recipes.get(recipe_id, {})


## Get crafting progress (0.0 to 1.0)
func get_crafting_progress(recipe_id: String) -> float:
	if not active_crafting.has(recipe_id):
		return 0.0

	var data: Dictionary = active_crafting[recipe_id]
	var elapsed: int = Time.get_ticks_msec() - int(data.start_time)
	return clamp(float(elapsed) / float(data.duration), 0.0, 1.0)


## Save/Load
func get_save_data() -> Dictionary:
	return {
		"discovered_recipes": discovered_recipes,
		"skill_levels": skill_levels
	}


func load_save_data(data: Dictionary) -> void:
	if data.has("discovered_recipes"):
		discovered_recipes = data.discovered_recipes
	if data.has("skill_levels"):
		skill_levels = data.skill_levels


## Auto-discover starter recipes
func discover_starter_recipes() -> void:
	var starters := ["slingshot_basic", "potion_health", "pet_bed", "pet_food_bowl", "shield_wooden"]
	for recipe_id in starters:
		if recipes.has(recipe_id):
			discover_recipe(recipe_id)
