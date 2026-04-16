extends Node
class_name QuestVerification
## Quest Verification System - Handles different verification methods for quests
## Integrates with HAConnector for smart home verification (motion, timer, hardware)
## Supports: motion, timer, camera, audio, hardware, parent verification

signal verification_started(quest_id: String, method: String)
signal verification_progress(quest_id: String, progress: float)  # 0.0 to 1.0
signal verification_completed(quest_id: String, success: bool)
signal verification_timeout(quest_id: String)
signal parent_approval_requested(quest_id: String, quest_name: String)
signal parent_approval_received(quest_id: String, approved: bool)

const VERIFICATION_METHODS := ["none", "motion", "timer", "camera", "audio", "hardware", "parent"]

# Active verifications: quest_id -> VerificationState
var active_verifications: Dictionary = {}

# Reference to Home Assistant connector
var ha_connector: HAConnector = null

# Parent approval codes (in production, these would be more secure)
var parent_codes: Array[String] = ["1234", "2580", "0000"]


class VerificationState:
	var quest_id: String
	var method: String
	var quest: Resource
	var start_time: float
	var timeout: float
	var timer: Timer
	var progress: float = 0.0
	var sensor_id: String = ""
	var required_hardware: Array = []
	var is_active: bool = true

	func _init(q: Resource) -> void:
		quest = q
		quest_id = q.quest_id
		method = q.verification_method
		timeout = q.verification_timeout
		sensor_id = q.ha_sensor
		required_hardware = Array(q.requires_hardware)
		start_time = Time.get_unix_time_from_system()


func _ready() -> void:
	# Try to find HAConnector in the tree or as autoload
	ha_connector = _find_ha_connector()

	if ha_connector:
		ha_connector.verification_received.connect(_on_ha_verification_received)
		ha_connector.motion_detected.connect(_on_motion_detected)
		print("[QuestVerification] Connected to HAConnector")
	else:
		print("[QuestVerification] HAConnector not found - smart home verification disabled")


func _find_ha_connector() -> HAConnector:
	# Check if it's an autoload
	if has_node("/root/HAConnector"):
		return get_node("/root/HAConnector")

	# Check parent tree
	var parent := get_parent()
	while parent:
		if parent is HAConnector:
			return parent
		for child in parent.get_children():
			if child is HAConnector:
				return child
		parent = parent.get_parent()

	return null


## Start verification for a quest based on its verification_method
func start_verification(quest: Resource) -> bool:
	if not quest:
		push_error("[QuestVerification] Cannot start verification: null quest")
		return false

	var quest_id: String = quest.quest_id
	var method: String = quest.verification_method

	if method == "none":
		# No verification needed, auto-complete
		verification_completed.emit(quest_id, true)
		return true

	if method not in VERIFICATION_METHODS:
		push_warning("[QuestVerification] Unknown verification method: %s" % method)
		verification_completed.emit(quest_id, true)
		return true

	# Check if already verifying
	if quest_id in active_verifications:
		push_warning("[QuestVerification] Already verifying quest: %s" % quest_id)
		return false

	# Create verification state
	var state := VerificationState.new(quest)
	active_verifications[quest_id] = state

	verification_started.emit(quest_id, method)
	print("[QuestVerification] Starting %s verification for %s" % [method, quest_id])

	# Start appropriate verification
	match method:
		"motion":
			return _start_motion_verification(state)
		"timer":
			return _start_timer_verification(state)
		"camera":
			return _start_camera_verification(state)
		"audio":
			return _start_audio_verification(state)
		"hardware":
			return _start_hardware_verification(state)
		"parent":
			return _start_parent_verification(state)

	return false


## Cancel active verification for a quest
func cancel_verification(quest_id: String) -> void:
	if quest_id not in active_verifications:
		return

	var state: VerificationState = active_verifications[quest_id]
	state.is_active = false

	if state.timer and is_instance_valid(state.timer):
		state.timer.stop()
		state.timer.queue_free()

	active_verifications.erase(quest_id)
	print("[QuestVerification] Cancelled verification for %s" % quest_id)


## Check if a quest is currently being verified
func is_verifying(quest_id: String) -> bool:
	return quest_id in active_verifications


## Get verification progress (0.0 to 1.0)
func get_progress(quest_id: String) -> float:
	if quest_id not in active_verifications:
		return 0.0
	return active_verifications[quest_id].progress


# === MOTION SENSOR VERIFICATION ===

func check_motion_sensor(sensor_id: String = "") -> bool:
	"""Check if motion sensor is available and connected"""
	if not ha_connector:
		return false

	if not ha_connector.is_connected:
		return false

	# In real implementation, query HA for sensor state
	return true


