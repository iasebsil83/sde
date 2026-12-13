extends Node


# -------- GBL DCL --------

#cfg: nwk
const PORT     := 5005
const BIND_ADR := "10.0.0.27" #"192.168.0.110" #to bind all adr, use "0.0.0.0"

#nwk
var udp := PacketPeerUDP.new()






# -------- EXE --------

#ini
func _ready() -> void:
	var err := udp.bind(PORT, BIND_ADR)
	if err != OK:
		push_error("Failed to bind UDP port %d: %s" % [PORT, error_string(err)])
	else:
		print("Listening for UDP packets on %s:%d" % [BIND_ADR, PORT])



#run
func _process(_delta: float) -> void:
	while udp.get_available_packet_count() > 0:
		var msg         := udp.get_packet().get_string_from_utf8()
		var sender_ip   := udp.get_packet_ip()
		var sender_port := udp.get_packet_port()
		if sender_port != PORT:
			print("Received UDP packet from unbound port %d (%d targeted): %s sent %s" % [sender_port, PORT, sender_ip, msg])

		#react from it
		print("Received from %s:%d -> %s" % [sender_ip, sender_port, msg])

func _exit_tree() -> void:
	udp.close()
