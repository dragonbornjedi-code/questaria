extends Control
class_name EnergyMonitorPanel
## Energy Monitor Panel UI for Questaria
## Provides detailed energy consumption monitoring and optimization

signal back_to_dashboard
signal optimization_applied(suggestion: Dictionary)

@onready var usage_value: Label = $MainContainer/ContentContainer/LeftPanel/CurrentUsagePanel/CurrentUsageContainer/UsageValue
@onready var usage_trend: Label = $MainContainer/ContentContainer/LeftPanel/CurrentUsagePanel/CurrentUsageContainer/UsageTrend
@onready var cost_estimate: Label = $MainContainer/ContentContainer/LeftPanel/CurrentUsagePanel/CurrentUsageContainer/CostEstimate
@onready var device_list: VBoxContainer = $MainContainer/ContentContainer/LeftPanel/DeviceBreakdownPanel/DeviceBreakdownContainer/DeviceList/DeviceListContainer
@onready var optimization_list: VBoxContainer = $MainContainer/ContentContainer/RightPanel/OptimizationPanel/OptimizationContainer/OptimizationList/OptimizationListContainer
@onready var goals_list: VBoxContainer = $MainContainer/ContentContainer/RightPanel/GoalsPanel/GoalsContainer/GoalsList/GoalsListContainer
@onready var back_button: Button = $MainContainer/Header/HeaderContainer/BackButton

var energy_monitor: EnergyMonitor
var device_entries: Dictionary = {}
var optimization_entries: Dictionary = {}
var goal_entries: Dictionary = {}

func _ready() -> void:
	_initialize_energy_monitor()
	_connect_signals()
	refresh_display()

func _initialize_energy_monitor() -> void:
	energy_monitor = EnergyMonitor.new()
	add_child(energy_monitor)

func _connect_signals() -> void:
	back_button.pressed.connect(func(): back_to_dashboard.emit())
	
	if energy_monitor:
		energy_monitor.energy_consumption_updated.connect(_on_consumption_updated)
		energy_monitor.energy_optimization_suggestion.connect(_on_optimization_suggestion)
		energy_monitor.energy_goal_progress.connect(_on_goal_progress)

func refresh_display() -> void:
	_update_current_usage()
	_update_device_breakdown()
	_update_optimization_suggestions()
	_update_energy_goals()

func _update_current_usage() -> void:
	if not energy_monitor:
		return
	
	var current_usage = energy_monitor.get_current_consumption()
	var report = energy_monitor.get_energy_report()
	
	usage_value.text = str(int(current_usage)) + " W"
	
	# Update trend
	var trend = report.get("consumption_trend", "stable")
	match trend:
		"increasing":
			usage_trend.text = "Increasing"
			usage_trend.modulate = Color.RED
		"decreasing":
			usage_trend.text = "Decreasing"
			usage_trend.modulate = Color.GREEN
		_:
			usage_trend.text = "Stable"
			usage_trend.modulate = Color(0.7, 0.7, 0.8, 1)
	
	# Update cost estimate
	var monthly_cost = report.get("estimated_monthly_cost", 0.0)
	cost_estimate.text = "Est. Monthly: $" + str(snapped(monthly_cost, 0.01))

func _update_device_breakdown() -> void:
	# Clear existing entries
	for child in device_list.get_children():
		child.queue_free()
	device_entries.clear()
	
	if not energy_monitor:
		return
	
	var devices = SmartHome.smart_home_manager.devices
	var breakdown = energy_monitor.get_device_consumption
	
	# Sort devices by consumption
	var sorted_devices = []
	for device_id in devices:
		var consumption = breakdown.get(device_id, 0.0)
		if consumption > 0:
			sorted_devices.append([device_id, consumption])
	
	sorted_devices.sort_custom(func(a, b): return a[1] > b[1])
	
	# Create device entries
	for device_data in sorted_devices:
		var device_id = device_data[0]
		var consumption = device_data[1]
		var device = devices[device_id]
		var device_name = device.get("name", device_id)
		var device_type = device.get("type", "")
		
		var entry = _create_device_entry(device_id, device_name, device_type, consumption)
		device_list.add_child(entry)
		device_entries[device_id] = entry

