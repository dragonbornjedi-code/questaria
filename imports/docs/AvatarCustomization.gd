extends Node
class_name AvatarCustomization
## Avatar Customization System - Mix and match character parts
## Designed for Ezra (6 years old) - simple, visual, fun!
##
## Supports: Species, Body, Hair, Eyes, Skin Color, Accessories
## Easter eggs: Unlock special parts through gameplay!

signal avatar_changed(part: String, value: Variant)
signal avatar_saved(avatar_data: Dictionary)
signal special_part_unlocked(part_type: String, part_id: String)

## All available customization options
const SPECIES := {
	"human": {"name": "Human", "unlocked": true},
	"dragon": {"name": "Dragon Kid", "unlocked": true},
	"robot": {"name": "Robot", "unlocked": false, "unlock_quest": "T050"},
	"cat": {"name": "Cat Person", "unlocked": true},
	"bunny": {"name": "Bunny", "unlocked": true},
	"fox": {"name": "Fox", "unlocked": false, "unlock_quest": "S030"},
	"bear": {"name": "Bear", "unlocked": true},
	"alien": {"name": "Space Friend", "unlocked": false, "unlock_quest": "S041"},
}

const BODY_TYPES := {
	"small": {"name": "Small", "scale": 0.8},
	"medium": {"name": "Medium", "scale": 1.0},
	"large": {"name": "Large", "scale": 1.2},
	"tall": {"name": "Tall", "scale": Vector2(0.9, 1.3)},
	"round": {"name": "Round", "scale": Vector2(1.2, 0.95)},
}

const HAIR_STYLES := {
	"none": {"name": "Bald", "sprite": null},
	"short": {"name": "Short", "sprite": "res://assets/avatar/hair/short.png"},
	"long": {"name": "Long", "sprite": "res://assets/avatar/hair/long.png"},
	"spiky": {"name": "Spiky", "sprite": "res://assets/avatar/hair/spiky.png"},
	"curly": {"name": "Curly", "sprite": "res://assets/avatar/hair/curly.png"},
	"ponytail": {"name": "Ponytail", "sprite": "res://assets/avatar/hair/ponytail.png"},
	"mohawk": {"name": "Mohawk", "sprite": "res://assets/avatar/hair/mohawk.png"},
	"afro": {"name": "Afro", "sprite": "res://assets/avatar/hair/afro.png"},
	"pigtails": {"name": "Pigtails", "sprite": "res://assets/avatar/hair/pigtails.png"},
	"messy": {"name": "Messy", "sprite": "res://assets/avatar/hair/messy.png"},
	# Easter egg hair - unlocked by achievements
	"super_saiyan": {"name": "Super Hair!", "sprite": "res://assets/avatar/hair/super_saiyan.png", "unlocked": false, "unlock_quest": "PF050"},
	"rainbow": {"name": "Rainbow", "sprite": "res://assets/avatar/hair/rainbow.png", "unlocked": false, "unlock_xp": 1000},
}

const EYE_TYPES := {
	"normal": {"name": "Normal", "sprite": "res://assets/avatar/eyes/normal.png"},
	"big": {"name": "Big Eyes", "sprite": "res://assets/avatar/eyes/big.png"},
	"happy": {"name": "Happy", "sprite": "res://assets/avatar/eyes/happy.png"},
	"cool": {"name": "Cool", "sprite": "res://assets/avatar/eyes/cool.png"},
	"sleepy": {"name": "Sleepy", "sprite": "res://assets/avatar/eyes/sleepy.png"},
	"sparkle": {"name": "Sparkle", "sprite": "res://assets/avatar/eyes/sparkle.png"},
	"anime": {"name": "Anime", "sprite": "res://assets/avatar/eyes/anime.png"},
	"robot": {"name": "Robot", "sprite": "res://assets/avatar/eyes/robot.png", "species": ["robot"]},
}

