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

func setSubScene(subScene:Node, transparent = true, world3D = false):

	#reset current subViewport
	var subViewport:SubViewport = get_node_or_null("subViewport")
	for c in subViewport.get_children(): c.queue_free()

	#attach subScene to it
	subViewport.add_child(subScene)
	subViewport.size           = subScene_getSize(subScene)
	subViewport.transparent_bg = transparent

	#specific settings for 3D subScene
	if world3D:
		subViewport.world_3d = World3D.new()
		var cam := subScene.get_node_or_null("mainCamera") as Camera3D
		if cam: cam.current = true

	#set subViewport output tex on panel mat
	get_active_material(0).albedo_texture = subViewport.get_texture()






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:
	pass