func _create_device_entry(device_id: String, device_name: String, device_type: String, consumption: float) -> Panel:
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(0, 60)
	
	var container = HBoxContainer.new()
	panel.add_child(container)
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.offset_left = 15
	container.offset_top = 10
	container.offset_right = -15
	container.offset_bottom = -10
	
	# Device icon/type
	var type_label = Label.new()
	type_label.text = _get_device_icon(device_type)
	type_label.custom_minimum_size = Vector2(40, 0)
	container.add_child(type_label)
	
	# Device name
	var name_label = Label.new()
	name_label.text = device_name
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.add_child(name_label)
	
	# Consumption
	var consumption_label = Label.new()
	consumption_label.text = str(int(consumption)) + " W"
	consumption_label.custom_minimum_size = Vector2(80, 0)
	consumption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	container.add_child(consumption_label)
	
	# Percentage
	var total = energy_monitor.get_current_consumption()
	var percentage = (consumption / total * 100.0) if total > 0 else 0.0
	var percentage_label = Label.new()
	percentage_label.text = str(snapped(percentage, 1)) + "%"
	percentage_label.custom_minimum_size = Vector2(50, 0)
	percentage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	container.add_child(percentage_label)
	
	return panel

func _get_device_icon(device_type: String) -> String:
	match device_type:
		"light":
			return "Light"
		"climate":
			return "Climate"
		"media_player":
			return "Media"
		"lock":
			return "Lock"
		"camera":
			return "Camera"
		"sensor":
			return "Sensor"
		"switch":
			return "Switch"
		_:
			return "Device"

func _update_optimization_suggestions() -> void:
	# Clear existing entries
	for child in optimization_list.get_children():
		child.queue_free()
	optimization_entries.clear()
	
	if not energy_monitor:
		return
	
	var suggestions = energy_monitor.get_optimization_suggestions()
	
	for suggestion in suggestions:
		var entry = _create_optimization_entry(suggestion)
		optimization_list.add_child(entry)
		optimization_entries[suggestion] = entry

func _create_optimization_entry(suggestion: Dictionary) -> Panel:
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(0, 100)
	
	var container = VBoxContainer.new()
	panel.add_child(container)
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.offset_left = 15
	container.offset_top = 10
	container.offset_right = -15
	container.offset_bottom = -10
	
	# Title
	var title_label = Label.new()
	title_label.text = suggestion.get("title", "Optimization Suggestion")
	title_label.add_theme_font_size_override("font_size", 14)
	container.add_child(title_label)
	
	# Description
	var desc_label = Label.new()
	desc_label.text = suggestion.get("description", "")
	desc_label.modulate = Color(0.7, 0.7, 0.8, 1)
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	container.add_child(desc_label)
	
	# Potential savings and action
	var action_container = HBoxContainer.new()
	container.add_child(action_container)
	
	var savings_label = Label.new()
	var savings = suggestion.get("potential_savings", 0.0)
	savings_label.text = "Save: " + str(int(savings)) + " W"
	savings_label.modulate = Color.GREEN
	action_container.add_child(savings_label)
	
	var apply_button = Button.new()
	apply_button.text = "Apply"
	apply_button.pressed.connect(func(): _apply_optimization(suggestion))
	action_container.add_child(apply_button)
	
	# Priority color coding
	var priority = suggestion.get("priority", "medium")
	match priority:
		"high":
			panel.modulate = Color(1.0, 0.8, 0.8, 1.0)
		"medium":
			panel.modulate = Color(1.0, 1.0, 0.8, 1.0)
		"low":
			panel.modulate = Color(0.8, 1.0, 0.8, 1.0)
	
	return panel

