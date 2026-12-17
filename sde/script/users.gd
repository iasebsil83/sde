extends Node


# -------- GBL DCL --------

#cfg: mouse
const MOUSE_ROTATE_RATIO = -20.0

#cfg: keep track of users presence in scene
const FRAMES_SINCE_LAST_UPDATE__ASK        = 240 #  4s @ 60 fps
const FRAMES_SINCE_LAST_UPDATE__DISCONNECT = 600 # 10s @ 60 fps

#user0 input: ctrl mode
const USER0__CTRL_MODE__BODY   := 0
const USER0__CTRL_MODE__HAND   := 1
const USER0__CTRL_MODE__RAY    := 3
const USER0__CTRL_MODE__SCROLL := 4
const USER0__CTRL_MODE__MAX    := 4
@onready var user0_ctrlMode    := USER0__CTRL_MODE__BODY
@onready var user0_tgtHand:MeshInstance3D

#XR patch <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< XR PATCH
var XROri:Node3D

#tex: ctrl mode
const TEX__CTRL_MODE__BODY:Texture2D   = preload("res://gui/texture/helperPanel/tgt_ctrlMode_body.png")
const TEX__CTRL_MODE__HAND:Texture2D   = preload("res://gui/texture/helperPanel/tgt_ctrlMode_hand.png")
const TEX__CTRL_MODE__RAY:Texture2D    = preload("res://gui/texture/helperPanel/tgt_ctrlMode_ray.png")
const TEX__CTRL_MODE__SCROLL:Texture2D = preload("res://gui/texture/helperPanel/tgt_ctrlMode_scroll.png")
const TEX__CTRL_MODE := [
	TEX__CTRL_MODE__BODY,
	TEX__CTRL_MODE__HAND,
	TEX__CTRL_MODE__RAY,
	TEX__CTRL_MODE__SCROLL
]

#tex:
const TEX__TGT__HANDL:Texture2D = preload("res://gui/texture/helperPanel/tgt_handL.png")
const TEX__TGT__HANDR:Texture2D = preload("res://gui/texture/helperPanel/tgt_handR.png")






# -------- EXE --------

#ini
func _ready() -> void:
	user0_tgtHand = $user0/handR

	#XR patch <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< XR PATCH
	XROri = get_tree().root.get_node("sde/XROrigin3D")
	XROri.get_parent().remove_child.call_deferred(XROri)



#run
func _process(_delta: float) -> void:

	#<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< XR PATCH
	if not XROri.is_visible_in_tree():
		$user0.add_child(XROri)

	#user0 input: change ctrl mode
	if Input.is_action_just_pressed("user0_switchCtrlMode"):
		user0_ctrlMode += 1
		if user0_ctrlMode >= USER0__CTRL_MODE__MAX:
			user0_ctrlMode = 0
		$user0/helperPanel/subViewport/GUI/indicators/tgt/ctrlMode/icon/tex.texture = TEX__CTRL_MODE[user0_ctrlMode]

	#user0 input: change hand
	if Input.is_action_just_pressed("user0_hand_switchLeft"):
		print("[DEBUG] USER0 switches to left hand")
		user0_tgtHand = $user0/handL
		$user0/helperPanel/subViewport/GUI/indicators/tgt/hand/icon/tex.texture = TEX__TGT__HANDL
	elif Input.is_action_just_pressed("user0_hand_switchRight"):
		print("[DEBUG] USER0 switches to right hand")
		user0_tgtHand = $user0/handR
		$user0/helperPanel/subViewport/GUI/indicators/tgt/hand/icon/tex.texture = TEX__TGT__HANDR

	#user0 input: directions
	var user0_directionX := Input.get_axis("user0_directionX-", "user0_directionX+")
	var user0_directionY := Input.get_axis("user0_directionY-", "user0_directionY+")
	var user0_directionZ := Input.get_axis("user0_directionZ-", "user0_directionZ+")
	match user0_ctrlMode:

		#body move
		USER0__CTRL_MODE__BODY:
			if user0_directionX != 0.0: $user0.moveX = user0_directionX
			if user0_directionZ != 0.0: $user0.moveZ = user0_directionZ

		#hand move
		USER0__CTRL_MODE__HAND:
			if user0_directionX != 0.0: user0_tgtHand.moveX = user0_directionX
			if user0_directionY != 0.0: user0_tgtHand.moveY = user0_directionY
			if user0_directionZ != 0.0: user0_tgtHand.moveZ = user0_directionZ

		#ray extend
		USER0__CTRL_MODE__RAY:
			print("[DEBUG] sending ray extension input %f to USER0" % user0_directionY)
			if user0_directionY != 0.0: user0_tgtHand.rayExtend = user0_directionY

		#scroll
		USER0__CTRL_MODE__SCROLL:
			print("[DEBUG] sending scroll input %f to USER0" % user0_directionY)
			if user0_directionY != 0.0: user0_tgtHand.scroll = user0_directionY

	#user0 input: select & ask menu
	if Input.is_action_just_pressed("user0_hand_select"):  user0_tgtHand.select = true
	if Input.is_action_just_pressed("user0_hand_askMenu"): user0_tgtHand.askMenu = true

	#keep track of users in scene
	var users := get_children()
	for u in users.size():

		#user 0 => skip
		if u == 0:
			continue
		#var user := users[u]

		#user presence timeout, counting frames since last update
		#user.framesSinceLastUpdate += 1
		#if user.framesSinceLastUpdate > FRAMES_SINCE_LAST_UPDATE__ASK:
		#	get_tree().root.get_node("nwk").askForUserUpdate(u)
		#elif user.framesSinceLastUpdate > FRAMES_SINCE_LAST_UPDATE__DISCONNECT:
		#	user.queue_free()



#event: mouse move
func _unhandled_input(event: InputEvent) -> void:
	
	#user0 not loaded yet => ignore event
	if $user0 == null: return

	#event: mouse move
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

			#user0 input: rotations
			var rotationX:float = event.relative.y * MOUSE_ROTATE_RATIO
			var rotationY:float = event.relative.x * MOUSE_ROTATE_RATIO
			match user0_ctrlMode:

				#body rotate
				USER0__CTRL_MODE__BODY:
					$user0.rotateX = rotationX
					$user0.rotateY = rotationY

				#hand rotate
				USER0__CTRL_MODE__HAND:
					user0_tgtHand.rotateX = rotationX
					user0_tgtHand.rotateY = rotationY
