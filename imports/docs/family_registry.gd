extends Node
class_name FamilyRegistry

## Family Registry - Defines NPC family relationships using shader presets
## Same base model + different shader = instant family members!
##
## Use with character_tint.gdshader and character_presets.gd

# =============================================================================
# FAMILY DEFINITIONS
# Each family shares a base model but uses different shader presets
# =============================================================================

const FAMILIES = {
	# =========================================================================
	# WISDOM OWL FAMILY (Academic/Literacy NPCs)
	# Base: professor_wisdom_owl.glb
	# =========================================================================
	"wisdom_owls": {
		"base_model": "res://assets/models/characters/npcs/professor_wisdom_owl.glb",
		"description": "The scholarly owl family who guides Ezra through academic quests",
		"members": {
			"professor_wisdom": {
				"name": "Professor Wisdom",
				"role": "patriarch",
				"tint_preset": "wizard_arcane",
				"aura_preset": null,
				"personality": "Wise, patient, loves teaching",
				"quests": ["L", "M", "S", "T"],  # Literacy, Math, Science, Tech
				"unlocked_by_default": true
			},
			"grandma_hoots": {
				"name": "Grandma Hoots",
				"role": "elder",
				"tint_preset": "celestial_dragon",
				"aura_preset": "holy_aura",
				"personality": "Ancient wisdom, gentle encouragement",
				"quests": ["H", "LC"],  # History, Language
				"unlocked_by_default": false,
				"unlock_quest": "L020"
			},
			"uncle_screech": {
				"name": "Uncle Screech",
				"role": "uncle",
				"tint_preset": "shadow_dragon",
				"aura_preset": "shadow_aura",
				"personality": "Mysterious, teaches about shadows and secrets",
				"quests": ["S"],  # Science (night sky, mysteries)
				"unlocked_by_default": false,
				"unlock_quest": "S015"
			},
			"cousin_pip": {
				"name": "Cousin Pip",
				"role": "cousin",
				"tint_preset": "nature_dragon",
				"aura_preset": "nature_aura",
				"personality": "Energetic, loves nature exploration",
				"quests": ["S", "PF"],  # Science, Physical Fitness
				"unlocked_by_default": false,
				"unlock_quest": "S010"
			},
			"baby_owlet": {
				"name": "Baby Owlet",
				"role": "child",
				"tint_preset": "blessed",
				"aura_preset": null,
				"personality": "Curious, learns alongside Ezra",
				"quests": ["L", "M"],  # Learns with Ezra
				"unlocked_by_default": false,
				"unlock_quest": "L050"
			}
		}
	},

	# =========================================================================
	# DRAGON CLAN (Physical/Emotional NPCs)
	# Base: baby_dragon_ghibli.glb or dragon.glb
	# =========================================================================
	"dragon_clan": {
		"base_model": "res://assets/models/characters/baby_dragons/baby_dragon_ghibli.glb",
		"alt_model": "res://assets/models/characters/dragon.glb",
		"description": "The elemental dragon family who train Ezra in strength and emotions",
		"members": {
			"ignavarr": {
				"name": "Ignavarr the Flame",
				"role": "patriarch",
				"tint_preset": "fire_dragon",
				"aura_preset": "fire_aura",
				"personality": "Fierce but caring, teaches courage",
				"quests": ["PF", "ER"],  # Physical Fitness, Emotional Regulation
				"unlocked_by_default": true
			},
			"crystal_wing": {
				"name": "Crystal Wing",
				"role": "mother",
				"tint_preset": "crystal_dragon",
				"aura_preset": "holy_aura",
				"personality": "Gentle, teaches patience and clarity",
				"quests": ["MM", "YM"],  # Meditation, Yoga
				"unlocked_by_default": false,
				"unlock_quest": "MM010"
			},
			"tempest": {
				"name": "Tempest",
				"role": "brother",
				"tint_preset": "storm_dragon",
				"aura_preset": "storm_aura",
				"personality": "Wild, teaches energy management",
				"quests": ["PF", "GM"],  # Physical, Gross Motor
				"unlocked_by_default": false,
				"unlock_quest": "PF015"
			},
			"shade": {
				"name": "Shade",
				"role": "sister",
				"tint_preset": "shadow_dragon",
				"aura_preset": "shadow_aura",
				"personality": "Quiet, teaches calmness in dark times",
				"quests": ["ER", "MM"],  # Emotional, Meditation
				"unlocked_by_default": false,
				"unlock_quest": "ER020"
			},
			"frost_bite": {
				"name": "Frost Bite",
				"role": "cousin",
				"tint_preset": "ice_dragon",
				"aura_preset": "ice_aura",
				"personality": "Cool-headed, teaches self-control",
				"quests": ["ER", "SC"],  # Emotional, Self-Care
				"unlocked_by_default": false,
				"unlock_quest": "ER015"
			},
			"ember": {
				"name": "Ember",
				"role": "baby",
				"tint_preset": "gold_dragon",
				"aura_preset": null,
				"personality": "Playful, Ezra's companion who grows with him",
				"quests": ["SS"],  # Social Skills - companion
				"unlocked_by_default": true
			},
			"void_walker": {
				"name": "Void Walker",
				"role": "ancient",
				"tint_preset": "void_dragon",
				"aura_preset": "void_aura",
				"personality": "Mysterious elder, appears in special quests",
				"quests": ["BOSS"],
				"unlocked_by_default": false,
				"unlock_quest": "BOSS001"
			}
		}
	},

	# =========================================================================
	# CHAMPION SQUAD (Life Skills/Household NPCs)
	# Base: meshy_character.glb or steampunk_adventurer.glb
	# =========================================================================
	"champion_squad": {
		"base_model": "res://assets/models/generated/npcs/meshy_character.glb",
		"alt_model": "res://assets/models/generated/player_styles/steampunk_adventurer.glb",
		"description": "The helper heroes who teach Ezra life skills",
		"members": {
			"titan": {
				"name": "Titan the Champion",
				"role": "leader",
				"tint_preset": "warrior_battle",
				"aura_preset": null,
				"personality": "Strong, teaches discipline and chores",
				"quests": ["HS", "TM"],  # Household, Time Management
				"unlocked_by_default": true
			},
			"coach_dash": {
				"name": "Coach Dash",
				"role": "trainer",
				"tint_preset": "enraged",
				"aura_preset": "fire_aura",
				"personality": "Energetic, speed challenges",
				"quests": ["PF", "GM"],
				"unlocked_by_default": false,
				"unlock_quest": "PF020"
			},
			"medic_heart": {
				"name": "Medic Heart",
				"role": "healer",
				"tint_preset": "healer_holy",
				"aura_preset": "holy_aura",
				"personality": "Caring, teaches health and safety",
				"quests": ["SC", "SA"],  # Self-Care, Safety
				"unlocked_by_default": false,
				"unlock_quest": "SC010"
			},
			"gadget": {
				"name": "Gadget",
				"role": "inventor",
				"tint_preset": "crystal_dragon",
				"aura_preset": "storm_aura",
				"personality": "Creative, teaches technology",
				"quests": ["T", "FM"],  # Tech, Fine Motor
				"unlocked_by_default": false,
				"unlock_quest": "T015"
			}
		}
	},

	# =========================================================================
	# CREATIVE SPIRITS (Arts/Music NPCs)
	# Base: Can use any humanoid model with creative presets
	# =========================================================================
	"creative_spirits": {
		"base_model": "res://assets/models/generated/player_styles/steampunk_adventurer.glb",
		"description": "Artistic spirits who inspire creativity",
		"members": {
			"aurora": {
				"name": "Aurora the Artist",
				"role": "painter",
				"tint_preset": "celestial_dragon",
				"aura_preset": "holy_aura",
				"personality": "Colorful, teaches visual arts",
				"quests": ["VA"],
				"unlocked_by_default": true
			},
			"melody": {
				"name": "Melody",
				"role": "musician",
				"tint_preset": "crystal_dragon",
				"aura_preset": "storm_aura",
				"personality": "Musical, teaches rhythm and song",
				"quests": ["MP"],
				"unlocked_by_default": false,
				"unlock_quest": "MP010"
			},
			"inkwell": {
				"name": "Inkwell",
				"role": "writer",
				"tint_preset": "shadow_dragon",
				"aura_preset": null,
				"personality": "Imaginative, teaches storytelling",
				"quests": ["LC", "VA"],
				"unlocked_by_default": false,
				"unlock_quest": "LC015"
			}
		}
	}
}

