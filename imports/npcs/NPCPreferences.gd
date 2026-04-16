extends Node
class_name NPCPreferences
## NPC Preferences - Each NPC has unique requirements for their home placement
## Satisfying preferences increases happiness = bonuses for player

## Preference types
const PREF_NEAR_WATER := "near_water"
const PREF_FACING_SUNRISE := "facing_sunrise"
const PREF_FACING_SUNSET := "facing_sunset"
const PREF_NEAR_BUILDING := "near_building"
const PREF_AWAY_FROM_BUILDING := "away_from_building"
const PREF_ELEVATED := "elevated"
const PREF_NEAR_TREES := "near_trees"
const PREF_NEAR_FLOWERS := "near_flowers"
const PREF_QUIET := "quiet"  # Away from busy areas
const PREF_CENTRAL := "central"  # Near town center

## All NPC preferences
## Each preference has: type, description, is_required, happiness_bonus
const NPC_PREFERENCES := {
	# ====== 20 Specialists ======

	# Literacy - Lexia the Fairy
	"lexia": [
		{
			"type": PREF_NEAR_FLOWERS,
			"description": "Wants to live near beautiful flowers",
			"is_required": false,
			"happiness_bonus": 15,
			"distance": 10.0
		},
		{
			"type": PREF_FACING_SUNRISE,
			"description": "Bedroom window facing the morning sun",
			"is_required": true,
			"happiness_bonus": 20
		}
	],

	# Math - Numerius the Wizard
	"numerius": [
		{
			"type": PREF_ELEVATED,
			"description": "Prefers a tower on high ground for stargazing",
			"is_required": true,
			"happiness_bonus": 25,
			"min_height": 5.0
		},
		{
			"type": PREF_QUIET,
			"description": "Needs quiet for calculations",
			"is_required": false,
			"happiness_bonus": 10
		}
	],

	# Science - Curiosa the Explorer
	"curiosa": [
		{
			"type": PREF_NEAR_WATER,
			"description": "Loves studying aquatic life by the water",
			"is_required": true,
			"happiness_bonus": 20,
			"distance": 15.0
		},
		{
			"type": PREF_NEAR_TREES,
			"description": "Enjoys the forest for nature research",
			"is_required": false,
			"happiness_bonus": 15,
			"distance": 12.0
		}
	],

	# Technology - Gizmo the Robot
	"gizmo": [
		{
			"type": PREF_NEAR_BUILDING,
			"description": "Wants to be near the workshop",
			"is_required": true,
			"happiness_bonus": 20,
			"building_type": "workshop",
			"distance": 20.0
		},
		{
			"type": PREF_AWAY_FROM_BUILDING,
			"description": "Keep away from water (rust hazard!)",
			"is_required": true,
			"happiness_bonus": 15,
			"building_type": "fountain",
			"distance": 15.0
		}
	],

	# History - Chronus the Timekeeper
	"chronus": [
		{
			"type": PREF_CENTRAL,
			"description": "Wants to be at the heart of town to record history",
			"is_required": true,
			"happiness_bonus": 25
		},
		{
			"type": PREF_FACING_SUNSET,
			"description": "Enjoys watching the sun set on each day",
			"is_required": false,
			"happiness_bonus": 10
		}
	],

	# Language - Melodia the Songbird
	"melodia": [
		{
			"type": PREF_NEAR_TREES,
			"description": "Loves singing with other birds in the trees",
			"is_required": true,
			"happiness_bonus": 20,
			"distance": 8.0
		},
		{
			"type": PREF_ELEVATED,
			"description": "Prefers a high perch to sing from",
			"is_required": false,
			"happiness_bonus": 15,
			"min_height": 3.0
		}
	],

	# Physical Fitness - Titan the Champion
	"titan": [
		{
			"type": PREF_NEAR_BUILDING,
			"description": "Wants to be near the training grounds",
			"is_required": true,
			"happiness_bonus": 20,
			"building_type": "arena",
			"distance": 25.0
		},
		{
			"type": PREF_FACING_SUNRISE,
			"description": "Early morning training with the sun!",
			"is_required": false,
			"happiness_bonus": 15
		}
	],

	# Yoga - Serene the Lotus Spirit
	"serene": [
		{
			"type": PREF_NEAR_WATER,
			"description": "Needs the calming sound of water for meditation",
			"is_required": true,
			"happiness_bonus": 25,
			"distance": 10.0
		},
		{
			"type": PREF_QUIET,
			"description": "Requires peaceful surroundings",
			"is_required": true,
			"happiness_bonus": 20
		}
	],

	# Gross Motor - Bouncer the Kangaroo
	"bouncer": [
		{
			"type": PREF_NEAR_BUILDING,
			"description": "Wants open space near the playground",
			"is_required": true,
			"happiness_bonus": 20,
			"building_type": "playground",
			"distance": 20.0
		}
	],

	# Fine Motor - Nimble the Mouse
	"nimble": [
		{
			"type": PREF_NEAR_BUILDING,
			"description": "Wants to be near the craft workshop",
			"is_required": true,
			"happiness_bonus": 20,
			"building_type": "crafting_station",
			"distance": 15.0
		},
		{
			"type": PREF_QUIET,
			"description": "Needs focus for detailed work",
			"is_required": false,
			"happiness_bonus": 15
		}
	],

	# Emotional Regulation - Sage the Elder
	"sage": [
		{
			"type": PREF_NEAR_TREES,
			"description": "Finds wisdom under the ancient trees",
			"is_required": true,
			"happiness_bonus": 20,
			"distance": 10.0
		},
		{
			"type": PREF_QUIET,
			"description": "Needs peace for deep thinking",
			"is_required": true,
			"happiness_bonus": 20
		}
	],

	# Social Skills - Friendly the Bee
	"friendly": [
		{
			"type": PREF_NEAR_FLOWERS,
			"description": "Loves being near the flower gardens",
			"is_required": true,
			"happiness_bonus": 25,
			"distance": 8.0
		},
		{
			"type": PREF_CENTRAL,
			"description": "Wants to meet everyone in town!",
			"is_required": false,
			"happiness_bonus": 15
		}
	],

	# Self-Care - Tidy the Raccoon
	"tidy": [
		{
			"type": PREF_NEAR_WATER,
			"description": "Needs water nearby for washing",
			"is_required": true,
			"happiness_bonus": 20,
			"distance": 12.0
		},
		{
			"type": PREF_NEAR_BUILDING,
			"description": "Likes being near the bath house",
			"is_required": false,
			"happiness_bonus": 15,
			"building_type": "bathhouse",
			"distance": 20.0
		}
	],

	# Meditation - Wise the Owl
	"wise": [
		{
			"type": PREF_ELEVATED,
			"description": "Prefers a high tower for night meditation",
			"is_required": true,
			"happiness_bonus": 25,
			"min_height": 8.0
		},
		{
			"type": PREF_QUIET,
			"description": "Absolute silence for deep thought",
			"is_required": true,
			"happiness_bonus": 20
		}
	],

	# Household - Homeward the Cloud
	"homeward": [
		{
			"type": PREF_CENTRAL,
			"description": "Wants to help everyone from the center",
			"is_required": true,
			"happiness_bonus": 20
		}
	],

	# Safety - Guardian the Star
	"guardian": [
		{
			"type": PREF_ELEVATED,
			"description": "Needs a watchtower to protect the town",
			"is_required": true,
			"happiness_bonus": 25,
			"min_height": 10.0
		},
		{
			"type": PREF_CENTRAL,
			"description": "Must see all corners of town",
			"is_required": false,
			"happiness_bonus": 15
		}
	],

	# Money - Penny the Piggy Bank
	"penny": [
		{
			"type": PREF_NEAR_BUILDING,
			"description": "Wants to be near the bank",
			"is_required": true,
			"happiness_bonus": 25,
			"building_type": "bank",
			"distance": 15.0
		},
		{
			"type": PREF_AWAY_FROM_BUILDING,
			"description": "Keep away from the tavern!",
			"is_required": false,
			"happiness_bonus": 10,
			"building_type": "tavern",
			"distance": 20.0
		}
	],

	# Time Management - Clocksworth the Clock
	"clocksworth": [
		{
			"type": PREF_CENTRAL,
			"description": "The clock tower should be seen by all!",
			"is_required": true,
			"happiness_bonus": 30
		}
	],

	# Visual Arts - Palette the Dreamweaver
	"palette": [
		{
			"type": PREF_FACING_SUNRISE,
			"description": "Needs morning light for painting",
			"is_required": true,
			"happiness_bonus": 25
		},
		{
			"type": PREF_NEAR_FLOWERS,
			"description": "Draws inspiration from beautiful gardens",
			"is_required": false,
			"happiness_bonus": 15,
			"distance": 15.0
		}
	],

	# Music - Harmony the Songbird
	"harmony": [
		{
			"type": PREF_NEAR_BUILDING,
			"description": "Wants to be near the concert hall",
			"is_required": true,
			"happiness_bonus": 25,
			"building_type": "concert_hall",
			"distance": 20.0
		},
		{
			"type": PREF_NEAR_WATER,
			"description": "Loves the sound of flowing water",
			"is_required": false,
			"happiness_bonus": 15,
			"distance": 15.0
		}
	],

	# ====== Main Guide ======

	# Ignavarro the Dragon
	"ignavarr": [
		{
			"type": PREF_ELEVATED,
			"description": "Dragons need mountain peaks!",
			"is_required": true,
			"happiness_bonus": 30,
			"min_height": 15.0
		},
		{
			"type": PREF_FACING_SUNRISE,
			"description": "Greets each new day with a roar!",
			"is_required": true,
			"happiness_bonus": 20
		},
		{
			"type": PREF_AWAY_FROM_BUILDING,
			"description": "Keep the hoard away from thieves!",
			"is_required": false,
			"happiness_bonus": 10,
			"building_type": "shop",
			"distance": 30.0
		}
	]
}


## Get preferences for an NPC
static func get_preferences(npc_id: String) -> Array:
	return NPC_PREFERENCES.get(npc_id, [])


## Get required preferences only
static func get_required_preferences(npc_id: String) -> Array:
	var all_prefs := get_preferences(npc_id)
	var required := []
	for pref in all_prefs:
		if pref.is_required:
			required.append(pref)
	return required


## Get happiness bonus potential
static func get_max_happiness_bonus(npc_id: String) -> float:
	var total := 0.0
	for pref in get_preferences(npc_id):
		total += pref.happiness_bonus
	return total


## Get preference description for UI
static func get_preference_descriptions(npc_id: String) -> Array[String]:
	var descriptions: Array[String] = []
	for pref in get_preferences(npc_id):
		var req_text := " [REQUIRED]" if pref.is_required else ""
		descriptions.append(pref.description + req_text)
	return descriptions


## Check if NPC has any preferences
static func has_preferences(npc_id: String) -> bool:
	return NPC_PREFERENCES.has(npc_id) and NPC_PREFERENCES[npc_id].size() > 0
