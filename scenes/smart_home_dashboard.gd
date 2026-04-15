extends Control
class_name SmartHomeDashboard
## Smart Home Dashboard UI for Questaria
## Provides visual control over all smart home devices and automations

signal device_control_requested(device_id: String, action: String, value: Variant)
signal scene_activated(scene_name: String)
automation_panel_requested
settings_panel_requested
energy_panel_requested

@onready var device_grid: GridContainer = $MainContainer/LeftPanel/DeviceGrid
@onready var scenes_list: VBoxContainer = $MainContainer/RightPanel/ScenesPanel/ScenesContainer/ScenesList
@onready var voice_button: Button = $MainContainer/RightPanel/VoicePanel/VoiceContainer/VoiceButton
@onready var voice_status: Label = $MainContainer/RightPanel/VoicePanel/VoiceContainer/VoiceStatus
@onready var voice_text: Label = $MainContainer/RightPanel/VoicePanel/VoiceContainer/VoiceText
@onready var status_indicator: ColorRect = $MainContainer/LeftPanel/Header/HeaderContainer/StatusIndicator
@onready var status_label: Label = $MainContainer/LeftPanel/Header/HeaderContainer/StatusLabel
@onready var bottom_status: Label = $BottomPanel/BottomContainer/StatusLabel

var device_cards: Dictionary = {}
var scene_buttons: Dictionary = {}
var is_listening: bool = false
var voice_recording_timer: Timer

func _ready() -> void:
	_create_voice_timer()
	_setup_device_cards()
	_setup_scene_buttons()
	_connect_signals()
	_update_status()

func _create_voice_timer() -> void:
	voice_recording_timer = Timer.new()
	voice_recording_timer.wait_time = 5.0
	voice_recording_timer.timeout.connect(_on_voice_timeout)
	add_child(voice_recording_timer)

func _setup_device_cards() -> void:
	# Clear existing cards
	for child in device_grid.get_children():
		child.queue_free()
	device_cards.clear()
	
	# Create device cards for each device type
	var devices = SmartHome.smart_home_manager.devices
	
	for device_id in devices:
		var device = devices[device_id]
		_create_device_card(device_id, device)

func _create_device_card(device_id: String, device: Dictionary) -> void:
	var card = Panel.new()
	card.custom_minimum_size = Vector2(200, 150)
	
	var container = VBoxContainer.new()
	container.name = "Container"
	card.add_child(container)
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.offset_left = 15
	container.offset_top = 15
	container.offset_right = -15
	container.offset_bottom = -15
	
	# Device name
	var name_label = Label.new()
	name_label.text = device.get("name", device_id)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	container.add_child(name_label)
	
	# Device type
	var type_label = Label.new()
	type_label.text = device.get("type", "Unknown").capitalize()
	type_label.modulate = Color(0.7, 0.7, 0.8, 1)
	type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	container.add_child(type_label)
	
	# Device-specific controls
	var device_type = device.get("type", "")
	match device_type:
		"light":
			_create_light_controls(container, device_id, device)
		"climate":
			_create_climate_controls(container, device_id, device)
		"lock":
			_create_lock_controls(container, device_id, device)
		"media_player":
			_create_media_controls(container, device_id, device)
		"switch":
			_create_switch_controls(container, device_id, device)
		_:
			_create_generic_controls(container, device_id, device)
	
	device_grid.add_child(card)
	device_cards[device_id] = card

func _create_light_controls(container: VBoxContainer, device_id: String, device: Dictionary) -> void:
	# Power toggle
	var power_toggle = CheckBox.new()
	power_toggle.text = "Power"
	power_toggle.toggle_mode = true
	power_toggle.toggled.connect(_on_light_power_toggled.bind(device_id))
	container.add_child(power_toggle)
	
	# Brightness slider
	var brightness_slider = HSlider.new()
	brightness_slider.min_value = 0
	brightness_slider.max_value = 255
	brightness_slider.value = device.state.get("brightness", 255)
	brightness_slider.value_changed.connect(_on_brightness_changed.bind(device_id))
	container.add_child(brightness_slider)
	
	# Color picker (if supported)
	if "color" in device.get("capabilities", []):
		var color_button = Button.new()
		color_button.text = "Color"
		color_button.pressed.connect(_on_color_button_pressed.bind(device_id))
		container.add_child(color_button)

