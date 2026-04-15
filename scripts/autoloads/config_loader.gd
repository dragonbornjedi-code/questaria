extends Node
## Dynamic Config Loader - No hardcoded values
## Loads all configuration from environment or secret-tool

var config_cache: Dictionary = {}

func _ready() -> void:
	_load_config()

func _load_config() -> void:
	var config_file = FileAccess.open("res://data/config/ha_config.json", FileAccess.READ)
	if not config_file:
		push_error("Config file not found")
		return
	
	var json_string = config_file.get_as_text()
	config_file.close()
	
	var json = JSON.new()
	if json.parse(json_string) != OK:
		push_error("Invalid config JSON")
		return
	
	var raw_config = json.data
	config_cache = _resolve_config_values(raw_config)

func _resolve_config_values(config: Dictionary) -> Dictionary:
	var resolved = {}
	
	for key in config:
		var value = config[key]
		
		if value is Dictionary:
			resolved[key] = _resolve_config_values(value)
		elif value is String and value.begins_with("LOAD_FROM_ENV"):
			var env_key = key.to_upper()
			resolved[key] = _get_env_value(env_key)
		else:
			resolved[key] = value
	
	return resolved

func _get_env_value(key: String) -> String:
	# Try environment variable first
	var env_value = OS.get_environment(key)
	if not env_value.is_empty():
		return env_value
	
	# Try secret-tool for sensitive values
	if key.contains("TOKEN") or key.contains("SECRET") or key.contains("PASS"):
		var service_name = "phoenix-" + key.to_lower()
		return _get_secret(service_name, key.to_lower())
	
	# Return empty string if not found
	push_warning("Environment variable not found: " + key)
	return ""

func _get_secret(service: String, key: String) -> String:
	var output = []
	var exit_code = OS.execute("secret-tool", ["lookup", "service", service, "key", key], output)
	
	if exit_code == 0 and output.size() > 0:
		return output[0].strip_edges()
	
	return ""

func get_config(key: String, default_value = null):
	return config_cache.get(key, default_value)

func get_service_config(service_name: String) -> Dictionary:
	return config_cache.get("services", {}).get(service_name, {})

func get_entity_config(entity_name: String) -> String:
	return config_cache.get("entities", {}).get(entity_name, "")

func get_routing_config(event_type: String) -> String:
	return config_cache.get("routing", {}).get(event_type, "")

func get_phoenix_router_config() -> Dictionary:
	return config_cache.get("phoenix_router", {})
