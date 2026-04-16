extends Node
## HA Green Node-RED Proxy
## Maintains API compatibility while routing to HA Green's Node-RED addon

signal node_red_connected()
signal node_red_disconnected()
signal message_received(topic: String, payload: Dictionary)
signal flow_triggered(flow_id: String, data: Dictionary)
signal node_red_error(error: String)

@export var node_red_url: String = "ha_green_integration"
@export var auto_reconnect: bool = true
@export var reconnect_interval: float = 5.0

var is_connected: bool = false
var ha_bridge: Node

func _ready() -> void:
	ha_bridge = get_parent().home_assistant

func connect_to_node_red() -> void:
	print("[HAGreenNodeRED] Connecting via HA Green Node-RED addon")
	
	# Route through HA Green's Node-RED service
	if ha_bridge:
		# Subscribe to Node-RED messages via HA Green
		ha_bridge.subscribe_to_node_red_events()
		is_connected = true
		node_red_connected.emit()
		print("[HAGreenNodeRED] Connected via HA Green")
	else:
		node_red_error.emit("HA Green bridge not available")

func trigger_flow(flow_id: String, data: Dictionary = {}) -> void:
	if not is_connected:
		push_error("[HAGreenNodeRED] Not connected to Node-RED")
		return
	
	print("[HAGreenNodeRED] Triggering flow via HA Green: ", flow_id)
	
	# Route flow trigger through HA Green
	if ha_bridge:
		ha_bridge.trigger_node_red_flow(flow_id, data)

func send_game_event(event_type: String, data: Dictionary) -> void:
	if not is_connected:
		push_error("[HAGreenNodeRED] Not connected to Node-RED")
		return
	
	print("[HAGreenNodeRED] Sending game event via HA Green: ", event_type)
	
	# Route game event through HA Green
	if ha_bridge:
		ha_bridge.send_node_red_game_event(event_type, data)

func _on_ha_node_red_message(topic: String, payload: Dictionary) -> void:
	# Forward messages from HA Green to local handlers
	message_received.emit(topic, payload)
	print("[HAGreenNodeRED] Message from HA Green: ", topic)