func _create_climate_controls(container: VBoxContainer, device_id: String, device: Dictionary) -> void:
	# Temperature display
	var temp_label = Label.new()
	temp_label.text = str(device.state.get("temperature", 72)) + "°F"
	temp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	container.add_child(temp_label)
	
	# Temperature slider
	var temp_slider = HSlider.new()
	temp_slider.min_value = 60
	temp_slider.max_value = 85
	temp_slider.value = device.state.get("target_temperature", 72)
	temp_slider.value_changed.connect(_on_temperature_changed.bind(device_id))
	container.add_child(temp_slider)
	
	# Mode buttons
	var mode_container = HBoxContainer.new()
	container.add_child(mode_container)
	
	var heat_button = Button.new()
	heat_button.text = "Heat"
	heat_button.pressed.connect(_on_climate_mode_changed.bind(device_id, "heat"))
	mode_container.add_child(heat_button)
	
	var cool_button = Button.new()
	cool_button.text = "Cool"
	cool_button.pressed.connect(_on_climate_mode_changed.bind(device_id, "cool"))
	mode_container.add_child(cool_button)

func _create_lock_controls(container: VBoxContainer, device_id: String, device: Dictionary) -> void:
	var lock_button = Button.new()
	var is_locked = device.state.get("locked", true)
	lock_button.text = "Locked" if is_locked else "Unlocked"
	lock_button.pressed.connect(_on_lock_toggled.bind(device_id))
	container.add_child(lock_button)
	
	# Battery indicator
	if "battery" in device.state:
		var battery_label = Label.new()
		battery_label.text = "Battery: " + str(device.state.battery) + "%"
		battery_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		container.add_child(battery_label)

func _create_media_controls(container: VBoxContainer, device_id: String, device: Dictionary) -> void:
	# Power toggle
	var power_toggle = CheckBox.new()
	power_toggle.text = "Power"
	power_toggle.toggle_mode = true
	power_toggle.button_pressed = device.state.get("on", false)
	power_toggle.toggled.connect(_on_media_power_toggled.bind(device_id))
	container.add_child(power_toggle)
	
	# Volume slider
	var volume_slider = HSlider.new()
	volume_slider.min_value = 0
	volume_slider.max_value = 1.0
	volume_slider.value = device.state.get("volume", 0.5)
	volume_slider.value_changed.connect(_on_volume_changed.bind(device_id))
	container.add_child(volume_slider)
	
	# Playback controls
	var playback_container = HBoxContainer.new()
	container.add_child(playback_container)
	
	var play_button = Button.new()
	play_button.text = "Play"
	play_button.pressed.connect(_on_playback_control.bind(device_id, "play"))
	playback_container.add_child(play_button)
	
	var stop_button = Button.new()
	stop_button.text = "Stop"
	stop_button.pressed.connect(_on_playback_control.bind(device_id, "stop"))
	playback_container.add_child(stop_button)

func _create_switch_controls(container: VBoxContainer, device_id: String, device: Dictionary) -> void:
	var switch_toggle = CheckBox.new()
	switch_toggle.text = "Power"
	switch_toggle.toggle_mode = true
	switch_toggle.button_pressed = device.state.get("on", false)
	switch_toggle.toggled.connect(_on_switch_toggled.bind(device_id))
	container.add_child(switch_toggle)

func _create_generic_controls(container: VBoxContainer, device_id: String, device: Dictionary) -> void:
	var info_label = Label.new()
	info_label.text = "Device controls not implemented"
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	container.add_child(info_label)

