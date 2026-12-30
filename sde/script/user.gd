extends Camera3D



# -------- GBL DCL --------

#cfg: movements & rotation
const MOVE_SPEED   := 10.0
const ROTATE_SPEED := 0.01
const ROTATE_X_MIN := deg_to_rad(-60)
const ROTATE_X_MAX := deg_to_rad( 60)

#cfg: main menu
const MAIN_MENU__SPAWN_DISTANCE := 2.1

#menus
const MENU_GUI__MAIN      := preload("res://gui/scene/menu_main.tscn")
const MENU_GUI__NEW_PANEL := preload("res://gui/scene/menu_newPanel.tscn")
const MENU_ID__NONE       := -1
const MENU_ID__MAIN       :=  0
const MENU_ID__NEW_PANEL  :=  1
@onready var menu_id        := -1
@onready var menu_selection :=  0

#inputs
@onready var moveX   := 0.0
@onready var moveY   := 0.0
@onready var moveZ   := 0.0
@onready var rotateX := 0.0
@onready var rotateY := 0.0

#acs
@onready var panels

#attr
@onready var id                    :=  0
@onready var subScene_panelID      := -1
@onready var framesSinceLastUpdate :=  0

#world / panel / GUI
const panel_typ := preload("res://sde/script/panel.gd")






# -------- TOOLS --------

#movements
func move(deltaPos:Vector3):
	position += deltaPos
	for p in panels.get_children():
		if p.pinID == id:
			p.position += deltaPos

func turnX(deltaRot:float):
	rotation.x = clamp(rotation.x + deltaRot, ROTATE_X_MIN, ROTATE_X_MAX)
	for p in panels.get_children():
		if p.pinID == id:
			p.rotation.x = clamp(p.rotation.x + deltaRot, ROTATE_X_MIN, ROTATE_X_MAX)

func turnY(deltaRot:float):
	rotation.y += deltaRot
	for p in panels.get_children():
		if p.pinID == id:
			p.rotation.y += deltaRot



#user menu
func menu_open():
	panels.addEmpty(
		position - (transform.basis.z * MAIN_MENU__SPAWN_DISTANCE),
		rotation,
		self, "menu" #following, customName (no need to set GUI now, we add it just below with menu_switch()
	)
	menu_switch(MENU_ID__MAIN)

func menu_close():
	$menu.queue_free()
	menu_id = MENU_ID__NONE #no longer in any menu

func menu_switch(menu_tgtId:int):
	var subScene:Node
	match menu_tgtId:
		MENU_ID__MAIN:
			subScene = MENU_GUI__MAIN.instantiate()
		MENU_ID__NEW_PANEL:
			subScene = MENU_GUI__NEW_PANEL.instantiate()
		_:
			print("[WARN ] Can't switch to menu with unknown id %d." % menu_tgtId)
			return

	#set subScene
	get_node_or_null("menu").setSubScene(subScene)

	#update menu navigators
	menu_id        = menu_tgtId
	menu_selection = 0






# -------- EXE --------

#ini
func _ready() -> void:
	panels = get_tree().root.get_node("sde/panels") #acs

	#set helper panel texture
	var helperPanel_mat := StandardMaterial3D.new()
	helperPanel_mat.albedo_texture = $helperPanel/subViewport.get_texture()
	helperPanel_mat.transparency   = BaseMaterial3D.TRANSPARENCY_ALPHA
	$helperPanel.material_override = helperPanel_mat



#run
func _process(delta: float) -> void:

	#movements
	if moveX != 0.0:
		move(transform.basis.x * moveX * MOVE_SPEED * delta)
		moveX = 0.0
	if moveY != 0.0:
		move(transform.basis.y * moveY * MOVE_SPEED * delta) #updward!
		moveY = 0.0
	if moveZ != 0.0:
		move(transform.basis.z * moveZ * MOVE_SPEED * delta)
		moveZ = 0.0

	#rotations
	if rotateX != 0.0:
		turnX(rotateX * ROTATE_SPEED * delta)
		rotateX = 0.0
	if rotateY != 0.0:
		turnY(rotateY * ROTATE_SPEED * delta)
		rotateY = 0.0

	#process each hand exe
	$handL.customProcess(self, delta)
	$handR.customProcess(self, delta)
