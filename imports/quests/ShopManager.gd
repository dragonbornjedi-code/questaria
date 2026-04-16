extends Node
## Note: Removed class_name to avoid hiding autoload singleton
## Access this script via the ShopManager autoload instead
## Manages shop items and purchases
## Kids can spend gold on cosmetics and fun items

signal item_purchased(item_id: String)
signal purchase_failed(reason: String)

# Shop categories
enum Category { AVATAR, PET, HAT, EFFECT, EMOTE }

# Item database
var shop_items: Dictionary = {}

# Player's owned items
var owned_items: Array[String] = []

# Currently equipped items
var equipped_items: Dictionary = {
	"avatar_color": "default",
	"hat": "",
	"pet": "",
	"effect": "",
}


func _ready() -> void:
	_load_shop_items()


func _load_shop_items() -> void:
	"""Define all shop items."""
	shop_items = {
		# Avatar Colors (10-50 gold)
		"color_red": {
			"name": "Red Hero",
			"description": "A fiery red color for your avatar!",
			"category": Category.AVATAR,
			"price": 10,
			"color": Color(0.9, 0.2, 0.2)
		},
		"color_blue": {
			"name": "Ocean Blue",
			"description": "Cool as the sea!",
			"category": Category.AVATAR,
			"price": 10,
			"color": Color(0.2, 0.4, 0.9)
		},
		"color_green": {
			"name": "Forest Green",
			"description": "One with nature!",
			"category": Category.AVATAR,
			"price": 10,
			"color": Color(0.2, 0.8, 0.3)
		},
		"color_purple": {
			"name": "Royal Purple",
			"description": "Fit for a prince!",
			"category": Category.AVATAR,
			"price": 15,
			"color": Color(0.6, 0.2, 0.8)
		},
		"color_gold": {
			"name": "Golden Champion",
			"description": "Shine like a winner!",
			"category": Category.AVATAR,
			"price": 50,
			"color": Color(1.0, 0.85, 0.0)
		},
		"color_rainbow": {
			"name": "Rainbow Power",
			"description": "All the colors!",
			"category": Category.AVATAR,
			"price": 100,
			"color": Color.WHITE,  # Special handling for rainbow
			"special": "rainbow"
		},

		# Hats (20-100 gold)
		"hat_crown": {
			"name": "King's Crown",
			"description": "Rule your quests!",
			"category": Category.HAT,
			"price": 50,
		},
		"hat_wizard": {
			"name": "Wizard Hat",
			"description": "Magical and wise!",
			"category": Category.HAT,
			"price": 30,
		},
		"hat_pirate": {
			"name": "Pirate Captain",
			"description": "Arrr, adventure awaits!",
			"category": Category.HAT,
			"price": 25,
		},
		"hat_dino": {
			"name": "Dinosaur Hood",
			"description": "RAWR!",
			"category": Category.HAT,
			"price": 40,
		},
		"hat_astronaut": {
			"name": "Space Helmet",
			"description": "To infinity and beyond!",
			"category": Category.HAT,
			"price": 60,
		},

		# Pets (50-200 gold)
		"pet_cat": {
			"name": "Fluffy Cat",
			"description": "A purring companion!",
			"category": Category.PET,
			"price": 75,
		},
		"pet_dog": {
			"name": "Loyal Puppy",
			"description": "Your best friend!",
			"category": Category.PET,
			"price": 75,
		},
		"pet_dragon": {
			"name": "Baby Dragon",
			"description": "Cute but fierce!",
			"category": Category.PET,
			"price": 150,
		},
		"pet_slime": {
			"name": "Friendly Slime",
			"description": "Bouncy buddy!",
			"category": Category.PET,
			"price": 50,
		},
		"pet_fairy": {
			"name": "Sparkle Fairy",
			"description": "Magical helper!",
			"category": Category.PET,
			"price": 100,
		},

		# Effects (30-150 gold)
		"effect_sparkles": {
			"name": "Sparkle Trail",
			"description": "Leave sparkles wherever you go!",
			"category": Category.EFFECT,
			"price": 40,
		},
		"effect_stars": {
			"name": "Star Aura",
			"description": "Stars orbit around you!",
			"category": Category.EFFECT,
			"price": 60,
		},
		"effect_fire": {
			"name": "Fire Steps",
			"description": "Blaze a trail!",
			"category": Category.EFFECT,
			"price": 80,
		},
		"effect_rainbow": {
			"name": "Rainbow Trail",
			"description": "Paint the world with colors!",
			"category": Category.EFFECT,
			"price": 100,
		},

		# Emotes (15-50 gold)
		"emote_dance": {
			"name": "Victory Dance",
			"description": "Celebrate in style!",
			"category": Category.EMOTE,
			"price": 25,
		},
		"emote_wave": {
			"name": "Friendly Wave",
			"description": "Say hello!",
			"category": Category.EMOTE,
			"price": 15,
		},
		"emote_cheer": {
			"name": "Cheer",
			"description": "Hooray!",
			"category": Category.EMOTE,
			"price": 20,
		},
	}