const SKIN_COLORS := {
	"light_1": {"name": "Light 1", "color": Color(1.0, 0.87, 0.77)},
	"light_2": {"name": "Light 2", "color": Color(0.96, 0.80, 0.69)},
	"medium_1": {"name": "Medium 1", "color": Color(0.87, 0.67, 0.52)},
	"medium_2": {"name": "Medium 2", "color": Color(0.78, 0.57, 0.44)},
	"tan_1": {"name": "Tan 1", "color": Color(0.69, 0.49, 0.36)},
	"tan_2": {"name": "Tan 2", "color": Color(0.55, 0.38, 0.28)},
	"dark_1": {"name": "Dark 1", "color": Color(0.44, 0.30, 0.22)},
	"dark_2": {"name": "Dark 2", "color": Color(0.33, 0.22, 0.16)},
	# Fantasy colors
	"blue": {"name": "Blue", "color": Color(0.6, 0.8, 1.0), "species": ["alien", "robot"]},
	"green": {"name": "Green", "color": Color(0.6, 0.9, 0.6), "species": ["alien", "dragon"]},
	"purple": {"name": "Purple", "color": Color(0.8, 0.6, 0.9), "species": ["alien", "cat"]},
	"orange": {"name": "Orange", "color": Color(1.0, 0.7, 0.4), "species": ["fox", "cat"]},
	"pink": {"name": "Pink", "color": Color(1.0, 0.75, 0.8)},
	"gold": {"name": "Gold", "color": Color(1.0, 0.84, 0.0), "unlocked": false, "unlock_gold": 500},
}

const HAIR_COLORS := {
	"black": {"name": "Black", "color": Color(0.1, 0.1, 0.1)},
	"brown": {"name": "Brown", "color": Color(0.4, 0.26, 0.13)},
	"blonde": {"name": "Blonde", "color": Color(0.9, 0.8, 0.5)},
	"red": {"name": "Red", "color": Color(0.7, 0.2, 0.1)},
	"ginger": {"name": "Ginger", "color": Color(0.9, 0.5, 0.2)},
	"white": {"name": "White", "color": Color(0.95, 0.95, 0.95)},
	"gray": {"name": "Gray", "color": Color(0.6, 0.6, 0.6)},
	"blue": {"name": "Blue", "color": Color(0.3, 0.5, 0.9)},
	"green": {"name": "Green", "color": Color(0.2, 0.8, 0.3)},
	"purple": {"name": "Purple", "color": Color(0.6, 0.3, 0.8)},
	"pink": {"name": "Pink", "color": Color(1.0, 0.5, 0.7)},
	"rainbow": {"name": "Rainbow", "color": null, "shader": "rainbow", "unlocked": false},
}

const ACCESSORIES := {
	"none": {"name": "None", "sprite": null},
	"glasses": {"name": "Glasses", "sprite": "res://assets/avatar/acc/glasses.png"},
	"sunglasses": {"name": "Sunglasses", "sprite": "res://assets/avatar/acc/sunglasses.png"},
	"hat_cap": {"name": "Cap", "sprite": "res://assets/avatar/acc/cap.png"},
	"hat_wizard": {"name": "Wizard Hat", "sprite": "res://assets/avatar/acc/wizard_hat.png", "unlocked": false, "unlock_quest": "M050"},
	"crown": {"name": "Crown", "sprite": "res://assets/avatar/acc/crown.png", "unlocked": false, "unlock_xp": 2000},
	"headphones": {"name": "Headphones", "sprite": "res://assets/avatar/acc/headphones.png"},
	"bow": {"name": "Bow", "sprite": "res://assets/avatar/acc/bow.png"},
	"horns": {"name": "Horns", "sprite": "res://assets/avatar/acc/horns.png", "species": ["dragon"]},
	"antenna": {"name": "Antenna", "sprite": "res://assets/avatar/acc/antenna.png", "species": ["robot", "alien"]},
	"ears_cat": {"name": "Cat Ears", "sprite": "res://assets/avatar/acc/cat_ears.png"},
	"ears_bunny": {"name": "Bunny Ears", "sprite": "res://assets/avatar/acc/bunny_ears.png"},
	# Easter eggs!
	"ring_sonic": {"name": "Golden Ring", "sprite": "res://assets/avatar/acc/sonic_ring.png", "unlocked": false, "easter_egg": true},
	"mushroom": {"name": "Mushroom", "sprite": "res://assets/avatar/acc/mushroom.png", "unlocked": false, "easter_egg": true},
	"star": {"name": "Star", "sprite": "res://assets/avatar/acc/star.png", "unlocked": false, "easter_egg": true},
}

