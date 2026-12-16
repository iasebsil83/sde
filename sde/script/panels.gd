extends Node3D


# -------- GBL DCL --------

#cfg
const PANEL__RESOLUTION_WIDTH  = 512
const PANEL__RESOLUTION_HEIGHT = 512
const PANEL__WIDTH_DFL         = 2.0
const PANEL__HEIGHT_DFL        = 1.0

#loadable sub-scenes
const SUBSCENE__CRAFTYCUBE := 0
const SUBSCENE__PAINT      := 1
const SUBSCENES: Array[PackedScene] = [
	preload("res://craftycube/craftycube.tscn")
]






# -------- TOOLS --------

#add panel
func add(
	gblPos:Vector3,          gblRot:Vector3,
	following:Node3D = null, customName:String = "",
	subScene:Node    = null, world3D = false
) -> String:

	#panel dfl name
	if len(customName) == 0:
		customName = "panel%d" % get_child_count()

	#err case: custom name can only be set on followed panels
	elif following == null:
		print("Can't create panel \"%s\", fixed panels can't have custom names." % customName)
		return ""

	#1 - create panel root node: a MeshInstance3D
	var panel := MeshInstance3D.new()
	panel.name = customName

	#affect as child of fixedPanels / node to follow
	if following == null: add_child(panel)
	else:       following.add_child(panel)
	panel.global_position = gblPos
	panel.global_rotation = gblRot

	#2 - create subViewport
	var subViewport := SubViewport.new()
	subViewport.size = Vector2i(PANEL__RESOLUTION_WIDTH, PANEL__RESOLUTION_HEIGHT)
	panel.add_child(subViewport) #hold subviewport inside panel (not mandatory, but it's practical)

	#attach subScene to it
	subViewport.add_child(subScene)

	#specific settings for 3D rendering in subViewport
	if world3D:
		subViewport.world_3d = World3D.new()
		var cam := subScene.get_node_or_null("mainCamera") as Camera3D
		if cam: cam.current = true

	#3 - create a material to link mesh & subViewport
	var mat                := StandardMaterial3D.new()
	mat.albedo_texture      = subViewport.get_texture()
	mat.shading_mode        = BaseMaterial3D.SHADING_MODE_UNSHADED #no light interfering
	panel.material_override = mat

	#4 - create mesh attr as well (attr and not sub-node!)
	panel.mesh      = QuadMesh.new()
	panel.mesh.size = Vector2(PANEL__WIDTH_DFL, PANEL__HEIGHT_DFL)

	#name of created panel
	return customName






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:
	pass
