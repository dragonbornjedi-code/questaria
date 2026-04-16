extends Node
## EventBus - Global event system for decoupled communication
## Autoload singleton - connect via EventBus.signal_name.connect(callback)

# Quest Events
signal quest_started(quest_id: String)
signal quest_progress(quest_id: String, objective_idx: int, current: int, target: int)
signal quest_completed(quest_id: String, rewards: Dictionary)
signal quest_failed(quest_id: String)

# Collectible Events
signal collectible_picked(item_type: String, amount: int)
signal collectible_spawned(item_type: String, position: Vector3)

# Combat Events
signal enemy_damaged(enemy: Node, damage: int)
signal enemy_defeated(enemy_type: String)
signal player_damaged(damage: int)
signal player_defeated()

# Emotion Events
signal emotion_milestone(emotion: String, level: String)  # "high" or "low"

# Level Events
signal level_up(new_level: int)
signal ability_unlocked(ability: String)

# Easter Egg Events
signal easter_egg_found(egg_id: String)
signal secret_area_discovered(area_id: String)

# Multiplayer Events
signal player_joined(peer_id: int, player_data: Dictionary)
signal player_left(peer_id: int)
signal multiplayer_event(event_type: String, data: Variant)

# World Events
signal area_entered(area_id: String)
signal area_exited(area_id: String)
signal day_night_changed(is_night: bool)
signal weather_changed(weather_type: String)

# Building Events
signal building_entered(category: String, building_name: String)
signal building_exited(category: String)
signal open_shop()
signal show_quest_selection(category: String, quests: Array)
signal show_npc_dialogue(npc_name: String, dialogue: String)

# UI Prompts
signal ui_prompt(text: String)
signal ui_prompt_hide()

# UI Events
signal dialog_started(npc_id: String)
signal dialog_ended(npc_id: String)
signal menu_opened(menu_name: String)
signal menu_closed(menu_name: String)

# Audio Events
signal music_requested(track_name: String)
signal sfx_requested(sfx_name: String, position: Variant)  # Vector3 or null for 2D

# Animation Events
signal cutscene_started(cutscene_id: String)
signal cutscene_ended(cutscene_id: String)

# SM64-style Move Events
signal triple_jump()
signal long_jump()
signal wall_jump()
signal dive()
signal ground_pound()

# OoT-style Move Events
signal backflip()
signal sidehop()
signal lock_on_acquired(target: Node3D)
signal lock_on_released()

# Dark Souls Move Events
signal roll()

# Zelda Combat Events
signal spin_attack()

# Swimming Events
signal entered_water()
signal exited_water()

# Climbing Events (BotW style)
signal climb_jump()
signal climb_stamina_depleted()

# Flying Mount Events (Level 100 reward!)
signal mount_unlocked(mount_type: int, mount_name: String)
signal mount_summoning(mount_name: String)
signal mount_summoned(mount_type: int, mount_name: String)
signal mount_summon_failed(reason: String)
signal mount_dismissed(mount_type: int)
signal mount_changed(mount_type: int, mount_name: String)
signal mount_ability_used(ability: String, mount_type: int)
signal spawn_mount_visual(mount_type: int, mount_name: String)

# Easter Eggs
signal super_saiyan_transform()  # DBZ easter egg

# Dragon Ball System (DBZ Easter Egg)
signal dragon_ball_collected(ball_number: int, total: int)
signal all_dragon_balls_collected()
signal shenron_summoned()
signal wish_granted(wish_id: String, wish_data: Dictionary)
signal dragon_balls_scattered()

# Testing Level System (Every 5th level)
signal testing_level_reached(level: int)
signal category_test_started(category: String)
signal category_test_completed(category: String, score: float, passed: bool)
signal all_tests_passed(level: int)
signal test_failed(level: int, failed_categories: Array)

# Save Events
signal save_requested()
signal save_completed(success: bool)
signal load_completed(success: bool)

# Inventory Events
signal add_to_inventory(item_id: String, amount: int)
signal remove_from_inventory(item_id: String, amount: int)
signal inventory_changed(item_id: String, new_amount: int)

# Crafting Events
signal crafting_started(recipe_id: String)
signal crafting_completed(recipe_id: String, result_item: String)
signal crafting_failed(recipe_id: String, reason: String)
signal recipe_discovered(recipe_id: String)

# Town/Building Events
signal building_placed(building_id: String, position: Vector3)
signal building_moved(building_id: String, new_position: Vector3)
signal building_upgraded(building_id: String, new_level: int)
signal building_removed(building_id: String)
signal npc_assigned_to_building(npc_id: String, building_id: String)
signal npc_happiness_changed(npc_id: String, happiness: float)
signal town_expanded(new_size: Vector2i)
signal dungeon_piece_collected(piece_id: String)
signal show_building_menu(building: Node)

# Companion Events
signal companion_acquired(companion_id: String)
signal companion_summoned(companion_id: String)
signal companion_dismissed(companion_id: String)
signal companion_ability(ability_name: String, position: Vector3)
signal companion_mood_changed(companion_id: String, mood: String)

# Weapon Events
signal weapon_equipped(weapon_id: String)
signal weapon_unequipped(weapon_id: String)
signal weapon_aim_started(weapon: Node)
signal weapon_aim_ended()
signal weapon_fired(weapon: Node, projectile: Node)
signal show_trajectory_guide(points: PackedVector3Array)

# Shield Events
signal shield_equipped(shield_id: String)
signal shield_block_started()
signal shield_block_ended()
signal shield_parry_success(attacker: Node)
signal shield_broken(shield_id: String)

# XP Events
signal xp_gained(amount: int, source: String)

# Notification Events
signal notification(message: String, type: String)  # type: info, warning, error, discovery
signal show_interaction_prompt(text: String)
signal hide_interaction_prompt()

# Camera Events
signal camera_shake(intensity: float)
signal camera_focus(target: Node3D)
signal camera_release()

# Effect Events
signal spawn_effect(effect_name: String, position: Vector3)

# Hint Events
signal hint_requested(source: String)
signal hint_given(category: String, hint_text: String)


## Helper function to emit events by name (for dynamic event triggering)
func emit_event(event_name: String, data: Variant = null) -> bool:
	if has_signal(event_name):
		if data == null:
			emit_signal(event_name)
		elif data is Array:
			match data.size():
				1: emit_signal(event_name, data[0])
				2: emit_signal(event_name, data[0], data[1])
				3: emit_signal(event_name, data[0], data[1], data[2])
				4: emit_signal(event_name, data[0], data[1], data[2], data[3])
		else:
			emit_signal(event_name, data)
		return true
	else:
		push_warning("[EventBus] Unknown event: " + event_name)
		return false


## Debug: Log all events (enable in development)
var _debug_mode := false


func enable_debug() -> void:
	_debug_mode = true
	# Connect to all signals for logging
	for sig in get_signal_list():
		if not sig.name.begins_with("_"):
			connect(sig.name, _debug_log.bind(sig.name))


func _debug_log(event_name: String) -> void:
	if _debug_mode:
		print("[EventBus] Event: %s" % event_name)
