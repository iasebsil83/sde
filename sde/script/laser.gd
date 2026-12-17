extends Node3D


# -------- GBL DCL --------

#laser thickness
const MESH_THICKNESS := 0.01

#colors
const MAT_RED:StandardMaterial3D   = preload("res://sde/material/laser_red.tres")
const MAT_GREEN:StandardMaterial3D = preload("res://sde/material/laser_green.tres")
const MAT_BLUE:StandardMaterial3D  = preload("res://sde/material/laser_blue.tres")

#attr
@onready var mat:StandardMaterial3D
@onready var length := 5.0
var updateMesh_lock := false






# -------- RENDERING --------
  
#create new rendering
func updateMesh():
	if updateMesh_lock:
		return
	updateMesh_lock = true

	#clear prev mesh
	for c in get_children(): c.queue_free()

	#create new mesh
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = Vector3(MESH_THICKNESS, MESH_THICKNESS, length)
	mesh.mesh.surface_set_material(0, mat)
	add_child(mesh)

	#set pos & rot
	mesh.name         = "mesh"
	var parent:Node3D = get_parent()
	$mesh.position = Vector3(0, 0, -length/2)
	$mesh.rotation = Vector3(0, 0, 0)
	updateMesh_lock = false






# -------- EXE --------

#ini
func _ready() -> void:
	var path := String(get_path())
	print(path)
	if path.ends_with("handR/ray"):
		mat = MAT_GREEN
	elif path.ends_with("handL/ray"):
		mat = MAT_RED
	else:
		mat = MAT_BLUE



#run
func _process(_delta: float) -> void:
	pass