# =============================================================================
# COMPANION QUESTS - Quests that require family members
# =============================================================================

const FAMILY_QUESTS = {
	"dragon_reunion": {
		"id": "FAMILY001",
		"name": "Reunite the Dragon Clan",
		"description": "Help Ignavarr find his lost siblings scattered across the realm",
		"family": "dragon_clan",
		"required_members": ["ignavarr", "tempest", "shade", "frost_bite"],
		"xp": 100,
		"gold": 50,
		"category": "SS",
		"unlocks": ["crystal_wing"]
	},
	"owl_wisdom_council": {
		"id": "FAMILY002",
		"name": "The Wisdom Council",
		"description": "Professor Wisdom calls a family meeting to solve a great puzzle",
		"family": "wisdom_owls",
		"required_members": ["professor_wisdom", "grandma_hoots", "uncle_screech"],
		"xp": 80,
		"gold": 40,
		"category": "L",
		"unlocks": ["baby_owlet"]
	},
	"champion_training_day": {
		"id": "FAMILY003",
		"name": "Champion Training Day",
		"description": "Train with the full Champion Squad to become stronger",
		"family": "champion_squad",
		"required_members": ["titan", "coach_dash", "medic_heart"],
		"xp": 75,
		"gold": 35,
		"category": "PF",
		"unlocks": ["gadget"]
	},
	"dragon_family_race": {
		"id": "PF010",
		"name": "Dragon Family Dash",
		"description": "Race with your dragon family! Lead 3 dragon siblings to victory.",
		"family": "dragon_clan",
		"required_members": ["ignavarr", "ember"],
		"optional_members": ["tempest", "frost_bite"],
		"xp": 25,
		"gold": 15,
		"category": "PF"
	}
}

