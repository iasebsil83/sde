extends Node3D


# -------- GBL DCL --------

#blocks
const BLOCK__GRASS   := 0
const BLOCK__DIRT    := 1
const BLOCK__STONE   := 2
const BLOCK__BEDROCK := 3
const BLOCK__LOG     := 4
const BLOCKS:Array[PackedScene] = [
	preload("res://craftycube/scene/block/grass.tscn"),
	preload("res://craftycube/scene/block/dirt.tscn"),
	preload("res://craftycube/scene/block/stone.tscn"),
	preload("res://craftycube/scene/block/bedrock.tscn"),
	preload("res://craftycube/scene/block/log.tscn")
]

#terrain
const TERRAIN__X_MIN       := -7
const TERRAIN__X_MAX       :=  7
const TERRAIN__Z_MIN       := -7
const TERRAIN__Z_MAX       :=  7
const TERRAIN__BED_Y       :=  0
const TERRAIN__STONE_Y_MIN :=  1
const TERRAIN__STONE_Y_MAX :=  4
const TERRAIN__DIRT_Y_MIN  :=  5
const TERRAIN__DIRT_Y_MAX  :=  6
const TERRAIN__GRASS_Y     :=  7






# -------- TOOLS -------

#block
func getBlockAt(pos:Vector3) -> Node3D:
	return $blocks.get_node_or_null("%d_%d_%d" % [pos.x, pos.y, pos.z])

func rmBlockAt(pos:Vector3):
	var block = getBlockAt(pos)
	if block != null:
		block.queue_free()

func setBlock(pos:Vector3, blockID:int, onlyOnAir=true) -> bool:
	var block = getBlockAt(pos)

	#already have a block there
	if block != null:
		if onlyOnAir:
			print("Attempting to set block ID %d at (%d,%d,%d), but block ID %d already exist there and you are not allowed to replace it." % [block])
			return false
		block.queue_free()

	#set new block
	var newBlock:Node3D = BLOCKS[blockID].instantiate()
	newBlock.position   = pos
	newBlock.name       = "%d_%d_%d" % [pos.x, pos.y, pos.z]
	$blocks.add_child(newBlock)
	return true



#terrain gen
func terrain_clear():
	for block in $blocks.get_children():
		block.queue_free()

func terrain_genNew():
	terrain_clear()
	
	#gen area
	for x in range(TERRAIN__X_MIN, TERRAIN__X_MAX+1):
		for z in range(TERRAIN__Z_MIN, TERRAIN__Z_MAX+1):

			#bed & grass
			setBlock(Vector3(x, TERRAIN__BED_Y, z), BLOCK__BEDROCK)
			setBlock(Vector3(x, TERRAIN__GRASS_Y, z), BLOCK__GRASS)

			#stone layer
			for y in range(TERRAIN__STONE_Y_MIN, TERRAIN__STONE_Y_MAX+1):
				setBlock(Vector3(x, y, z), BLOCK__STONE)

			#dirt layer
			for y in range(TERRAIN__DIRT_Y_MIN, TERRAIN__DIRT_Y_MAX+1):
				setBlock(Vector3(x, y, z), BLOCK__DIRT)






# -------- EXE --------

#ini
func _ready() -> void:
	terrain_genNew()



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
