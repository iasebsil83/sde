extends Node


# -------- GBL DCL --------

#cfg: mouse
const MOUSE_ROTATE_RATIO = -20.0

#cfg: keep track of users presence in scene
const FRAMES_SINCE_LAST_UPDATE__ASK        = 240 #  4s @ 60 fps
const FRAMES_SINCE_LAST_UPDATE__DISCONNECT = 600 # 10s @ 60 fps






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:

	#user0 inputs
	var user0_moveX := Input.get_axis("user0__moveX_minus", "user0__moveX_plus")
	if user0_moveX != 0.0:
		$user0.moveX = user0_moveX
	var user0_moveZ := Input.get_axis("user0__moveZ_minus", "user0__moveZ_plus")
	if user0_moveZ != 0.0:
		$user0.moveZ = user0_moveZ
	var user0_hand_rotateX := Input.get_axis("user0__hand_rotateX_minus", "user0__hand_rotateX_plus")
	if user0_hand_rotateX != 0.0:
		$user0.hand_rotateX = user0_hand_rotateX
	var user0_hand_rotateY := Input.get_axis("user0__hand_rotateY_minus", "user0__hand_rotateY_plus")
	if user0_hand_rotateY != 0.0:
		$user0.hand_rotateY = user0_hand_rotateY
	var user0_hand_scroll := Input.get_axis("user0__hand_scrollUp", "user0__hand_scrollDown")
	if user0_hand_scroll != 0.0:
		$user0.hand_scroll = user0_hand_scroll
	var user0_hand_rayExtend := Input.get_axis("user0__hand_rayExtend_minus", "user0__hand_rayExtend_plus")
	if user0_hand_rayExtend != 0.0:
		$user0.hand_rayExtend = user0_hand_rayExtend
	if Input.is_action_just_pressed("user0__hand_select"):
		$user0.hand_select = true
	if Input.is_action_just_pressed("user0__hand_zoomOut"):
		$user0.hand_zoomOut = true

	#keep track of users in scene
	var users := get_children()
	for u in users.size():

		#user 0 => skip
		if u == 0:
			continue
		var user := users[u]

		#user presence timeout, counting frames since last update
		user.framesSinceLastUpdate += 1
		if user.framesSinceLastUpdate > FRAMES_SINCE_LAST_UPDATE__ASK:
			get_tree().root.get_node("nwk").askForUserUpdate(u)
		elif user.framesSinceLastUpdate > FRAMES_SINCE_LAST_UPDATE__DISCONNECT:
			user.queue_free()



#event: mouse move
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

			#user0 head rotation
			var user0 := $user0
			if user0 != null:
				user0.head_rotateX = event.relative.y * MOUSE_ROTATE_RATIO
				user0.head_rotateY = event.relative.x * MOUSE_ROTATE_RATIO
