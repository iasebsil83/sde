extends Node3D


# -------- GBL DCL --------

#cfg
const SUBSCENE_RESOLUTION__WIDTH_DFL  = 512
const SUBSCENE_RESOLUTION__HEIGHT_DFL = 512
const PANEL__WIDTH_DFL                = 2.0
const PANEL__HEIGHT_DFL               = 1.0

#loadable sub-scenes
const SUBSCENE__CRAFTYCUBE := 0
const SUBSCENE__PAINT      := 1
const SUBSCENES: Array[PackedScene] = [
	preload("res://craftycube/craftycube.tscn")
]


func spawnPanel(pos:Vector3, rot:Vector3, scene:PackedScene):

	# 1. SubViewport (isolated world)
	var panel := SubViewport.new()
	panel.size = Vector2i(SUBSCENE_RESOLUTION__WIDTH_DFL, SUBSCENE_RESOLUTION__HEIGHT_DFL)
	panel.world_3d = World3D.new()
	#panel.transparent_bg = true
	panel.name = "panel%d" % get_child_count()
	add_child(panel)

	# 2. Instantiate the secondary scene inside it
	var subScene := scene.instantiate()
	panel.add_child(subScene)

	# 3. Ensure its camera is current
	var cam := subScene.get_node_or_null("mainCamera") as Camera3D
	if cam:
		cam.current = true

	# 4. Quad with material pointing at THIS viewport
	var quad := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(PANEL__WIDTH_DFL, PANEL__HEIGHT_DFL)
	quad.mesh = mesh
	quad.global_position = pos
	quad.rotation        = rot

	var mat := StandardMaterial3D.new()
	mat.albedo_texture = panel.get_texture()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	quad.material_override = mat
	add_child(quad)






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("user0__hand_select"):
		spawnPanel(
			Vector3(1.3, 1.0, -0.56),
			Vector3(0, deg_to_rad(-33.3), 0),
			SUBSCENES[SUBSCENE__CRAFTYCUBE]
		)
		await get_tree().create_timer(2).timeout