## Current avatar configuration
var current_avatar := {
	"species": "human",
	"body_type": "medium",
	"hair_style": "short",
	"hair_color": "brown",
	"eye_type": "normal",
	"skin_color": "medium_1",
	"accessory": "none",
	"name": "Ezra",
}

## Unlocked special items
var unlocked_items := {
	"species": ["human", "dragon", "cat", "bunny", "bear"],
	"hair_styles": [],
	"accessories": [],
	"colors": [],
}

const AVATAR_SAVE_PATH := "user://avatar.json"


func _ready() -> void:
	_load_avatar()
	_check_unlocks()


## Get available options for a category, filtered by current species
func get_available_options(category: String) -> Array:
	var options := []
	var source: Dictionary

	match category:
		"species": source = SPECIES
		"body_type": source = BODY_TYPES
		"hair_style": source = HAIR_STYLES
		"hair_color": source = HAIR_COLORS
		"eye_type": source = EYE_TYPES
		"skin_color": source = SKIN_COLORS
		"accessory": source = ACCESSORIES
		_: return []

	var current_species: String = current_avatar.species

	for key in source:
		var data: Dictionary = source[key]

		# Check if locked
		if data.get("unlocked", true) == false:
			if not _is_unlocked(category, key):
				continue

		# Check species restriction
		if data.has("species"):
			if not current_species in data.species:
				continue

		options.append({
			"id": key,
			"name": data.name,
			"data": data,
		})

	return options


## Set an avatar part
func set_part(category: String, value: String) -> void:
	if not category in current_avatar:
		return

	current_avatar[category] = value
	avatar_changed.emit(category, value)
	_save_avatar()


## Get current avatar data
func get_avatar() -> Dictionary:
	return current_avatar.duplicate()


## Set avatar name
func set_name(new_name: String) -> void:
	current_avatar.name = new_name.strip_edges().substr(0, 20)  # Max 20 chars
	_save_avatar()


## Check if an item is unlocked
func _is_unlocked(category: String, item_id: String) -> bool:
	match category:
		"species":
			return item_id in unlocked_items.species
		"hair_style":
			return item_id in unlocked_items.hair_styles
		"accessory":
			return item_id in unlocked_items.accessories
		"skin_color", "hair_color":
			return item_id in unlocked_items.colors
	return true


## Check for new unlocks based on player progress
func _check_unlocks() -> void:
	if not GameManager:
		return

	var player_xp: int = GameManager.player_data.total_xp
	var player_gold: int = GameManager.player_data.gold
	var completed: Array = QuestManager.completed_quests if QuestManager else []

	# Check XP unlocks
	_check_xp_unlock(HAIR_STYLES, "hair_styles", player_xp)
	_check_xp_unlock(ACCESSORIES, "accessories", player_xp)
	_check_xp_unlock(SKIN_COLORS, "colors", player_xp)

	# Check gold unlocks
	_check_gold_unlock(SKIN_COLORS, "colors", player_gold)

	# Check quest unlocks
	_check_quest_unlock(SPECIES, "species", completed)
	_check_quest_unlock(HAIR_STYLES, "hair_styles", completed)
	_check_quest_unlock(ACCESSORIES, "accessories", completed)


func _check_xp_unlock(source: Dictionary, category: String, player_xp: int) -> void:
	for key in source:
		var data: Dictionary = source[key]
		if data.has("unlock_xp") and player_xp >= data.unlock_xp:
			if not key in unlocked_items[category]:
				unlocked_items[category].append(key)
				special_part_unlocked.emit(category, key)
				print("[Avatar] Unlocked %s: %s (XP)" % [category, key])


func _check_gold_unlock(source: Dictionary, category: String, player_gold: int) -> void:
	for key in source:
		var data: Dictionary = source[key]
		if data.has("unlock_gold") and player_gold >= data.unlock_gold:
			if not key in unlocked_items[category]:
				unlocked_items[category].append(key)
				special_part_unlocked.emit(category, key)
				print("[Avatar] Unlocked %s: %s (Gold)" % [category, key])


