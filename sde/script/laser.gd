extends Node3D


# -------- GBL DCL --------

#laser thickness
const MESH_THICKNESS := 0.01
const MESH_MAT       := preload("res://sde/material/laser.tres")

#attr
@onready var length := 5






# -------- RENDERING --------
  
#create new rendering
func updateMesh():
	var prevMesh:MeshInstance3D = get_node_or_null("mesh")
	if prevMesh != null: prevMesh.queue_free()

	#create new mesh
	var mesh := MeshInstance3D.new()
	mesh.name = "mesh"
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = Vector3(MESH_THICKNESS, MESH_THICKNESS, length)
	mesh.mesh.surface_set_material(0, MESH_MAT)
	add_child(mesh)

	#set pos & rot
	$mesh.position = Vector3(0, 0, length/2)
	$mesh.rotation = Vector3(0, 0, 0)






# -------- EXE --------

#ini
func _ready() -> void:
	pass


#run
func _process(_delta: float) -> void:
	pass
