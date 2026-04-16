extends Node
class_name ShieldDatabase
## Shield Database - All shields in the game
## Tied to Physical Fitness (PF) category progression

const SHIELDS := {
	# ====== TIER 1: WOODEN (PF001-099) ======
	# Basic shields for learning to block

	"shield_training": {
		"id": "shield_training",
		"name": "Training Shield",
		"description": "A light practice shield. Great for learning!",
		"tier": Shield.ShieldTier.WOODEN,
		"unlock_level": 1,
		"block_percentage": 0.3,
		"max_durability": 50.0,
		"durability_cost": 3.0,
		"stamina_cost_raise": 3.0,
		"stamina_cost_hold": 5.0,
		"stamina_cost_block": 8.0,
		"movement_penalty": 0.1,
		"can_parry": false,
		"craft_recipe": null,  # Given at start
		"pf_category": "PF001",  # Basic blocking
		"scene_path": "res://scenes/equipment/shield_training.tscn"
	},

	"shield_wooden_round": {
		"id": "shield_wooden_round",
		"name": "Wooden Round Shield",
		"description": "A sturdy round shield made of oak.",
		"tier": Shield.ShieldTier.WOODEN,
		"unlock_level": 3,
		"block_percentage": 0.4,
		"max_durability": 80.0,
		"durability_cost": 4.0,
		"stamina_cost_raise": 4.0,
		"stamina_cost_hold": 7.0,
		"stamina_cost_block": 10.0,
		"movement_penalty": 0.15,
		"can_parry": false,
		"craft_recipe": "shield_wooden",
		"pf_category": "PF050",
		"scene_path": "res://scenes/equipment/shield_wooden_round.tscn"
	},

	"shield_buckler": {
		"id": "shield_buckler",
		"name": "Leather Buckler",
		"description": "A small, fast shield for quick blocks.",
		"tier": Shield.ShieldTier.WOODEN,
		"unlock_level": 5,
		"block_percentage": 0.35,
		"max_durability": 60.0,
		"durability_cost": 2.0,
		"stamina_cost_raise": 2.0,
		"stamina_cost_hold": 4.0,
		"stamina_cost_block": 6.0,
		"movement_penalty": 0.05,  # Very light!
		"can_parry": false,
		"craft_recipe": "shield_buckler",
		"pf_category": "PF075",
		"scene_path": "res://scenes/equipment/shield_buckler.tscn"
	},

	# ====== TIER 2: IRON (PF100-199) ======
	# Stronger shields, more stamina management

	"shield_iron_round": {
		"id": "shield_iron_round",
		"name": "Iron Round Shield",
		"description": "A heavy iron shield. Strong but tiring!",
		"tier": Shield.ShieldTier.IRON,
		"unlock_level": 10,
		"block_percentage": 0.55,
		"max_durability": 150.0,
		"durability_cost": 5.0,
		"stamina_cost_raise": 6.0,
		"stamina_cost_hold": 12.0,
		"stamina_cost_block": 15.0,
		"movement_penalty": 0.25,
		"can_parry": false,
		"craft_recipe": "shield_metal",
		"pf_category": "PF100",  # Strength training
		"scene_path": "res://scenes/equipment/shield_iron_round.tscn"
	},

	"shield_kite": {
		"id": "shield_kite",
		"name": "Iron Kite Shield",
		"description": "A tall shield that protects your legs too!",
		"tier": Shield.ShieldTier.IRON,
		"unlock_level": 15,
		"block_percentage": 0.6,
		"max_durability": 180.0,
		"durability_cost": 6.0,
		"stamina_cost_raise": 8.0,
		"stamina_cost_hold": 15.0,
		"stamina_cost_block": 18.0,
		"movement_penalty": 0.3,
		"can_parry": false,
		"craft_recipe": "shield_kite",
		"pf_category": "PF150",
		"scene_path": "res://scenes/equipment/shield_kite.tscn"
	},

	# ====== TIER 3: STEEL (PF200-299) ======
	# Can parry! Teaches timing and reflexes

	"shield_steel_round": {
		"id": "shield_steel_round",
		"name": "Steel Round Shield",
		"description": "A polished steel shield. Perfect for parrying!",
		"tier": Shield.ShieldTier.STEEL,
		"unlock_level": 20,
		"block_percentage": 0.65,
		"max_durability": 200.0,
		"durability_cost": 4.0,
		"stamina_cost_raise": 5.0,
		"stamina_cost_hold": 10.0,
		"stamina_cost_block": 12.0,
		"movement_penalty": 0.2,
		"can_parry": true,
		"parry_window": 0.25,
		"parry_stun": 1.0,
		"craft_recipe": "shield_steel",
		"pf_category": "PF200",  # Reflexes
		"scene_path": "res://scenes/equipment/shield_steel_round.tscn"
	},

	"shield_tower": {
		"id": "shield_tower",
		"name": "Steel Tower Shield",
		"description": "A massive shield. Ultimate defense!",
		"tier": Shield.ShieldTier.STEEL,
		"unlock_level": 25,
		"block_percentage": 0.8,
		"max_durability": 300.0,
		"durability_cost": 8.0,
		"stamina_cost_raise": 12.0,
		"stamina_cost_hold": 20.0,
		"stamina_cost_block": 25.0,
		"movement_penalty": 0.45,  # Very heavy!
		"can_parry": true,
		"parry_window": 0.15,  # Harder to parry with
		"parry_stun": 1.5,
		"craft_recipe": "shield_tower",
		"pf_category": "PF250",
		"scene_path": "res://scenes/equipment/shield_tower.tscn"
	},

	# ====== TIER 4: LEGENDARY (PF300+) ======
	# Special abilities, perfect for masters

	"shield_dragon": {
		"id": "shield_dragon",
		"name": "Dragon Scale Shield",
		"description": "Made from dragon scales! Reflects fire!",
		"tier": Shield.ShieldTier.LEGENDARY,
		"unlock_level": 35,
		"block_percentage": 0.75,
		"max_durability": 250.0,
		"durability_cost": 3.0,
		"stamina_cost_raise": 5.0,
		"stamina_cost_hold": 8.0,
		"stamina_cost_block": 10.0,
		"movement_penalty": 0.15,
		"can_parry": true,
		"parry_window": 0.3,
		"parry_stun": 1.5,
		"special_ability": "fire_reflect",  # Reflects fire attacks
		"craft_recipe": "shield_dragon",
		"pf_category": "PF300",
		"scene_path": "res://scenes/equipment/shield_dragon.tscn"
	},

	"shield_mirror": {
		"id": "shield_mirror",
		"name": "Mirror Shield",
		"description": "A magical mirror shield that reflects projectiles!",
		"tier": Shield.ShieldTier.LEGENDARY,
		"unlock_level": 40,
		"block_percentage": 0.7,
		"max_durability": 200.0,
		"durability_cost": 2.0,
		"stamina_cost_raise": 6.0,
		"stamina_cost_hold": 10.0,
		"stamina_cost_block": 12.0,
		"movement_penalty": 0.2,
		"can_parry": true,
		"parry_window": 0.35,
		"parry_stun": 2.0,
		"special_ability": "reflect_projectile",
		"craft_recipe": "shield_mirror",
		"pf_category": "PF350",
		"scene_path": "res://scenes/equipment/shield_mirror.tscn"
	},

	"shield_guardian": {
		"id": "shield_guardian",
		"name": "Guardian's Aegis",
		"description": "The ultimate shield! Creates a protective barrier!",
		"tier": Shield.ShieldTier.LEGENDARY,
		"unlock_level": 50,
		"block_percentage": 0.9,
		"max_durability": 500.0,
		"durability_cost": 5.0,
		"stamina_cost_raise": 10.0,
		"stamina_cost_hold": 15.0,
		"stamina_cost_block": 20.0,
		"movement_penalty": 0.25,
		"can_parry": true,
		"parry_window": 0.4,  # Very generous
		"parry_stun": 2.5,
		"special_ability": "barrier",  # Creates dome shield
		"craft_recipe": "shield_guardian",
		"pf_category": "PF400",
		"scene_path": "res://scenes/equipment/shield_guardian.tscn"
	}
}

