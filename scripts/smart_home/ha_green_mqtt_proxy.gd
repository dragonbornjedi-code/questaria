extends Node
## HA Green MQTT Proxy
## Maintains API compatibility while routing to HA Green's MQTT integration

signal broker_connected()
signal broker_disconnected()
signal received_message(topic: String, message: String)
signal message_published(topic: String, message: String)
signal mqtt_error(error: String)

@export var broker_host: String = "100.71.190.76"
@export var broker_port: int = 1883
@export var client_id: String = "questaria_godot"
@export var auto_reconnect: bool = true

var is_connected: bool = false
var ha_bridge: Node

func _ready() -> void:
	ha_bridge = get_parent().home_assistant

func connect_to_broker(broker_url: String) -> void:
	print("[HAGreenMQTT] Connecting via HA Green MQTT integration")
	
	# Route through HA Green's MQTT service
	if ha_bridge:
		# Subscribe to questaria topics via HA Green
		ha_bridge.subscribe_to_mqtt_topic("questaria/#")
		is_connected = true
		broker_connected.emit()
		print("[HAGreenMQTT] Connected via HA Green")
	else:
		mqtt_error.emit("HA Green bridge not available")

func disconnect_from_broker() -> void:
	if is_connected and ha_bridge:
		# Unsubscribe from topics
		ha_bridge.unsubscribe_from_mqtt_topic("questaria/#")
		is_connected = false
		broker_disconnected.emit()
		print("[HAGreenMQTT] Disconnected from HA Green")

func publish(topic: String, message: String) -> void:
	if not is_connected:
		push_error("[HAGreenMQTT] Not connected to broker")
		return
	
	print("[HAGreenMQTT] Publishing via HA Green: ", topic)
	
	# Route publish through HA Green
	if ha_bridge:
		ha_bridge.publish_mqtt_message(topic, message)
		message_published.emit(topic, message)

func subscribe(topic: String) -> void:
	if not is_connected:
		push_error("[HAGreenMQTT] Not connected to broker")
		return
	
	print("[HAGreenMQTT] Subscribing via HA Green: ", topic)
	
	# Route subscription through HA Green
	if ha_bridge:
		ha_bridge.subscribe_to_mqtt_topic(topic)

func unsubscribe(topic: String) -> void:
	if ha_bridge:
		ha_bridge.unsubscribe_from_mqtt_topic(topic)

func _on_ha_mqtt_message(topic: String, message: String) -> void:
	# Forward messages from HA Green to local handlers
	received_message.emit(topic, message)
	print("[HAGreenMQTT] Message from HA Green: ", topic, " - ", message.substr(0, 50))