func _setup_scene_buttons() -> void:
	# Clear existing buttons
	for child in scenes_list.get_children():
		child.queue_free()
	scene_buttons.clear()
	
	# Create buttons for each scene
	var scenes = SmartHome.smart_home_manager.scenes
	
	for scene_name in scenes:
		var scene = scenes[scene_name]
		var button = Button.new()
		button.text = scene.get("name", scene_name)
		button.pressed.connect(_on_scene_button_pressed.bind(scene_name))
		scenes_list.add_child(button)
		scene_buttons[scene_name] = button

func _connect_signals() -> void:
	# Connect to SmartHome signals
	if SmartHome.smart_home_manager:
		SmartHome.smart_home_manager.device_state_changed.connect(_on_device_state_changed)
		SmartHome.smart_home_manager.scene_activated.connect(_on_scene_activated)
		SmartHome.smart_home_manager.voice_command_received.connect(_on_voice_command_received)
	
	# Connect bottom panel buttons
	$BottomPanel/BottomContainer/AutomationsButton.pressed.connect(func(): automation_panel_requested.emit())
	$BottomPanel/BottomContainer/SettingsButton.pressed.connect(func(): settings_panel_requested.emit())
	$BottomPanel/BottomContainer/EnergyButton.pressed.connect(func(): energy_panel_requested.emit())

func _update_status() -> void:
	# Update connection status
	var is_connected = SmartHome.smart_home_manager != null
	if is_connected:
		status_indicator.color = Color.GREEN
		status_label.text = "Connected"
	else:
		status_indicator.color = Color.RED
		status_label.text = "Disconnected"
	
	# Update bottom status
	var device_count = SmartHome.smart_home_manager.get_device_count() if is_connected else 0
	var automation_count = SmartHome.smart_home_manager.get_active_automations().size() if is_connected else 0
	bottom_status.text = str(device_count) + " devices online | " + str(automation_count) + " automations active"

# Device control callbacks
func _on_light_power_toggled(device_id: String, pressed: bool) -> void:
	device_control_requested.emit(device_id, "power", pressed)

func _on_brightness_changed(device_id: String, value: float) -> void:
	device_control_requested.emit(device_id, "brightness", int(value))

func _on_color_button_pressed(device_id: String) -> void:
	# Open color picker dialog
	device_control_requested.emit(device_id, "color_picker", null)

func _on_temperature_changed(device_id: String, value: float) -> void:
	device_control_requested.emit(device_id, "temperature", int(value))

func _on_climate_mode_changed(device_id: String, mode: String) -> void:
	device_control_requested.emit(device_id, "mode", mode)

func _on_lock_toggled(device_id: String) -> void:
	var current_state = SmartHome.get_device_state(device_id)
	var is_locked = current_state.get("locked", true)
	device_control_requested.emit(device_id, "lock", not is_locked)

func _on_media_power_toggled(device_id: String, pressed: bool) -> void:
	device_control_requested.emit(device_id, "power", pressed)

func _on_volume_changed(device_id: String, value: float) -> void:
	device_control_requested.emit(device_id, "volume", value)

func _on_playback_control(device_id: String, action: String) -> void:
	device_control_requested.emit(device_id, "playback", action)

func _on_switch_toggled(device_id: String, pressed: bool) -> void:
	device_control_requested.emit(device_id, "power", pressed)

# Scene callbacks
func _on_scene_button_pressed(scene_name: String) -> void:
	scene_activated.emit(scene_name)

# Voice control callbacks
func _on_voice_button_pressed() -> void:
	if is_listening:
		_stop_listening()
	else:
		_start_listening()

func _start_listening() -> void:
	is_listening = true
	voice_button.text = "Stop Listening"
	voice_status.text = "Listening..."
	voice_status.modulate = Color.RED
	voice_text.text = ""
	
	# Start voice recording
	if SmartHome.get_faster_whisper():
		SmartHome.get_faster_whisper().start_real_time_transcription()
	
	# Start timeout timer
	voice_recording_timer.start()