# =============================================================================
# HELPER FUNCTIONS
# =============================================================================

## Get all families
static func get_all_families() -> Array:
	return FAMILIES.keys()

## Get family data
static func get_family(family_id: String) -> Dictionary:
	return FAMILIES.get(family_id, {})

## Get all members of a family
static func get_family_members(family_id: String) -> Dictionary:
	var family = FAMILIES.get(family_id, {})
	return family.get("members", {})

## Get specific member data
static func get_member(family_id: String, member_id: String) -> Dictionary:
	var family = FAMILIES.get(family_id, {})
	var members = family.get("members", {})
	return members.get(member_id, {})

## Get all unlocked members for a family (based on save data)
static func get_unlocked_members(family_id: String, save_data: Dictionary) -> Array:
	var members = get_family_members(family_id)
	var unlocked = []
	for member_id in members:
		var member = members[member_id]
		if member.get("unlocked_by_default", false):
			unlocked.append(member_id)
		elif save_data.get("unlocked_npcs", []).has(member_id):
			unlocked.append(member_id)
	return unlocked

## Get family quest data
static func get_family_quest(quest_id: String) -> Dictionary:
	return FAMILY_QUESTS.get(quest_id, {})

## Get all family quests
static func get_all_family_quests() -> Array:
	return FAMILY_QUESTS.keys()

## Check if player can start a family quest
static func can_start_family_quest(quest_id: String, unlocked_npcs: Array) -> bool:
	var quest = FAMILY_QUESTS.get(quest_id, {})
	if quest.is_empty():
		return false

	var required = quest.get("required_members", [])
	for member in required:
		if not unlocked_npcs.has(member):
			return false
	return true

## Get total NPC count across all families
static func get_total_npc_count() -> int:
	var count = 0
	for family_id in FAMILIES:
		count += FAMILIES[family_id].get("members", {}).size()
	return count
