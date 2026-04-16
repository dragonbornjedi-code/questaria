extends Node
class_name PECoachManager

## PE Coach Manager - Routes to the right Sonic character based on quest type
##
## Coach Dash (Sonic) → Speed & Agility quests
## Coach Power (Knuckles) → Strength & Muscle building quests
## Coach Flight (Tails) → Gymnastics & Aerobics quests

signal coach_selected(coach_name: String, quest_type: String)
signal quest_assigned(coach: Node, quest: Dictionary)

@export_group("Coach References")
@export var coach_dash: CoachDash
@export var coach_power: CoachPower
@export var coach_flight: CoachFlight

# Quest type to coach mapping
var quest_type_mapping: Dictionary = {
	# Speed & Agility → Coach Dash (Sonic)
	"speed": "dash",
	"agility": "dash",
	"running": "dash",
	"cardio": "dash",
	"sprinting": "dash",
	"quick": "dash",

	# Strength & Power → Coach Power (Knuckles)
	"strength": "power",
	"muscle": "power",
	"push-ups": "power",
	"squats": "power",
	"planks": "power",
	"power": "power",
	"endurance": "power",
	"core": "power",

	# Gymnastics & Aerobics → Coach Flight (Tails)
	"gymnastics": "flight",
	"aerobics": "flight",
	"flexibility": "flight",
	"stretching": "flight",
	"balance": "flight",
	"dance": "flight",
	"yoga": "flight",
	"coordination": "flight"
}

func _ready() -> void:
	add_to_group("managers")
	print("[PE Manager] Physical Education Coach Manager initialized!")
	print("[PE Manager] Coaches: Dash (Speed), Power (Strength), Flight (Gymnastics)")

func get_coach_for_quest_type(quest_type: String) -> Node:
	"""Returns the appropriate coach for a given quest type"""
	var coach_id: String = quest_type_mapping.get(quest_type.to_lower(), "dash")

	match coach_id:
		"dash":
			coach_selected.emit("Coach Dash", quest_type)
			return coach_dash
		"power":
			coach_selected.emit("Coach Power", quest_type)
			return coach_power
		"flight":
			coach_selected.emit("Coach Flight", quest_type)
			return coach_flight
		_:
			# Default to Dash for unknown types
			coach_selected.emit("Coach Dash", quest_type)
			return coach_dash

func assign_quest(quest_data: Dictionary) -> Dictionary:
	"""Assigns a quest to the appropriate coach and returns the result"""
	var quest_type: String = quest_data.get("type", "general")
	var coach: Node = get_coach_for_quest_type(quest_type)

	if coach == null:
		push_error("[PE Manager] No coach available!")
		return {}

	var result: Dictionary = {
		"coach": coach,
		"coach_name": coach.npc_name if coach.has_method("get") else "Unknown",
		"quest": quest_data,
		"greeting": "",
		"encouragement": ""
	}

	if coach.has_method("get_greeting"):
		result["greeting"] = coach.get_greeting()

	if coach.has_method("get_encouragement"):
		result["encouragement"] = coach.get_encouragement()

	quest_assigned.emit(coach, quest_data)
	return result

func get_random_pe_quest(difficulty: int = 1) -> Dictionary:
	"""Gets a random PE quest from any coach"""
	var coaches: Array = [coach_dash, coach_power, coach_flight]
	var available_coaches: Array = []

	for coach in coaches:
		if coach != null:
			available_coaches.append(coach)

	if available_coaches.is_empty():
		return {}

	var random_coach: Node = available_coaches[randi() % available_coaches.size()]

	if random_coach.has_method("offer_quest"):
		return random_coach.offer_quest(difficulty)

	return {}

func get_all_coaches() -> Array:
	"""Returns all PE coaches"""
	return [coach_dash, coach_power, coach_flight]

func introduce_coaches() -> String:
	"""Returns introduction text for all PE coaches"""
	return """Welcome to Physical Education!

Meet your coaches:

🔵 COACH DASH - The Speed Master
   "Gotta go fast... but safely!"
   Teaches: Running, Agility, Cardio, Speed Training

🔴 COACH POWER - The Strength Champion
   "Strength comes from within!"
   Teaches: Push-ups, Squats, Planks, Muscle Building

🟠 COACH FLIGHT - The Gymnastics Guru
   "Believe in yourself and you can fly!"
   Teaches: Stretching, Balance, Aerobics, Dance

Each coach specializes in different exercises!
"""

func get_coach_by_name(name: String) -> Node:
	"""Get a specific coach by name"""
	match name.to_lower():
		"dash", "sonic", "speed":
			return coach_dash
		"power", "knuckles", "strength":
			return coach_power
		"flight", "tails", "gymnastics":
			return coach_flight
		_:
			return null