func _start_motion_verification(state: VerificationState) -> bool:
	if not ha_connector:
		push_warning("[QuestVerification] No HAConnector for motion verification")
		# Fallback: auto-approve after short delay
		_create_fallback_timer(state, 3.0)
		return true

	var sensor_id: String = state.sensor_id
	if sensor_id.is_empty():
		# Default sensor based on quest category
		sensor_id = _get_default_sensor(state.quest)

	# Request motion verification from HA
	ha_connector.request_motion_verification(state.quest_id, sensor_id, state.timeout)

	# Create timeout timer
	_create_timeout_timer(state)

	print("[QuestVerification] Waiting for motion on sensor: %s" % sensor_id)
	return true


func _get_default_sensor(quest: Resource) -> String:
	# Return default sensor based on quest category
	var category: String = quest.category
	match category:
		"SC":  # Self-Care & Hygiene
			return "binary_sensor.bathroom_motion"
		"HS":  # Household Skills
			return "binary_sensor.bedroom_motion"
		"PF", "GM", "YM":  # Physical activities
			return "binary_sensor.living_room_motion"
		_:
			return "binary_sensor.house_motion"


# === TIMER VERIFICATION ===

func start_timer_verification(quest_id: String, duration: float = 0.0) -> bool:
	"""Start or continue timer verification for a quest"""
	if quest_id not in active_verifications:
		push_warning("[QuestVerification] Quest %s not in active verifications" % quest_id)
		return false

	var state: VerificationState = active_verifications[quest_id]
	if duration <= 0.0:
		duration = state.timeout

	# Create progress timer
	var progress_timer := Timer.new()
	add_child(progress_timer)
	progress_timer.wait_time = 0.5  # Update every 0.5 seconds
	progress_timer.timeout.connect(_on_timer_progress.bind(quest_id, duration))
	progress_timer.start()

	state.timer = progress_timer
	print("[QuestVerification] Timer started: %.1f seconds" % duration)
	return true


func _start_timer_verification(state: VerificationState) -> bool:
	return start_timer_verification(state.quest_id, state.timeout)


func _on_timer_progress(quest_id: String, total_duration: float) -> void:
	if quest_id not in active_verifications:
		return

	var state: VerificationState = active_verifications[quest_id]
	if not state.is_active:
		return

	var elapsed := Time.get_unix_time_from_system() - state.start_time
	state.progress = clampf(elapsed / total_duration, 0.0, 1.0)

	verification_progress.emit(quest_id, state.progress)

	if state.progress >= 1.0:
		_complete_verification(quest_id, true)


# === CAMERA VERIFICATION ===

func _start_camera_verification(state: VerificationState) -> bool:
	# Check if camera is available
	if ha_connector:
		var hw_check := ha_connector.check_hardware_available(["webcam"])
		if not hw_check.available:
			push_warning("[QuestVerification] Camera not available")
			# Fallback to parent verification
			return _start_parent_verification(state)

	# In full implementation: capture photo, analyze with ML
	# For now: use timer with parent confirmation
	_create_timeout_timer(state)

	# Request parent to confirm they see child doing activity
	parent_approval_requested.emit(state.quest_id, state.quest.quest_name)
	print("[QuestVerification] Camera verification - requesting parent confirmation")
	return true


# === AUDIO VERIFICATION ===

func _start_audio_verification(state: VerificationState) -> bool:
	# Check if microphone is available
	if ha_connector:
		var hw_check := ha_connector.check_hardware_available(["microphone"])
		if not hw_check.available:
			push_warning("[QuestVerification] Microphone not available")
			# Fallback to timer verification
			return _start_timer_verification(state)

	# In full implementation: capture audio, analyze with speech-to-text
	# For now: use timer verification
	print("[QuestVerification] Audio verification - using timer fallback")
	return _start_timer_verification(state)


# === HARDWARE VERIFICATION ===

func _start_hardware_verification(state: VerificationState) -> bool:
	if not ha_connector:
		push_warning("[QuestVerification] No HAConnector for hardware verification")
		return _start_timer_verification(state)

	var hw_check := ha_connector.check_hardware_available(state.required_hardware)
	if not hw_check.available:
		push_warning("[QuestVerification] Missing hardware: %s" % str(hw_check.missing))
		# Fallback to parent verification
		return _start_parent_verification(state)

	# Hardware is available - depends on the type
	for hw in state.required_hardware:
		match hw:
			"wii":
				# Wii controller - use motion data from controller
				_create_timeout_timer(state)
				print("[QuestVerification] Wii controller verification started")
			"motion_sensor":
				# Use motion sensor verification
				return _start_motion_verification(state)
			_:
				print("[QuestVerification] Unknown hardware: %s" % hw)

	return true


# === PARENT VERIFICATION ===

func request_parent_approval(quest_id: String) -> bool:
	"""Request parent approval for a quest completion"""
	if quest_id not in active_verifications:
		# Create a quick verification state for parent approval
		var quest = QuestManager.get_quest(quest_id) if has_node("/root/QuestManager") else null
		if quest:
			var state := VerificationState.new(quest)
			state.method = "parent"
			active_verifications[quest_id] = state

	if quest_id in active_verifications:
		var state: VerificationState = active_verifications[quest_id]
		parent_approval_requested.emit(quest_id, state.quest.quest_name)
		_create_timeout_timer(state)
		print("[QuestVerification] Parent approval requested for %s" % quest_id)
		return true

	return false