func _stop_listening() -> void:
	is_listening = false
	voice_button.text = "Start Listening"
	voice_status.text = "Processing..."
	voice_status.modulate = Color.YELLOW
	
	# Stop voice recording
	if SmartHome.get_faster_whisper():
		SmartHome.get_faster_whisper().stop_real_time_transcription()
	
	# Stop timeout timer
	voice_recording_timer.stop()

func _on_voice_timeout() -> void:
	if is_listening:
		_stop_listening()
		voice_status.text = "Timeout"
		voice_status.modulate = Color.ORANGE

func _on_voice_command_received(command: String, confidence: float) -> void:
	if is_listening:
		voice_text.text = command
		voice_status.text = "Command: " + str(int(confidence * 100)) + "%"
		voice_status.modulate = Color.GREEN
		
		# Reset after delay
		await get_tree().create_timer(3.0).timeout
		if not is_listening:
			voice_text.text = ""
			voice_status.text = "Ready"
			voice_status.modulate = Color(0.5, 1.0, 0.5, 1)

# SmartHome signal callbacks
func _on_device_state_changed(device_id: String, state: Dictionary) -> void:
	# Update device card if it exists
	if device_cards.has(device_id):
		_update_device_card(device_id, state)

func _on_scene_activated(scene_name: String) -> void:
	# Update scene button appearance
	if scene_buttons.has(scene_name):
		var button = scene_buttons[scene_name]
		button.modulate = Color.GREEN
		
		# Reset after delay
		await get_tree().create_timer(2.0).timeout
		button.modulate = Color.WHITE

func _update_device_card(device_id: String, state: Dictionary) -> void:
	var card = device_cards[device_id]
	var container = card.get_node("Container")
	
	# Update based on device type
	var device = SmartHome.smart_home_manager.devices.get(device_id, {})
	var device_type = device.get("type", "")
	
	match device_type:
		"light":
			_update_light_card(container, state)
		"climate":
			_update_climate_card(container, state)
		"lock":
			_update_lock_card(container, state)
		"media_player":
			_update_media_card(container, state)
		"switch":
			_update_switch_card(container, state)

func _update_light_card(container: VBoxContainer, state: Dictionary) -> void:
	var power_toggle = container.get_child(2) as CheckBox
	if power_toggle:
		power_toggle.button_pressed = state.get("on", false)
	
	var brightness_slider = container.get_child(3) as HSlider
	if brightness_slider:
		brightness_slider.value = state.get("brightness", 255)

func _update_climate_card(container: VBoxContainer, state: Dictionary) -> void:
	var temp_label = container.get_child(2) as Label
	if temp_label:
		temp_label.text = str(state.get("temperature", 72)) + "°F"
	
	var temp_slider = container.get_child(3) as HSlider
	if temp_slider:
		temp_slider.value = state.get("target_temperature", 72)

func _update_lock_card(container: VBoxContainer, state: Dictionary) -> void:
	var lock_button = container.get_child(2) as Button
	if lock_button:
		lock_button.text = "Locked" if state.get("locked", true) else "Unlocked"

func _update_media_card(container: VBoxContainer, state: Dictionary) -> void:
	var power_toggle = container.get_child(2) as CheckBox
	if power_toggle:
		power_toggle.button_pressed = state.get("on", false)
	
	var volume_slider = container.get_child(3) as HSlider
	if volume_slider:
		volume_slider.value = state.get("volume", 0.5)

func _update_switch_card(container: VBoxContainer, state: Dictionary) -> void:
	var switch_toggle = container.get_child(2) as CheckBox
	if switch_toggle:
		switch_toggle.button_pressed = state.get("on", false)

# Public methods
func refresh_devices() -> void:
	_setup_device_cards()
	_update_status()

func refresh_scenes() -> void:
	_setup_scene_buttons()

func show_device_details(device_id: String) -> void:
	# Could open a detailed device view
	pass

func get_selected_device() -> String:
	# Return currently selected device for detailed view
	return ""
