class_name QuestLoader
extends RefCounted
## QuestLoader — loads and validates gold standard quest JSON from res://data/quests/
##
## ONLY loads gold standard format quests. Legacy Ezra's Quest skeletons
## are never imported into Questaria.
##
## Gold standard format requires: id, realm, title, story, steps
## Each step requires: instruction, sensory_load, ef_demand
##
## Usage:
##   var loader := QuestLoader.new()
##   var quests := loader.load_all()
##   var quest := loader.load_quest_by_id("SAGE-2026-02-001")
##   var realm_quests := loader.load_quests_for_realm("thinking_tower")

const QUESTS_DIR := "res://data/quests/"
const REQUIRED_FIELDS := ["id", "realm", "title", "story", "steps"]
const VALID_REALMS := ["thinking_tower", "adventure_grounds", "creation_studio",
		"heart_garden", "sensory_sanctuary", "life_lodge"]

var _cache: Dictionary = {}
var _load_errors: Array[String] = []


## Load all quest JSON files from res://data/quests/ recursively.
## Returns Array of quest dictionaries (validated).
func load_all() -> Array[Dictionary]:
	_cache.clear()
	_load_errors.clear()

	var all_quests: Array[Dictionary] = []
	var dir := DirAccess.open(QUESTS_DIR)
	if dir == null:
		push_error("QuestLoader: data/quests/ directory not found at " + QUESTS_DIR)
		return all_quests

	_scan_directory(dir, QUESTS_DIR, all_quests)
	return all_quests


## Load a single quest by ID. Returns null if not found or invalid.
func load_quest_by_id(quest_id: String) -> Dictionary:
	if quest_id.is_empty():
		return {}

	# Check cache first
	if _cache.has(quest_id):
		return _cache[quest_id]

	# Scan all quests to populate cache
	load_all()
	return _cache.get(quest_id, {})


## Load all quests for a specific realm.
func load_quests_for_realm(realm: String) -> Array[Dictionary]:
	if realm not in VALID_REALMS:
		push_error("QuestLoader: unknown realm '" + realm + "'")
		return []

	var all := load_all()
	return all.filter(func(q): return q.get("realm", "") == realm)


## Load quests from Life-of-Josh API (falls back to local if unreachable).
## profile_id is used for interest-mode filtering on the server side.
func load_from_api(profile_id: String, on_complete: Callable) -> void:
	var http := HTTPRequest.new()
	# Add to scene tree temporarily for HTTP
	Engine.get_main_loop().root.add_child(http)
	http.timeout = 5.0
	http.request_completed.connect(func(result, code, _headers, body):
		http.queue_free()
		if result != HTTPRequest.RESULT_SUCCESS or code != 200:
			push_warning("QuestLoader: API unreachable, using local quests")
			on_complete.call(load_all())
			return
		var json := JSON.new()
		if json.parse(body.get_string_from_utf8()) != OK:
			push_warning("QuestLoader: API response invalid JSON, using local quests")
			on_complete.call(load_all())
			return
		var data = json.get_data()
		if not data is Array:
			on_complete.call(load_all())
			return
		var validated: Array[Dictionary] = []
		for q in data:
			if q is Dictionary and _validate_quest(q):
				validated.append(q)
		on_complete.call(validated)
	)
	var base_url := "http://127.0.0.1:3001"
	var url := base_url + "/api/questaria/quests"
	if not profile_id.is_empty():
		url += "?profile_id=" + profile_id
	http.request(url)


## Get any load errors from the last load_all() call.
func get_errors() -> Array[String]:
	return _load_errors.duplicate()


# ── Private ──────────────────────────────────────────────────────────────────

func _scan_directory(dir: DirAccess, base_path: String, results: Array[Dictionary]) -> void:
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if dir.current_is_dir() and not file_name.begins_with("."):
			var sub_dir := DirAccess.open(base_path + file_name + "/")
			if sub_dir:
				_scan_directory(sub_dir, base_path + file_name + "/", results)
		elif file_name.ends_with(".json"):
			var path := base_path + file_name
			var quests := _load_json_file(path)
			for q in quests:
				results.append(q)
		file_name = dir.get_next()
	dir.list_dir_end()


func _load_json_file(path: String) -> Array[Dictionary]:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_load_errors.append("Cannot open: " + path)
		return []

	var content := file.get_as_text()
	file.close()

	var json := JSON.new()
	if json.parse(content) != OK:
		_load_errors.append("JSON parse error in: " + path)
		return []

	var data = json.get_data()
	var loaded: Array[Dictionary] = []

	# Support both single quest object and array of quests
	if data is Dictionary:
		if _validate_quest(data):
			_cache[data["id"]] = data
			loaded.append(data)
		else:
			_load_errors.append("Validation failed for quest in: " + path)
	elif data is Array:
		for item in data:
			if item is Dictionary and _validate_quest(item):
				_cache[item["id"]] = item
				loaded.append(item)
			else:
				_load_errors.append("Skipped invalid quest entry in: " + path)
	else:
		_load_errors.append("Unexpected JSON structure in: " + path)

	return loaded


func _validate_quest(quest: Dictionary) -> bool:
	for field in REQUIRED_FIELDS:
		if not quest.has(field) or quest[field] == null:
			return false

	# Validate realm
	var realm = quest.get("realm", "")
	if realm not in VALID_REALMS:
		# Try underscore → hyphen normalization
		var normalized: String = realm.replace("-", "_")
		if normalized in VALID_REALMS:
			quest["realm"] = normalized
		else:
			_load_errors.append("Quest '" + str(quest.get("id", "?")) + "' has invalid realm: " + realm)
			return false

	# Validate steps array
	var steps = quest.get("steps", null)
	if not steps is Array or steps.is_empty():
		_load_errors.append("Quest '" + str(quest.get("id", "?")) + "' has no steps")
		return false

	for step in steps:
		if not step is Dictionary:
			return false
		if not step.has("instruction"):
			return false

	return true


## Normalize sensory_load and ef_demand to string enum ("low"/"medium"/"high").
## Gold standard JSON uses integers 1-5; schema supports both.
static func normalize_demand(value) -> String:
	if value is String:
		return value
	if value is int or value is float:
		if value <= 2:
			return "low"
		elif value <= 3:
			return "medium"
		else:
			return "high"
	return "medium"
