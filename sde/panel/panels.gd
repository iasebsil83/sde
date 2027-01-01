extends Node3D


# -------- GBL DCL --------

#basis for panel creation
const PANEL := preload("res://sde/panel/panel.tscn")

#loadable sub-scenes
const SUBSCENE__CRAFTYCUBE := 0
const SUBSCENE__PAINT      := 1
const SUBSCENES: Array[PackedScene] = [
	preload("res://apps/craftycube/craftycube.tscn")
]






# -------- TOOLS --------

#add panel
func addEmpty(gblPos:Vector3, gblRot:Vector3, following:Node3D = null, customName:String = "") -> String:

	#panel dfl name
	if len(customName) == 0:
		customName = "panel%d" % get_child_count()

	#err case: custom name can only be set on followed panels
	elif following == null:
		print("[WARN ] Can't create panel \"%s\", fixed panels can't have custom names." % customName)
		return ""

	#create panel root node: a Node3D
	var panel:Node3D = PANEL.instantiate()
	panel.name       = customName

	#affect as child of fixedPanels / node to follow
	if following == null: add_child(panel)
	else:       following.add_child(panel)
	panel.global_position = gblPos
	panel.global_rotation = gblRot

	#title: set subViewport output as mat
	var title:MeshInstance3D = panel.get_node("title")
	var title_mat           := StandardMaterial3D.new()
	title_mat.albedo_texture = title.get_node("subViewport").get_texture()
	title_mat.transparency   = BaseMaterial3D.TRANSPARENCY_ALPHA
	title.material_override  = title_mat

	#content: set subViewport output as mat
	var content:MeshInstance3D = panel.get_node("content")
	var content_mat           := StandardMaterial3D.new()
	content_mat.albedo_texture = content.get_node("subViewport").get_texture()
	content_mat.shading_mode   = BaseMaterial3D.SHADING_MODE_UNSHADED #no light interfering
	content.material_override  = content_mat

	#name allow ext nodes to access it
	return customName






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:
	pass
