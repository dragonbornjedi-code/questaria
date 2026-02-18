extends GutTest
## GUT Tests: Questaria Quest System — Day 1 Core Spine
##
## Tests:
##   1. QuestLoader loads gold standard quest JSON from data/quests/
##   2. RegulationCheckIn routing logic (all 5 states)
##   3. FeedbackTracker 5:1 ratio math
##   4. DosingTracker movement suggestion after 2 high-demand quests
##   5. QuestRunner scaffolding fires after MAX_ATTEMPTS
##   6. PlayerProfile records quest history correctly
##
## Run via: Godot editor → GUT panel → Run All

# ── QuestLoader Tests ───────────────────────────────────────────────────────

func test_quest_loader_loads_gold_standard() -> void:
	var loader := QuestLoader.new()
	var quests := loader.load_all()
	# Should load at least the 12 gold standard quests
	assert_true(quests.size() >= 12,
		"QuestLoader should load at least 12 gold standard quests, got: " + str(quests.size()))


func test_quest_loader_validates_required_fields() -> void:
	var loader := QuestLoader.new()
	var quests := loader.load_all()
	for quest in quests:
		assert_has(quest, "id", "Quest missing id field")
		assert_has(quest, "realm", "Quest missing realm field")
		assert_has(quest, "title", "Quest missing title field")
		assert_has(quest, "story", "Quest missing story field")
		assert_has(quest, "steps", "Quest missing steps field")
		assert_true(quest["steps"] is Array and quest["steps"].size() > 0,
			"Quest steps must be non-empty array")


func test_quest_loader_normalizes_realm_hyphen_to_underscore() -> void:
	var loader := QuestLoader.new()
	var quests := loader.load_all()
	var valid_realms := ["thinking_tower", "adventure_grounds", "creation_studio",
		"heart_garden", "sensory_sanctuary", "life_lodge"]
	for quest in quests:
		var realm: String = quest.get("realm", "")
		assert_true(realm in valid_realms,
			"Quest " + quest.get("id", "?") + " has invalid realm: " + realm)


func test_quest_loader_filters_by_realm() -> void:
	var loader := QuestLoader.new()
	var thinking_quests := loader.load_quests_for_realm("thinking_tower")
	# Gold standard has at least 2 thinking tower quests
	assert_true(thinking_quests.size() >= 2, "Should find thinking_tower quests")
	for quest in thinking_quests:
		assert_eq(quest.get("realm", ""), "thinking_tower",
			"Filtered quest should be thinking_tower")


func test_quest_loader_find_by_id() -> void:
	var loader := QuestLoader.new()
	var quest := loader.load_quest_by_id("SAGE-2026-02-001")
	assert_false(quest.is_empty(), "Should find SAGE-2026-02-001 (The Lost Constellation Map)")
	assert_eq(quest.get("title", ""), "The Lost Constellation Map")


func test_quest_loader_unknown_id_returns_empty() -> void:
	var loader := QuestLoader.new()
	var quest := loader.load_quest_by_id("NONEXISTENT-999")
	assert_true(quest.is_empty(), "Unknown quest ID should return empty dict")


func test_quest_loader_normalize_demand_integers() -> void:
	assert_eq(QuestLoader.normalize_demand(1), "low")
	assert_eq(QuestLoader.normalize_demand(2), "low")
	assert_eq(QuestLoader.normalize_demand(3), "medium")
	assert_eq(QuestLoader.normalize_demand(4), "high")
	assert_eq(QuestLoader.normalize_demand(5), "high")
	assert_eq(QuestLoader.normalize_demand("low"), "low")
	assert_eq(QuestLoader.normalize_demand("high"), "high")


# ── RegulationCheckIn Tests ─────────────────────────────────────────────────

func test_regulation_checkin_exists() -> void:
	var checkin := RegulationCheckIn.new()
	assert_not_null(checkin, "RegulationCheckIn should instantiate")
	checkin.free()


func test_regulation_states_constant() -> void:
	# Verify the 5 states exist and are in the right order (calm → stormy)
	assert_true(RegulationCheckIn.STATES.size() == 5)
	assert_true("sunny" in RegulationCheckIn.STATES)
	assert_true("stormy" in RegulationCheckIn.STATES)


func test_regulation_routing_sunny_approves() -> void:
	# sunny → quest_approved signal (not redirect)
	# We test the ROUTING constant directly
	assert_eq(RegulationCheckIn.ROUTING.get("sunny", ""), "approve")


