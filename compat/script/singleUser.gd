extends Node



# ---------------- GBL DCL ----------------

#cur user
@onready var curUser :Node = null






# ---------------- EXE ----------------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:

	#cur user turned out to be null => look for the first available in the list
	if curUser == null:
		var users := get_tree().root.get_node("sde/users").get_children()
		if len(users) != 0:
			curUser = users[0]

		#no user available at all
		else:
			print("No user available at all to link with single user compatibility")
