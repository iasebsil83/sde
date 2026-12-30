extends Node



# ---------------- GBL DCL ----------------

#cfg
const MOUSE__ROTATE__RATIO     := -20.0
const VIDEO__SET_MAIN_VIEWPORT := true

#focus states
const FOCUS__IN_SCENE = 0
const FOCUS__STANDBY  = 1
@onready var focus = FOCUS__STANDBY

#user input: tgt mode
const USER__TGT_MODE__BODY  := 0
const USER__TGT_MODE__HANDL := 1
const USER__TGT_MODE__HANDR := 2
const USER__TGT_MODE__MAX   := 2
@onready var user_tgtMode   := USER__TGT_MODE__BODY

#tex: tgt mode
const TEX__TGT_MODE__BODY:Texture2D  = preload("res://gui/texture/helperPanel/tgt_body.png")
const TEX__TGT_MODE__HANDL:Texture2D = preload("res://gui/texture/helperPanel/tgt_handL.png")
const TEX__TGT_MODE__HANDR:Texture2D = preload("res://gui/texture/helperPanel/tgt_handR.png")
const TEX__TGT_MODE := [
	TEX__TGT_MODE__BODY,
	TEX__TGT_MODE__HANDL,
	TEX__TGT_MODE__HANDR,
]
const HELPER_PANEL_TGT_PATH := "helperPanel/subViewport/GUI/indicators/tgt/tgt_cur/icon/tex"

#user instantiation
const NEW_USER__TEMPLATE      := preload("res://sde/scene/user.tscn")
const NEW_USER__INI_POS_RANGE := 5.0






# ---------------- EXE ----------------

#ini
func _ready() -> void:

	#ini window focus => standby
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE




#run
func _process(_delta: float) -> void:



	# WINDOW FOCUS

	#standby
	if focus == FOCUS__STANDBY:
	
		#user 0 select => get back to scene
		if Input.is_action_just_pressed("user_hand_select"):
			focus            = FOCUS__IN_SCENE
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	#window focus: in scene
	elif focus == FOCUS__IN_SCENE:

		#go to standby
		if Input.is_action_just_pressed("ui_cancel"):
			focus            = FOCUS__STANDBY
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE



	# CUR USER SELECTION

	#no cur user tgted => skip input
	var userSelector :Node = get_parent()
	var curUser      :Node = userSelector.curUser

	#switch control to nxt user
	if Input.is_action_just_pressed("users_switchNxt"):
		curUser = userSelector.switchCurUser(userSelector.curUserIdx+1)

		#set POV as main viewport
		if VIDEO__SET_MAIN_VIEWPORT and curUser != null: curUser.make_current()
		return #don't process other inputs then

	#add new user
	if Input.is_action_just_pressed("users_add"):
		var newUser :Node3D = NEW_USER__TEMPLATE.instantiate()
		var users   :Node   = get_tree().root.get_node("sde/users")

		#set new user attr
		newUser.name = "user%s" % users.get_child_count()
		newUser.position += Vector3(
			randf_range(-NEW_USER__INI_POS_RANGE, NEW_USER__INI_POS_RANGE),
			0.0,
			randf_range(-NEW_USER__INI_POS_RANGE, NEW_USER__INI_POS_RANGE),
		)
		users.add_child(newUser)

	#after this point, all inputs require having a cur user set
	if curUser == null: return

	#remove cur user in scene
	if Input.is_action_just_pressed("users_remove"):
		curUser.queue_free()
		curUser = userSelector.switchCurUser(0)

		#set POV as main viewport
		if VIDEO__SET_MAIN_VIEWPORT and curUser != null: curUser.make_current()
		return #don't process other inputs then



	# CUR USER INPUTS

	#change tgt mode
	if Input.is_action_just_pressed("user_switchTgtMode"):
		user_tgtMode += 1
		if user_tgtMode > USER__TGT_MODE__MAX: user_tgtMode = 0
		curUser.get_node(HELPER_PANEL_TGT_PATH).texture = TEX__TGT_MODE[user_tgtMode]

	#directions
	var user_directionX := Input.get_axis("user_directionX-", "user_directionX+")
	var user_directionY := Input.get_axis("user_directionY-", "user_directionY+")
	var user_directionZ := Input.get_axis("user_directionZ-", "user_directionZ+")
	match user_tgtMode:

		#body move
		USER__TGT_MODE__BODY:
			if user_directionX != 0.0: curUser.moveX = user_directionX
			if user_directionY != 0.0: curUser.moveY = user_directionY
			if user_directionZ != 0.0: curUser.moveZ = user_directionZ

		#hand left move
		USER__TGT_MODE__HANDL:
			if user_directionX != 0.0: curUser.get_node("handL").moveX = user_directionX
			if user_directionY != 0.0: curUser.get_node("handL").moveY = user_directionY
			if user_directionZ != 0.0: curUser.get_node("handL").moveZ = user_directionZ

		#hand right move
		USER__TGT_MODE__HANDR:
			if user_directionX != 0.0: curUser.get_node("handR").moveX = user_directionX
			if user_directionY != 0.0: curUser.get_node("handR").moveY = user_directionY
			if user_directionZ != 0.0: curUser.get_node("handR").moveZ = user_directionZ

	#select
	if Input.is_action_just_pressed("user_hand_select"):
		match user_tgtMode:
			USER__TGT_MODE__HANDL: curUser.get_node("handL").select = true
			USER__TGT_MODE__HANDR: curUser.get_node("handR").select = true

	#ask menu
	if Input.is_action_just_pressed("user_hand_askMenu"):
		match user_tgtMode:
			USER__TGT_MODE__HANDL: curUser.get_node("handL").askMenu = true
			USER__TGT_MODE__HANDR: curUser.get_node("handR").askMenu = true

	#user0 input: ray extend
	if Input.is_action_just_pressed("user_hand_rayExtend-"):
		match user_tgtMode:
			USER__TGT_MODE__HANDL: curUser.get_node("handL").rayExtend = -1.0
			USER__TGT_MODE__HANDR: curUser.get_node("handR").rayExtend = -1.0
	elif Input.is_action_just_pressed("user_hand_rayExtend+"):
		match user_tgtMode:
			USER__TGT_MODE__HANDL: curUser.get_node("handL").rayExtend = 1.0
			USER__TGT_MODE__HANDR: curUser.get_node("handR").rayExtend = 1.0



#event: mouse move
func _unhandled_input(event: InputEvent) -> void:
	
	#no user tgted => skip input
	var curUser :Node = get_parent().curUser
	if curUser == null: return

	#event: mouse move
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

			#user input: rotations
			var rotationX:float = event.relative.y * MOUSE__ROTATE__RATIO
			var rotationY:float = event.relative.x * MOUSE__ROTATE__RATIO
			match user_tgtMode:

				#body rotate
				USER__TGT_MODE__BODY:
					curUser.rotateX = rotationX
					curUser.rotateY = rotationY

				#hand left rotate
				USER__TGT_MODE__HANDL:
					curUser.get_node("handL").rotateX = rotationX
					curUser.get_node("handL").rotateY = rotationY

				#hand right rotate
				USER__TGT_MODE__HANDR:
					curUser.get_node("handR").rotateX = rotationX
					curUser.get_node("handR").rotateY = rotationY