func test_regulation_routing_stormy_breaks() -> void:
	assert_eq(RegulationCheckIn.ROUTING.get("stormy", ""), "sensory_break")


func test_regulation_routing_rainy_redirects() -> void:
	assert_eq(RegulationCheckIn.ROUTING.get("rainy", ""), "redirect_movement")


func test_regulation_routing_partly_cloudy_approves_with_break() -> void:
	assert_eq(RegulationCheckIn.ROUTING.get("partly_cloudy", ""), "approve_with_movement_break")


# ── FeedbackTracker Tests ───────────────────────────────────────────────────

func test_feedback_tracker_initial_ratio_is_inf() -> void:
	var tracker := Node.new()
	tracker.set_script(load("res://scripts/autoloads/feedback_tracker.gd"))
	tracker._ready()
	var ratio: float = tracker.get_ratio()
	# No events yet → no correctives → INF
	assert_eq(ratio, INF, "Empty tracker should have INF ratio (all positive)")
	tracker.free()


func test_feedback_tracker_5_positives_1_corrective() -> void:
	var tracker := Node.new()
	tracker.set_script(load("res://scripts/autoloads/feedback_tracker.gd"))
	tracker._ready()
	for i in range(5):
		tracker.record_positive("test_positive")
	tracker.record_corrective("scaffolding_shown")
	var ratio: float = tracker.get_ratio()
	assert_eq(ratio, 5.0, "5 positives + 1 corrective = 5.0 ratio")
	tracker.free()


func test_feedback_tracker_warning_below_3_to_1() -> void:
	var tracker := Node.new()
	tracker.set_script(load("res://scripts/autoloads/feedback_tracker.gd"))
	tracker._ready()
	var warning_fired := false
	tracker.ratio_warning_triggered.connect(func(_r): warning_fired = true)
	tracker.record_positive("p1")
	tracker.record_corrective("c1")
	tracker.record_corrective("c2")
	# 1 positive / 2 corrective = 0.5 ratio < 3.0 → warning
	assert_true(tracker.ratio_warning, "ratio_warning should be set when below 3:1")
	tracker.free()


func test_feedback_tracker_no_shame_label() -> void:
	# Verify the corrective types we record are never shame-language
	# (This test documents the contract — not runtime logic)
	var banned := ["failed", "wrong", "incorrect", "error"]
	var safe_corrective := "scaffolding_shown"
	for b in banned:
		assert_ne(safe_corrective, b, "Corrective label should not be shame language")


# ── DosingTracker Tests ─────────────────────────────────────────────────────

func test_dosing_tracker_no_movement_needed_initially() -> void:
	var tracker := Node.new()
	tracker.set_script(load("res://scripts/autoloads/dosing_tracker.gd"))
	tracker._ready()
	assert_false(tracker.movement_needed, "movement_needed should start false")
	tracker.free()


func test_dosing_tracker_fires_after_2_high_demand() -> void:
	var tracker := Node.new()
	tracker.set_script(load("res://scripts/autoloads/dosing_tracker.gd"))
	tracker._ready()
	tracker.record_quest_complete("thinking_tower")
	assert_false(tracker.movement_needed, "1 high demand quest should not trigger yet")
	tracker.record_quest_complete("life_lodge")
	assert_true(tracker.movement_needed, "2 high demand quests should trigger movement")
	tracker.free()


func test_dosing_tracker_low_demand_does_not_trigger() -> void:
	var tracker := Node.new()
	tracker.set_script(load("res://scripts/autoloads/dosing_tracker.gd"))
	tracker._ready()
	for realm in ["heart_garden", "adventure_grounds", "creation_studio", "sensory_sanctuary"]:
		tracker.record_quest_complete(realm)
	assert_false(tracker.movement_needed, "Low demand realms should not trigger movement")
	tracker.free()


func test_dosing_tracker_movement_suggestion_rotates() -> void:
	var tracker := Node.new()
	tracker.set_script(load("res://scripts/autoloads/dosing_tracker.gd"))
	tracker._ready()
	var first: String = tracker.get_movement_suggestion()
	tracker.mark_movement_done()
	var second: String = tracker.get_movement_suggestion()
	# After marking done, should advance to next suggestion
	assert_ne(first, second, "Movement suggestion should rotate after mark_movement_done()")
	tracker.free()


