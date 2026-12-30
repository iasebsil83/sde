extends Node



# -------- GBL DCL --------

#cfg: keep track of users presence in scene
const FRAMES_SINCE_LAST_UPDATE__ASK        := 240 #  4s @ 60 fps
const FRAMES_SINCE_LAST_UPDATE__DISCONNECT := 600 # 10s @ 60 fps






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:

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
