extends Node3D


# -------- GBL DCL --------

#laser thickness
const MESH_THICKNESS := 0.01

#colors
const MAT_TRANSPARENT:StandardMaterial3D = preload("res://sde/material/transparent.tres")
const MAT_RED:StandardMaterial3D         = preload("res://sde/material/laser_red.tres")
const MAT_GREEN:StandardMaterial3D       = preload("res://sde/material/laser_green.tres")
const MAT_BLUE:StandardMaterial3D        = preload("res://sde/material/laser_blue.tres")

#attr
@onready var mat:StandardMaterial3D
@onready var length := 5.0

#update tempo
const UPDATE_COOLDOWN_CNT_MAX       := 100
@onready var update_cooldownCnt     := 0
@onready var update_atEndOfCooldown := false #if update request has been received during cooldown, toggle it






# -------- RENDERING --------
  
#create new rendering
func updateMesh():

	#clear prev mesh
	for c in get_children(): c.queue_free()

	#create new mesh
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = Vector3(MESH_THICKNESS, MESH_THICKNESS, length)
	mesh.mesh.surface_set_material(0, MAT_TRANSPARENT) #set transparent before position is set
	add_child(mesh)

	#set pos & rot
	mesh.name      = "mesh"
	$mesh.position = Vector3(0, 0, -length/2)
	$mesh.rotation = Vector3(0, 0, 0)
	mesh.mesh.surface_set_material(0, mat)

func requestMeshUpdate():

	#in cooldown => don't update but mark end of cooldown "to update"
	if update_cooldownCnt != 0:
		update_atEndOfCooldown = true
		return

	#idle => start cooldown, and no update required at the end of it
	update_cooldownCnt     = UPDATE_COOLDOWN_CNT_MAX
	update_atEndOfCooldown = false

	#perform actual update
	updateMesh()






# -------- EXE --------

#ini
func _ready() -> void:
	var path := String(get_path())
	if path.ends_with("handR/ray"):   mat = MAT_GREEN
	elif path.ends_with("handL/ray"): mat = MAT_RED
	else:                             mat = MAT_BLUE



#run
func _process(_delta: float) -> void:

	#update cooldown
	if update_cooldownCnt != 0:
		update_cooldownCnt -= 1

		#update at end of cooldown
		if update_cooldownCnt == 0 and update_atEndOfCooldown:
			updateMesh()
			update_atEndOfCooldown = false
