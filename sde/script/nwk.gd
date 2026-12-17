extends Node


# -------- GBL DCL --------

#cfg: nwk
const PORT     := 5005
const BIND_ADR := "0.0.0.0" #spc adr or "0.0.0.0" (accept all adr)

#cfg: sensor to input ratio
const FLEX_RAY_EXTEND_RATIO := 0.01
const SLIDE_SCROLL_RATIO    := 0.04

#msg dcp
const MSG__HAND_DIR__MASK    := 0x80
const MSG__SENSOR_ID__MASK   := 0x60
const MSG__SENSOR_ID__BTN    := 0x60
const MSG__SENSOR_ID__SLIDE  := 0x40
const MSG__SENSOR_ID__FLEX   := 0x20
const MSG__SENSOR_ID__MPU    := 0x00
const MSG__VAL__MASK         := ~(MSG__HAND_DIR__MASK & MSG__SENSOR_ID__MASK)

#nwk
var udp                   := PacketPeerUDP.new()
var usersAdr:Array[String] = []






# -------- EXE --------

#ini
func _ready() -> void:
	var err := udp.bind(PORT, BIND_ADR)
	if err != OK:
		push_error("[WARN ] Failed to bind UDP port %d: %s" % [PORT, error_string(err)])
	else:
		print("[INFO ] Listening for UDP packets on %s:%d" % [BIND_ADR, PORT])



#run
func _process(_delta: float) -> void:



	# STEP 1 - RECEIVE MSG

	#read packets from UDP connection
	while udp.get_available_packet_count() > 0:
		var msg         := udp.get_packet() #.get_string_from_utf8()
		var sender_ip   := udp.get_packet_ip()
		var sender_port := udp.get_packet_port()
		if sender_port != PORT:
			print("[WARN ] Received UDP packet from unbound port %d (!= %d targeted), from %s" % [sender_port, PORT, sender_ip])



		# STEP 2 - TGT CORRESPONDING USER

		#redirect actions to the right user
		var tgtUser_id := -1
		for userID in usersAdr.size():
			if usersAdr[userID] == sender_ip:
				tgtUser_id   = userID
				break

		#new user => adding it
		if tgtUser_id == -1:
			print("[INFO ] New user connection %s" % sender_ip)
			tgtUser_id = len(usersAdr)
			usersAdr.append(sender_ip)
			#<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< INSTANTIATE NEW USER HERE
		var tgtUser_inst:Node3D = get_tree().root.get_node("sde/users/user%s" % tgtUser_id)
		print("IP %s  tgtUser_id %d - user %s" % [sender_ip, tgtUser_id, tgtUser_inst])



		# STEP 3 - DECOMPOSE & INTERPRET MSG

		#dcp msg: tgt hand
		var tgtUser_tgtHand:Node3D = tgtUser_inst.get_node("handL")
		if (msg[0] & MSG__HAND_DIR__MASK) != 0:
			tgtUser_tgtHand = tgtUser_inst.get_node("handR")

		#dcp msg: sensor
		var sensorID := (msg[0] & MSG__SENSOR_ID__MASK)
		match len(msg):

			#128b msg
			16:
				print("[DEBUG] Received 32b msg from %s:%d = %02x%02x%02x%02x_%02x%02x%02x%02x_%02x%02x%02x%02x_%02x%02x%02x%02x" % [sender_ip, sender_port,
					msg[0], msg[1], msg[ 2], msg[ 3],  msg[ 4], msg[ 5], msg[ 6], msg[ 7],
					msg[8], msg[9], msg[10], msg[11],  msg[12], msg[13], msg[14], msg[15]
				])
				match sensorID:

					#invalid sensor
					MSG__SENSOR_ID__BTN, MSG__SENSOR_ID__FLEX, MSG__SENSOR_ID__SLIDE:
						print("[WARN ] 128b msg received from 32b sensor %02x (ignoring it).", sensorID)

					#mpu
					MSG__SENSOR_ID__MPU:
						var acc := Vector3(
							float((msg[2] << 0x08) | msg[3]),
							float((msg[4] << 0x08) | msg[5]),
							float((msg[6] << 0x08) | msg[7])
						)
						var gyr := Vector3(
							float((msg[ 8] << 0x08) | msg[ 9]),
							float((msg[10] << 0x08) | msg[11]),
							float((msg[12] << 0x08) | msg[13])
						)
						print("[DEBUG ] MPU acc(%f,%f,%f) gyr(%f,%f,%f)" % [acc.x, acc.y, acc.z, gyr.x, gyr.y, gyr.z])

			#32b msg
			4:
				print("[DEBUG] Received 128b msg from %s:%d = %02x%02x%02x%02x" % [sender_ip, sender_port,
					msg[0], msg[1], msg[2], msg[3]
				])
				var val = (
					(msg[0] << 0x18) | (msg[1] << 0x10) |
					(msg[2] << 0x08) |  msg[3]
				) & MSG__VAL__MASK
				match sensorID:

					#invalid sensor
					MSG__SENSOR_ID__MPU:
						print("[WARN ] 32b msg received from 128b sensor %02x (ignoring it).", sensorID)

					#btn
					MSG__SENSOR_ID__BTN:
						match msg[3]:
							1: tgtUser_tgtHand.select  = true #single click
							2: tgtUser_tgtHand.askMenu = true #double click

					#flex
					MSG__SENSOR_ID__FLEX:
						tgtUser_tgtHand.rayExtend = val * FLEX_RAY_EXTEND_RATIO

					#slide
					MSG__SENSOR_ID__SLIDE:
						tgtUser_tgtHand.scroll = val * SLIDE_SCROLL_RATIO

			#other msg len
			_:
				var txt = "[WARN ] Unknown message received from user %s:%d {\n  "
				for i in msg.size():
					if (i+1)%4  == 0: txt += "_"
					if (i+1)%16 == 0: txt += "\n  "
					txt += "%02x" % msg[i]
				print(txt + "\n}")

func _exit_tree() -> void:
	udp.close()
