extends Node
class_name SeasonalManager

## Seasonal Content Manager
## Handles holiday NPCs, seasonal events, and time-limited content

signal season_changed(season: String)
signal holiday_npc_activated(npc_name: String)
signal holiday_npc_deactivated(npc_name: String)

@export_group("Seasonal NPCs")
@export var seasonal_npcs: Array[Node] = []

# Season definitions
var seasons: Dictionary = {
	"winter_holiday": {
		"months": [12, 1],
		"name": "Winter Holidays",
		"npcs": ["spiderman_christmas"],
		"theme_color": Color(0.8, 0.2, 0.2)  # Red
	},
	"valentine": {
		"months": [2],
		"name": "Valentine's Day",
		"npcs": [],
		"theme_color": Color(1.0, 0.4, 0.6)  # Pink
	},
	"spring": {
		"months": [3, 4],
		"name": "Spring/Easter",
		"npcs": [],
		"theme_color": Color(0.6, 1.0, 0.6)  # Light green
	},
	"summer": {
		"months": [6, 7, 8],
		"name": "Summer Fun",
		"npcs": [],
		"theme_color": Color(1.0, 0.9, 0.3)  # Yellow
	},
	"halloween": {
		"months": [10],
		"name": "Halloween",
		"npcs": [],
		"theme_color": Color(1.0, 0.5, 0.0)  # Orange
	},
	"thanksgiving": {
		"months": [11],
		"name": "Thanksgiving",
		"npcs": [],
		"theme_color": Color(0.8, 0.5, 0.2)  # Brown/orange
	}
}

var current_season: String = ""

func _ready() -> void:
	add_to_group("managers")
	_detect_current_season()
	_activate_seasonal_content()
	print("[Seasonal] Manager initialized - Current season: %s" % current_season)

func _detect_current_season() -> void:
	var current_month: int = Time.get_date_dict_from_system()["month"]

	for season_id in seasons:
		var season_data: Dictionary = seasons[season_id]
		if current_month in season_data["months"]:
			current_season = season_id
			season_changed.emit(season_id)
			return

	current_season = "default"

func _activate_seasonal_content() -> void:
	if current_season.is_empty() or current_season == "default":
		print("[Seasonal] No special season active")
		return

	var season_data: Dictionary = seasons.get(current_season, {})
	var active_npcs: Array = season_data.get("npcs", [])

	print("[Seasonal] Activating %s content!" % season_data.get("name", current_season))
	print("[Seasonal] Active NPCs: %s" % str(active_npcs))

	for npc_id in active_npcs:
		holiday_npc_activated.emit(npc_id)

func get_current_season() -> String:
	return current_season

func get_current_season_name() -> String:
	if current_season in seasons:
		return seasons[current_season]["name"]
	return "Regular Season"

func get_season_theme_color() -> Color:
	if current_season in seasons:
		return seasons[current_season]["theme_color"]
	return Color.WHITE

func is_holiday_active() -> bool:
	return current_season != "" and current_season != "default"

func get_seasonal_greeting() -> String:
	match current_season:
		"winter_holiday":
			return "Happy Holidays! 🎄"
		"valentine":
			return "Happy Valentine's Day! 💝"
		"spring":
			return "Happy Spring! 🌸"
		"summer":
			return "Have a great summer! ☀️"
		"halloween":
			return "Happy Halloween! 🎃"
		"thanksgiving":
			return "Happy Thanksgiving! 🦃"
		_:
			return "Welcome back!"

func get_days_until_next_season() -> int:
	var current_date: Dictionary = Time.get_date_dict_from_system()
	var current_month: int = current_date["month"]
	var current_day: int = current_date["day"]

	# Find next season start
	var months_checked: int = 0
	var check_month: int = current_month

	while months_checked < 12:
		check_month = (check_month % 12) + 1
		months_checked += 1

		for season_id in seasons:
			if check_month in seasons[season_id]["months"]:
				# Calculate days until that month
				if check_month > current_month:
					return (check_month - current_month) * 30 - current_day
				else:
					return (12 - current_month + check_month) * 30 - current_day

	return 365  # Fallback