func _update_energy_goals() -> void:
	# Clear existing entries
	for child in goals_list.get_children():
		child.queue_free()
	goal_entries.clear()
	
	if not energy_monitor:
		return
	
	var goals = energy_monitor.get_energy_goals()
	
	for goal_name in goals:
		var goal = goals[goal_name]
		var entry = _create_goal_entry(goal_name, goal)
		goals_list.add_child(entry)
		goal_entries[goal_name] = entry

func _create_goal_entry(goal_name: String, goal: Dictionary) -> Panel:
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(0, 80)
	
	var container = VBoxContainer.new()
	panel.add_child(container)
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.offset_left = 15
	container.offset_top = 10
	container.offset_right = -15
	container.offset_bottom = -10
	
	# Goal name
	var name_label = Label.new()
	name_label.text = goal_name.replace("_", " ").capitalize()
	name_label.add_theme_font_size_override("font_size", 14)
	container.add_child(name_label)
	
	# Progress
	var progress_container = HBoxContainer.new()
	container.add_child(progress_container)
	
	var progress_bar = ProgressBar.new()
	progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	progress_container.add_child(progress_bar)
	
	var progress_label = Label.new()
	progress_label.custom_minimum_size = Vector2(60, 0)
	progress_container.add_child(progress_label)
	
	# Calculate progress
	var target = goal.get("target", 0.0)
	var period = goal.get("period", "daily")
	var current = _calculate_goal_progress(period, target)
	var progress = (current / target * 100.0) if target > 0 else 0.0
	
	progress_bar.value = min(progress, 100.0)
	progress_label.text = str(snapped(progress, 1)) + "%"
	
	# Color code based on progress
	if progress > 90:
		progress_bar.modulate = Color.RED
	elif progress > 75:
		progress_bar.modulate = Color.YELLOW
	else:
		progress_bar.modulate = Color.GREEN
	
	return panel

func _calculate_goal_progress(period: String, target: float) -> float:
	# This would calculate actual progress based on historical data
	# For now, return a simulated value
	match period:
		"daily":
			return energy_monitor.get_current_consumption() * 24  # Rough estimate
		"monthly":
			return energy_monitor.get_current_consumption() * 24 * 30
		_:
			return energy_monitor.get_current_consumption() * 24

func _apply_optimization(suggestion: Dictionary) -> void:
	if not energy_monitor:
		return
	
	var success = energy_monitor.apply_optimization_suggestion(suggestion)
	
	if success:
		optimization_applied.emit(suggestion)
		refresh_display()

# Signal handlers
func _on_consumption_updated(total_consumption: float, device_breakdown: Dictionary) -> void:
	_update_current_usage()
	_update_device_breakdown()

func _on_optimization_suggestion(suggestion: Dictionary) -> void:
	_update_optimization_suggestions()

func _on_goal_progress(goal: String, current: float, target: float) -> void:
	_update_energy_goals()

# Public methods
func set_monitoring_interval(interval: float) -> void:
	if energy_monitor:
		energy_monitor.monitoring_interval = interval

func enable_optimization(enabled: bool) -> void:
	if energy_monitor:
		energy_monitor.enable_optimization = enabled

func enable_alerts(enabled: bool) -> void:
	if energy_monitor:
		energy_monitor.enable_alerts = enabled

func get_energy_report() -> Dictionary:
	if energy_monitor:
		return energy_monitor.get_energy_report()
	return {}

func export_energy_data() -> Dictionary:
	if energy_monitor:
		return {
			"current_consumption": energy_monitor.get_current_consumption(),
			"consumption_history": energy_monitor.get_consumption_history(),
			"device_breakdown": energy_monitor.energy_data.get("device_breakdown", {}),
			"optimization_suggestions": energy_monitor.get_optimization_suggestions(),
			"energy_goals": energy_monitor.get_energy_goals(),
			"report": energy_monitor.get_energy_report()
		}
	return {}