func _start_parent_verification(state: VerificationState) -> bool:
	parent_approval_requested.emit(state.quest_id, state.quest.quest_name)
	_create_timeout_timer(state)

	# Notify via Home Assistant if connected
	if ha_connector:
		ha_connector.announce("Ezra needs parent approval for quest: %s" % state.quest.quest_name)

	print("[QuestVerification] Parent verification requested for %s" % state.quest_id)
	return true


## Submit parent approval code
func submit_parent_code(quest_id: String, code: String) -> bool:
	if quest_id not in active_verifications:
		return false

	var is_valid := code in parent_codes
	if is_valid:
		parent_approval_received.emit(quest_id, true)
		_complete_verification(quest_id, true)
	else:
		print("[QuestVerification] Invalid parent code for %s" % quest_id)

	return is_valid


## Direct parent approval (from UI button with parent present)
func approve_parent_verification(quest_id: String) -> void:
	if quest_id not in active_verifications:
		return

	parent_approval_received.emit(quest_id, true)
	_complete_verification(quest_id, true)


## Parent rejection
func reject_parent_verification(quest_id: String) -> void:
	if quest_id not in active_verifications:
		return

	parent_approval_received.emit(quest_id, false)
	_complete_verification(quest_id, false)


# === INTERNAL HELPERS ===

func _create_timeout_timer(state: VerificationState) -> void:
	var timer := Timer.new()
	add_child(timer)
	timer.wait_time = state.timeout
	timer.one_shot = true
	timer.timeout.connect(_on_verification_timeout.bind(state.quest_id))
	timer.start()
	state.timer = timer


func _create_fallback_timer(state: VerificationState, delay: float) -> void:
	var timer := Timer.new()
	add_child(timer)
	timer.wait_time = delay
	timer.one_shot = true
	timer.timeout.connect(_on_fallback_complete.bind(state.quest_id))
	timer.start()
	state.timer = timer


func _on_fallback_complete(quest_id: String) -> void:
	_complete_verification(quest_id, true)


func _on_verification_timeout(quest_id: String) -> void:
	if quest_id not in active_verifications:
		return

	var state: VerificationState = active_verifications[quest_id]
	if not state.is_active:
		return

	verification_timeout.emit(quest_id)
	print("[QuestVerification] Verification timeout for %s" % quest_id)

	# Timeout doesn't necessarily mean failure - depends on method
	match state.method:
		"timer":
			# Timer completion means success
			_complete_verification(quest_id, true)
		"motion", "parent":
			# These require action - timeout means incomplete
			_complete_verification(quest_id, false)
		_:
			# Default: treat as success (lenient for kids)
			_complete_verification(quest_id, true)


func _complete_verification(quest_id: String, success: bool) -> void:
	if quest_id not in active_verifications:
		return

	var state: VerificationState = active_verifications[quest_id]
	state.is_active = false

	# Cleanup timer
	if state.timer and is_instance_valid(state.timer):
		state.timer.stop()
		state.timer.queue_free()

	active_verifications.erase(quest_id)

	verification_completed.emit(quest_id, success)
	print("[QuestVerification] Verification %s for %s" % ["succeeded" if success else "failed", quest_id])

	# Notify HA of result
	if ha_connector and success:
		ha_connector.celebrate("normal")


# === HA CONNECTOR CALLBACKS ===

func _on_ha_verification_received(quest_id: String, success: bool) -> void:
	if quest_id in active_verifications:
		_complete_verification(quest_id, success)


func _on_motion_detected(sensor_id: String) -> void:
	# Check if any active verification is waiting for this sensor
	for quest_id in active_verifications:
		var state: VerificationState = active_verifications[quest_id]
		if state.method == "motion" and (state.sensor_id == sensor_id or state.sensor_id.is_empty()):
			_complete_verification(quest_id, true)
			break


# === UTILITY METHODS ===

## Get all supported verification methods
func get_supported_methods() -> Array[String]:
	var methods: Array[String] = []
	methods.assign(VERIFICATION_METHODS)
	return methods


## Check if a specific verification method is available
func is_method_available(method: String) -> bool:
	match method:
		"none", "timer", "parent":
			return true
		"motion", "hardware":
			return ha_connector != null and ha_connector.is_connected
		"camera":
			if ha_connector:
				return ha_connector.check_hardware_available(["webcam"]).available
			return false
		"audio":
			if ha_connector:
				return ha_connector.check_hardware_available(["microphone"]).available
			return false
	return false


## Get status of all active verifications
func get_active_verification_status() -> Dictionary:
	var status := {}
	for quest_id in active_verifications:
		var state: VerificationState = active_verifications[quest_id]
		status[quest_id] = {
			"method": state.method,
			"progress": state.progress,
			"elapsed": Time.get_unix_time_from_system() - state.start_time,
			"timeout": state.timeout
		}
	return status