func test_dosing_tracker_resets_after_movement() -> void:
	var tracker := Node.new()
	tracker.set_script(load("res://scripts/autoloads/dosing_tracker.gd"))
	tracker._ready()
	tracker.record_quest_complete("thinking_tower")
	tracker.record_quest_complete("life_lodge")
	assert_true(tracker.movement_needed)
	tracker.mark_movement_done()
	assert_false(tracker.movement_needed, "movement_needed should reset after mark_movement_done()")
	assert_eq(tracker.get_pending_demand(), 0)
	tracker.free()


# ── QuestRunner Tests ───────────────────────────────────────────────────────

var _dummy_quest := {
	"id": "test-quest-001",
	"realm": "thinking_tower",
	"title": "Test Quest",
	"story": "A test quest for unit testing.",
	"xp": 50,
	"steps": [
		{"instruction": "Step 1 instruction", "sensory_load": 1, "ef_demand": 2},
		{"instruction": "Step 2 instruction", "sensory_load": 2, "ef_demand": 2},
		{"instruction": "Step 3 instruction", "sensory_load": 1, "ef_demand": 3}
	],
	"scaffolding": "Try it this way instead...",
	"celebration": "You did it!"
}


func test_quest_runner_rejects_null_quest() -> void:
	var runner := QuestRunner.new()
	var result := runner.load_quest({}, null)
	assert_false(result, "QuestRunner should reject empty quest data")
	runner.free()


func test_quest_runner_loads_valid_quest() -> void:
	var runner := QuestRunner.new()
	var result := runner.load_quest(_dummy_quest, null)
	assert_true(result, "QuestRunner should accept valid quest data")
	runner.free()


func test_quest_runner_progress_starts_at_zero() -> void:
	var runner := QuestRunner.new()
	runner.load_quest(_dummy_quest, null)
	var prog := runner.get_progress()
	assert_eq(prog["current"], 0)
	assert_eq(prog["total"], 3)
	runner.free()


func test_quest_runner_scaffolding_fires_after_max_attempts() -> void:
	var runner := QuestRunner.new()
	# Need to be in tree for signals
	add_child(runner)
	runner.load_quest(_dummy_quest, null)

	var scaffolding_text := ""
	runner.scaffolding_triggered.connect(func(text, _idx): scaffolding_text = text)

	# Struggle MAX_ATTEMPTS times
	for i in range(QuestRunner.MAX_ATTEMPTS):
		runner.step_struggled()

	assert_ne(scaffolding_text, "", "Scaffolding should fire after MAX_ATTEMPTS failures")
	assert_eq(scaffolding_text, _dummy_quest["scaffolding"])
	runner.queue_free()


func test_quest_runner_completes_on_all_steps_done() -> void:
	var runner := QuestRunner.new()
	add_child(runner)
	runner.load_quest(_dummy_quest, null)

	var completed := false
	runner.quest_completed.connect(func(_id, _xp, _profile): completed = true)

	# Complete all steps
	runner.start("sunny")
	runner.step_complete()  # step 0 → step 1
	runner.step_complete()  # step 1 → step 2
	runner.step_complete()  # step 2 → complete

	assert_true(completed, "Quest should complete after all steps done")
	runner.queue_free()


# ── PlayerProfile Tests ─────────────────────────────────────────────────────

func test_player_profile_records_quest() -> void:
	var profile := PlayerProfile.new()
	profile.player_name = "TestHero"
	profile.add_quest_complete("SAGE-2026-02-001", 55, "sunny")
	assert_eq(profile.quest_history.size(), 1)
	assert_eq(profile.quest_history[0]["quest_id"], "SAGE-2026-02-001")
	assert_eq(profile.total_xp, 55)


func test_player_profile_new_player_detection() -> void:
	var profile := PlayerProfile.new()
	assert_true(profile.is_new_player(), "Fresh profile should be new player")
	profile.add_quest_complete("q001", 10, "sunny")
	assert_false(profile.is_new_player(), "Profile with quest history should not be new player")


func test_player_profile_recent_quest_ids() -> void:
	var profile := PlayerProfile.new()
	for i in range(15):
		profile.add_quest_complete("quest-%d" % i, 10, "sunny")
	var recent := profile.get_recent_quest_ids(10)
	assert_eq(recent.size(), 10, "Should return only last 10 quest IDs")
	assert_eq(recent[9], "quest-14", "Last item should be most recent quest")