func _check_quest_unlock(source: Dictionary, category: String, completed: Array) -> void:
	for key in source:
		var data: Dictionary = source[key]
		if data.has("unlock_quest") and data.unlock_quest in completed:
			if not key in unlocked_items[category]:
				unlocked_items[category].append(key)
				special_part_unlocked.emit(category, key)
				print("[Avatar] Unlocked %s: %s (Quest)" % [category, key])


## Unlock an easter egg item directly
func unlock_easter_egg(item_id: String) -> void:
	if ACCESSORIES.has(item_id) and ACCESSORIES[item_id].get("easter_egg", false):
		if not item_id in unlocked_items.accessories:
			unlocked_items.accessories.append(item_id)
			special_part_unlocked.emit("accessory", item_id)
			_save_avatar()
			print("[Avatar] Easter egg unlocked: %s" % item_id)


## Save avatar to file
func _save_avatar() -> void:
	var data := {
		"avatar": current_avatar,
		"unlocked": unlocked_items,
	}

	var file := FileAccess.open(AVATAR_SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()
		avatar_saved.emit(current_avatar)


## Load avatar from file
func _load_avatar() -> void:
	if not FileAccess.file_exists(AVATAR_SAVE_PATH):
		return

	var file := FileAccess.open(AVATAR_SAVE_PATH, FileAccess.READ)
	if file:
		var json := JSON.new()
		if json.parse(file.get_as_text()) == OK:
			var data: Dictionary = json.get_data()
			if data.has("avatar"):
				for key in data.avatar:
					if key in current_avatar:
						current_avatar[key] = data.avatar[key]
			if data.has("unlocked"):
				for key in data.unlocked:
					if key in unlocked_items:
						unlocked_items[key] = data.unlocked[key]
		file.close()
		print("[Avatar] Loaded avatar: %s" % current_avatar.name)


## Generate random avatar
func randomize_avatar() -> void:
	var options: Array

	options = get_available_options("species")
	if options.size() > 0:
		current_avatar.species = options[randi() % options.size()].id

	options = get_available_options("body_type")
	if options.size() > 0:
		current_avatar.body_type = options[randi() % options.size()].id

	options = get_available_options("hair_style")
	if options.size() > 0:
		current_avatar.hair_style = options[randi() % options.size()].id

	options = get_available_options("hair_color")
	if options.size() > 0:
		current_avatar.hair_color = options[randi() % options.size()].id

	options = get_available_options("eye_type")
	if options.size() > 0:
		current_avatar.eye_type = options[randi() % options.size()].id

	options = get_available_options("skin_color")
	if options.size() > 0:
		current_avatar.skin_color = options[randi() % options.size()].id

	options = get_available_options("accessory")
	if options.size() > 0:
		current_avatar.accessory = options[randi() % options.size()].id

	avatar_changed.emit("all", current_avatar)
	_save_avatar()


## Get display color for a part
func get_color(category: String) -> Color:
	match category:
		"skin":
			var skin_id: String = current_avatar.skin_color
			if SKIN_COLORS.has(skin_id):
				return SKIN_COLORS[skin_id].color
		"hair":
			var hair_id: String = current_avatar.hair_color
			if HAIR_COLORS.has(hair_id):
				var color = HAIR_COLORS[hair_id].get("color")
				if color:
					return color
	return Color.WHITE


## Get sprite path for a part
func get_sprite_path(category: String) -> String:
	match category:
		"hair":
			var style_id: String = current_avatar.hair_style
			if HAIR_STYLES.has(style_id):
				return HAIR_STYLES[style_id].get("sprite", "")
		"eyes":
			var eye_id: String = current_avatar.eye_type
			if EYE_TYPES.has(eye_id):
				return EYE_TYPES[eye_id].get("sprite", "")
		"accessory":
			var acc_id: String = current_avatar.accessory
			if ACCESSORIES.has(acc_id):
				return ACCESSORIES[acc_id].get("sprite", "")
	return ""
