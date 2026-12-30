extends Node



# ---------------- GBL DCL ----------------

#cfg
const MOUSE__ROTATE__RATIO    := -20.0
const KEY__RAY_EXTEND__AMOUNT := 0.1

#focus states
const FOCUS__IN_SCENE = 0
const FOCUS__STANDBY  = 1
@onready var focus = FOCUS__STANDBY

#user input: tgt mode
const USER__TGT_MODE__BODY  := 0
const USER__TGT_MODE__HANDL := 1
const USER__TGT_MODE__HANDR := 2
const USER__TGT_MODE__MAX   := 2
@onready var user_tgtMode := USER__TGT_MODE__BODY

#tex: tgt mode
const TEX__TGT_MODE__BODY:Texture2D  = preload("res://gui/texture/helperPanel/tgt_body.png")
const TEX__TGT_MODE__HANDL:Texture2D = preload("res://gui/texture/helperPanel/tgt_handL.png")
const TEX__TGT_MODE__HANDR:Texture2D = preload("res://gui/texture/helperPanel/tgt_handR.png")
const TEX__TGT_MODE := [
	TEX__TGT_MODE__BODY,
	TEX__TGT_MODE__HANDL,
	TEX__TGT_MODE__HANDR,
]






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



	# CUR USER INPUT

	#change tgt mode
	if Input.is_action_just_pressed("user_switchTgtMode"):
		user_tgtMode += 1
		if user_tgtMode > USER__TGT_MODE__MAX: user_tgtMode = 0
		$user0/helperPanel/subViewport/GUI/indicators/tgt/tgt_cur/icon/tex.texture = TEX__TGT_MODE[user_tgtMode]

	#directions
	var user_directionX := Input.get_axis("user_directionX-", "user_directionX+")
	var user_directionY := Input.get_axis("user_directionY-", "user_directionY+")
	var user_directionZ := Input.get_axis("user_directionZ-", "user_directionZ+")
	match user_tgtMode:

		#body move
		USER__TGT_MODE__BODY:
			if user_directionX != 0.0: $user0.moveX = user_directionX
			if user_directionY != 0.0: $user0.moveY = user_directionY
			if user_directionZ != 0.0: $user0.moveZ = user_directionZ

		#hand left move
		USER__TGT_MODE__HANDL:
			if user_directionX != 0.0: $user0/handL.moveX = user_directionX
			if user_directionY != 0.0: $user0/handL.moveY = user_directionY
			if user_directionZ != 0.0: $user0/handL.moveZ = user_directionZ

		#hand right move
		USER__TGT_MODE__HANDR:
			if user_directionX != 0.0: $user0/handR.moveX = user_directionX
			if user_directionY != 0.0: $user0/handR.moveY = user_directionY
			if user_directionZ != 0.0: $user0/handR.moveZ = user_directionZ

	#select
	if Input.is_action_just_pressed("user_hand_select"):
		match user_tgtMode:
			USER__TGT_MODE__HANDL: $user0/handL.select = true
			USER__TGT_MODE__HANDR: $user0/handR.select = true

	#ask menu
	if Input.is_action_just_pressed("user_hand_askMenu"):
		match user_tgtMode:
			USER__TGT_MODE__HANDL: $user0/handL.askMenu = true
			USER__TGT_MODE__HANDR: $user0/handR.askMenu = true

	#user0 input: ray extend
	if Input.is_action_just_pressed("user_hand_rayExtend-"):
		match user_tgtMode:
			USER__TGT_MODE__HANDL: $user0/handL.rayExtend = -KEY__RAY_EXTEND__AMOUNT
			USER__TGT_MODE__HANDR: $user0/handR.rayExtend = -KEY__RAY_EXTEND__AMOUNT
	elif Input.is_action_just_pressed("user_hand_rayExtend+"):
		match user_tgtMode:
			USER__TGT_MODE__HANDL: $user0/handL.rayExtend = KEY__RAY_EXTEND__AMOUNT
			USER__TGT_MODE__HANDR: $user0/handR.rayExtend = KEY__RAY_EXTEND__AMOUNT



#event: mouse move
func _unhandled_input(event: InputEvent) -> void:
	
	#user not loaded yet => ignore event
	if $user0 == null: return

	#event: mouse move
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

			#user input: rotations
			var rotationX:float = event.relative.y * MOUSE__ROTATE__RATIO
			var rotationY:float = event.relative.x * MOUSE__ROTATE__RATIO
			match user_tgtMode:

				#body rotate
				USER__TGT_MODE__BODY:
					$user0.rotateX = rotationX
					$user0.rotateY = rotationY

				#hand left rotate
				USER__TGT_MODE__HANDL:
					$user0/handL.rotateX = rotationX
					$user0/handL.rotateY = rotationY

				#hand right rotate
				USER__TGT_MODE__HANDR:
					$user0/handR.rotateX = rotationX
					$user0/handR.rotateY = rotationY