## Get shield by ID
static func get_shield(shield_id: String) -> Dictionary:
	return SHIELDS.get(shield_id, {})


## Get all shields of a tier
static func get_shields_by_tier(tier: Shield.ShieldTier) -> Array:
	var result: Array = []
	for shield_id in SHIELDS.keys():
		if SHIELDS[shield_id].tier == tier:
			result.append(SHIELDS[shield_id])
	return result


## Get shields unlocked at or below a level
static func get_available_shields(player_level: int) -> Array:
	var result: Array = []
	for shield_id in SHIELDS.keys():
		if SHIELDS[shield_id].unlock_level <= player_level:
			result.append(SHIELDS[shield_id])
	return result


## Get shield that teaches a specific PF category
static func get_shield_for_category(category: String) -> Dictionary:
	for shield_id in SHIELDS.keys():
		if SHIELDS[shield_id].pf_category == category:
			return SHIELDS[shield_id]
	return {}


## Get shields that can parry
static func get_parry_shields() -> Array:
	var result: Array = []
	for shield_id in SHIELDS.keys():
		if SHIELDS[shield_id].can_parry:
			result.append(SHIELDS[shield_id])
	return result


## Get shields with special abilities
static func get_legendary_shields() -> Array:
	return get_shields_by_tier(Shield.ShieldTier.LEGENDARY)


## Physical Fitness category mapping
## Each shield tier teaches different PF skills
static func get_pf_skills_for_tier(tier: Shield.ShieldTier) -> Dictionary:
	match tier:
		Shield.ShieldTier.WOODEN:
			return {
				"skills": ["basic_blocking", "shield_stance", "stamina_awareness"],
				"description": "Learn the basics of defense and timing."
			}
		Shield.ShieldTier.IRON:
			return {
				"skills": ["heavy_blocking", "endurance", "strength_training"],
				"description": "Build strength to handle heavier shields."
			}
		Shield.ShieldTier.STEEL:
			return {
				"skills": ["parrying", "reflexes", "counter_attack"],
				"description": "Master timing to parry and counter!"
			}
		Shield.ShieldTier.LEGENDARY:
			return {
				"skills": ["perfect_defense", "special_techniques", "mastery"],
				"description": "Unlock legendary abilities and perfect your defense."
			}
	return {}
