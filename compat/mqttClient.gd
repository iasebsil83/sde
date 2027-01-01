extends Node



# ---------------- GBL DCL ----------------

#cfg
const BROKER_ADR        := "tcp://test.mosquitto.org:1883/"
const SUBSCRIBED_TOPICS := "PIEX/6861/#" # '#' matches all sub-topics






# ---------------- EXE ----------------

#callback
func mqtt_recv(topic, msg):
	print("[DEBUG] MQTT received from topic %s \"%s\"" % [topic, msg])



#ini
func _ready() -> void:
	print("[INFO ] Starting MQTT subscriptions %s from broker %s" % [BROKER_ADR, SUBSCRIBED_TOPICS])
	$MQTT.connect_to_broker(BROKER_ADR)
	$MQTT.subscribe(SUBSCRIBED_TOPICS)
	$MQTT.received_message.connect(mqtt_recv)



#run
func _process(_delta: float) -> void:
	pass
