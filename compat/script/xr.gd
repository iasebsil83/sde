extends Node



# -------- GBL DCL --------

#XROri
@onready var XROri:XROrigin3D

#keep track of user idx changes to move node under the right user
@onready var userSelector:Node
@onready var lastUserIdx := -1






# -------- EXE --------

#ini
func _ready():
	userSelector = get_parent()
	XROri        = $XROri



#run
func _process(_delta:float):

	#a user has been set or changed => detcah ourselves
	var curUserIdx :int = userSelector.curUserIdx
	if lastUserIdx != curUserIdx:
		XROri.get_parent().remove_child(XROri)
		lastUserIdx = curUserIdx

	#ensure attachement to the right user
	if not XROri.is_inside_tree():
		userSelector.curUser.add_child(XROri)
