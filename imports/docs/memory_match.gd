extends Node
class_name MemoryMatchGame

## Memory Match Mini-Game
## Classic card matching game for memory training

signal game_started(pairs: int)
signal card_flipped(card_id: int, card_value: String)
signal match_found(value: String)
signal match_failed()
signal game_completed(moves: int, time: float)

@export_group("Game Settings")
@export var num_pairs: int = 6
@export var card_values: Array[String] = [
	"star", "heart", "moon", "sun", "flower", "gem",
	"apple", "fish", "bird", "tree", "cloud", "rainbow"
]

@export_group("Rewards")
@export var xp_per_match: int = 15
@export var xp_time_bonus: int = 30
@export var gold_per_match: int = 10

var cards: Array[Dictionary] = []
var flipped_cards: Array[int] = []
var matched_pairs: int = 0
var total_moves: int = 0
var game_time: float = 0.0
var is_playing: bool = false
var can_flip: bool = true

func _ready() -> void:
	add_to_group("minigames")
	print("[MiniGame] Memory Match ready!")

func start_game(pairs: int = -1) -> void:
	if pairs > 0:
		num_pairs = mini(pairs, card_values.size())

	_setup_cards()
	matched_pairs = 0
	total_moves = 0
	game_time = 0.0
	is_playing = true
	can_flip = true
	game_started.emit(num_pairs)
	print("[Memory] Game started with %d pairs!" % num_pairs)

func _setup_cards() -> void:
	cards.clear()

	# Select random values for pairs
	var selected_values: Array[String] = []
	var shuffled := card_values.duplicate()
	shuffled.shuffle()
	for i in range(num_pairs):
		selected_values.append(shuffled[i])

	# Create pairs
	var all_cards: Array[String] = []
	for value in selected_values:
		all_cards.append(value)
		all_cards.append(value)

	# Shuffle positions
	all_cards.shuffle()

	# Create card dictionaries
	for i in range(all_cards.size()):
		cards.append({
			"id": i,
			"value": all_cards[i],
			"is_flipped": false,
			"is_matched": false
		})

func flip_card(card_id: int) -> bool:
	if not is_playing or not can_flip:
		return false

	if card_id < 0 or card_id >= cards.size():
		return false

	var card: Dictionary = cards[card_id]

	if card.is_flipped or card.is_matched:
		return false

	# Flip the card
	card.is_flipped = true
	flipped_cards.append(card_id)
	card_flipped.emit(card_id, card.value)

	# Check for match if two cards flipped
	if flipped_cards.size() == 2:
		total_moves += 1
		can_flip = false
		_check_match()

	return true

func _check_match() -> void:
	var card1: Dictionary = cards[flipped_cards[0]]
	var card2: Dictionary = cards[flipped_cards[1]]

	if card1.value == card2.value:
		# Match found!
		card1.is_matched = true
		card2.is_matched = true
		matched_pairs += 1
		match_found.emit(card1.value)
		print("[Memory] Match found: %s!" % card1.value)

		flipped_cards.clear()
		can_flip = true

		# Check win condition
		if matched_pairs >= num_pairs:
			_end_game()
	else:
		# No match - flip back after delay
		match_failed.emit()
		await get_tree().create_timer(1.0).timeout
		card1.is_flipped = false
		card2.is_flipped = false
		flipped_cards.clear()
		can_flip = true

func _end_game() -> void:
	is_playing = false
	print("[Memory] Game Complete! Moves: %d, Time: %.1fs" % [total_moves, game_time])
	game_completed.emit(total_moves, game_time)

func get_results() -> Dictionary:
	var efficiency: float = float(num_pairs) / float(maxi(total_moves, 1)) * 100.0
	var time_bonus: int = xp_time_bonus if game_time < 60.0 else 0

	return {
		"pairs_found": matched_pairs,
		"total_pairs": num_pairs,
		"moves": total_moves,
		"time": game_time,
		"efficiency": efficiency,
		"xp_earned": matched_pairs * xp_per_match + time_bonus,
		"gold_earned": matched_pairs * gold_per_match
	}

func _process(delta: float) -> void:
	if is_playing:
		game_time += delta

func get_card_state(card_id: int) -> Dictionary:
	if card_id >= 0 and card_id < cards.size():
		return cards[card_id]
	return {}
