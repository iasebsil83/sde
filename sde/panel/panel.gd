extends MeshInstance3D



# -------- GBL DCL --------

#3D subscenes
const SUBSCENE_3D_RESOLUTION__WIDTH  := 1280
const SUBSCENE_3D_RESOLUTION__HEIGHT := 720

#attr
@onready var status := "in creation"
@onready var pinID  := -1 #-1 <=> not pinned to anyone






# -------- TOOLS --------

#subViewport tools
func subScene_getSize(subScene:Node) -> Vector2:
	if subScene is Control:
		return subScene.size
	if subScene is Node3D:
		return Vector2(SUBSCENE_3D_RESOLUTION__WIDTH, SUBSCENE_3D_RESOLUTION__HEIGHT)

	#unknown kind of subScene
	print("[WARN ] Unknown subscene kind " + str(subScene))
	return Vector2(0,0)

func setSubScene(title:String, subScene:Node, transparent=true, world3D=false):
	var content := get_node("content")

	#update title name
	get_node("title/subViewport/GUI/main/title/name/bg/lbl").text = title

	#reset content subViewport
	var subViewport:SubViewport = content.get_node("subViewport")
	for c in subViewport.get_children(): c.queue_free()

	#attach new subScene to it
	subViewport.add_child(subScene)
	subViewport.size           = subScene_getSize(subScene)

	#set transparency
	subViewport.transparent_bg = transparent
	if transparent: content.get_active_material(0).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	else:           content.get_active_material(0).transparency = BaseMaterial3D.TRANSPARENCY_DISABLED

	#specific settings for 3D subScene
	if world3D:
		subViewport.world_3d = World3D.new()
		var cam := subScene.get_node_or_null("mainCamera") as Camera3D
		if cam: cam.current = true #set "mainCamera" as main cam of subViewport (not automatic)

	#set subViewport output tex on panel mat <<<<<<<<<<<<<<<<<<<<<<<<< NO LONGER USEFUL?!!!!!!
	#get_active_material(0).albedo_texture = subViewport.get_texture()






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:
	pass
