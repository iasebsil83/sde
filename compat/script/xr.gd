extends XROrigin3D



# -------- GBL DCL --------

#xr
@onready var xr_interface: XRInterface

#XR ori to be moved to the right user in scene
@onready var XROri:Node3D






# -------- EXE --------

#ini
func _ready():

	#XR is enabled => set main viewport to it
	xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR initialized successfully")
		
		#detach XR ori to be able to attach it to the right user
		XROri = get_tree().root.get_node("sde/compat/xr")
		XROri.get_parent().remove_child.call_deferred(XROri)

		#change our main viewport to output to the HMD.
		var v := get_viewport()
		v.use_xr         = true
		v.transparent_bg = true
		xr_interface.environment_blend_mode = XRInterface.XR_ENV_BLEND_MODE_ALPHA_BLEND
		xr_interface.start_passthrough()

	#XR disabled => ignore
	else:
		print("OpenXR not initialized, skipping XR compatibility.")



#run
func _process(_delta:float):

	#attach XR ori to the right user
	if XROri != null:
		if not XROri.is_visible_in_tree(): $user0.add_child(XROri)

	#get right hand pos
	var tracker = XRServer.get_tracker("/user/hand_tracker/right")
	if tracker and tracker.has_tracking_data:
		var handPos_tracked = tracker.get_hand_joint_transform(XRHandTracker.HAND_JOINT_PALM).origin
		var handR := get_tree().root.get_node("sde/users/user0/handR")
		handR.global_position = (handPos_tracked - handR.position) * 0.1
	
	var handLPos_tracked = $hand_left.global_position
	var handL := get_tree().root.get_node("sde/users/user0/handL")
	handL.global_position = (handLPos_tracked - handL.position) * 0.1
