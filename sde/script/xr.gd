extends XROrigin3D



# -------- GBL DCL --------

#xr
@onready var xr_interface: XRInterface






# -------- EXE --------

#ini
func _ready():
	xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR initialized successfully")

		#change our main viewport to output to the HMD.
		get_viewport().use_xr = true
	else:
		print("OpenXR not initialized, please check if your headset is connected")
