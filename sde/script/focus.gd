extends Node3D



# -------- GBL DCL --------

#focus states
const FOCUS__IN_SCENE = 0
const FOCUS__STANDBY  = 1

#cur focus state
@onready var focus = FOCUS__IN_SCENE






# -------- EXE --------

#ini
func _ready() -> void:

	#hide & capture mouse
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED



#run
func _process(_delta: float) -> void:

	#standby
	if focus == FOCUS__STANDBY:
	
		#user 0 select => get back to scene
		if Input.is_action_just_pressed("user0__hand_select"):
			focus            = FOCUS__IN_SCENE
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	#in scene
	elif focus == FOCUS__IN_SCENE:

		#go to standby
		if Input.is_action_just_pressed("ui_cancel"):
			focus            = FOCUS__STANDBY
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
