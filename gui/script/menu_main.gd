extends VBoxContainer



# -------- GBL DCL --------

#ready-to-use entry line
const panelEntry_line = preload("res://gui/scene/menu_main_panelEntry.tscn")

#entries (as obj)
@onready var entries:Array[Node3D] = []




# -------- TOOLS --------

#update all entries (running panel list)
func updateEntries():

	#destroy all entries except the title (1st one)
	var skipTitle := true
	for e in get_children():
		if skipTitle:
			skipTitle = false
			continue
		e.queue_free()

	#reset entries
	entries = []
	for p in get_tree().root.get_node("sde/panels").get_children():
		entries.append(p)

		#instantiate line as well
		var newLine:HBoxContainer = panelEntry_line.instantiate()
		newLine.get_node("name/bg/lbl").text   = p.name
		newLine.get_node("status/bg/lbl").text = p.status
		add_child(newLine)






# -------- EXE --------

#ini
func _ready() -> void:
	updateEntries()



#run
func _process(_delta: float) -> void:
	pass
