extends Node



# ---------------- GBL DCL ----------------

#cur user
@onready var curUserIdx :     = -1
@onready var curUser    :Node = null






# ---------------- TOOLS ----------------

#switch user
func switchCurUser(newUserIdx:int) -> Node:
	var users   := get_tree().root.get_node("sde/users").get_children()
	var userNbr := users.size()

	#case 1: no user available at all
	if userNbr == 0:
		if curUserIdx != -1:
			print("[DEBUG] No user in scene, can't select one for single user compatibility")
		curUserIdx = -1
		return null

	#case 2: required user idx not in range => fallback to idx 0
	if newUserIdx >= userNbr:
		newUserIdx = 0

	#case 3: required user idx is in range => update gbl acssors
	curUserIdx = newUserIdx
	curUser    = users[curUserIdx]
	return curUser






# ---------------- EXE ----------------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:

	#cur user turned out to be null => look for the first available in the list
	if curUser == null:
		switchCurUser(0)