func get_items_by_category(category: Category) -> Array[Dictionary]:
	"""Get all items in a category."""
	var items: Array[Dictionary] = []
	for item_id in shop_items:
		var item: Dictionary = shop_items[item_id]
		if item.category == category:
			var item_data := item.duplicate()
			item_data["id"] = item_id
			item_data["owned"] = item_id in owned_items
			items.append(item_data)
	return items


func get_item(item_id: String) -> Dictionary:
	"""Get a specific item's data."""
	if item_id in shop_items:
		var item: Dictionary = shop_items[item_id].duplicate()
		item["id"] = item_id
		item["owned"] = item_id in owned_items
		return item
	return {}


func can_afford(item_id: String) -> bool:
	"""Check if player can afford an item."""
	if not item_id in shop_items:
		return false
	var price: int = shop_items[item_id].price
	return GameManager.player_data.gold >= price


func purchase_item(item_id: String) -> bool:
	"""Attempt to purchase an item."""
	if not item_id in shop_items:
		purchase_failed.emit("Item not found!")
		return false

	if item_id in owned_items:
		purchase_failed.emit("You already own this!")
		return false

	var item: Dictionary = shop_items[item_id]
	var price: int = item.price

	if not can_afford(item_id):
		purchase_failed.emit("Not enough gold!")
		return false

	# Deduct gold
	GameManager.add_gold(-price)

	# Add to owned items
	owned_items.append(item_id)

	# Auto-equip if nothing equipped in that category
	_auto_equip(item_id, item.category)

	item_purchased.emit(item_id)
	print("[ShopManager] Purchased: %s for %d gold" % [item.name, price])
	return true


func _auto_equip(item_id: String, category: Category) -> void:
	"""Auto-equip newly purchased item if slot is empty."""
	match category:
		Category.AVATAR:
			if equipped_items.avatar_color == "default":
				equip_item(item_id)
		Category.HAT:
			if equipped_items.hat == "":
				equip_item(item_id)
		Category.PET:
			if equipped_items.pet == "":
				equip_item(item_id)
		Category.EFFECT:
			if equipped_items.effect == "":
				equip_item(item_id)


func equip_item(item_id: String) -> void:
	"""Equip an owned item."""
	if not item_id in owned_items and item_id != "default":
		return

	if not item_id in shop_items and item_id != "default":
		return

	var category: Category
	if item_id == "default":
		category = Category.AVATAR
	else:
		category = shop_items[item_id].category

	match category:
		Category.AVATAR:
			equipped_items.avatar_color = item_id
		Category.HAT:
			equipped_items.hat = item_id
		Category.PET:
			equipped_items.pet = item_id
		Category.EFFECT:
			equipped_items.effect = item_id

	EventBus.emit_signal("item_equipped", item_id, category)


func unequip_item(category: Category) -> void:
	"""Unequip item from a slot."""
	match category:
		Category.AVATAR:
			equipped_items.avatar_color = "default"
		Category.HAT:
			equipped_items.hat = ""
		Category.PET:
			equipped_items.pet = ""
		Category.EFFECT:
			equipped_items.effect = ""


func get_save_data() -> Dictionary:
	"""Get data for saving."""
	return {
		"owned_items": owned_items,
		"equipped_items": equipped_items,
	}


func load_save_data(data: Dictionary) -> void:
	"""Load saved shop data."""
	if "owned_items" in data:
		owned_items = data.owned_items
	if "equipped_items" in data:
		equipped_items = data.equipped_items
