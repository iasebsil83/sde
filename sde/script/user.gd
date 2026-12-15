extends Camera3D



# -------- GBL DCL --------

#cfg: movements & rotation
const MOVE_SPEED   := 10.0
const ROTATE_SPEED := 0.01
const ROTATE_X_MIN := deg_to_rad(-30)
const ROTATE_X_MAX := deg_to_rad( 30)

#cfg: main menu
const MAIN_MENU__SPAWN_DISTANCE := 1.2

#inputs
@onready var head_rotateX   := 0.0
@onready var head_rotateY   := 0.0
@onready var hand_rotateX   := 0.0
@onready var hand_rotateY   := 0.0
@onready var hand_select    := false
@onready var hand_zoomOut   := false
@onready var hand_scroll    := 0.0
@onready var hand_rayExtend := 0.0
@onready var moveX          := 0.0
@onready var moveZ          := 0.0

#menus
const MENU_GUI__MAIN      := preload("res://gui/scene/menu_main.tscn")
const MENU_GUI__NEW_PANEL := preload("res://gui/scene/menu_newPanel.tscn")
const MENU_ID__NONE      := -1
const MENU_ID__MAIN      :=  0
const MENU_ID__NEW_PANEL :=  1
@onready var menu_id          := -1
@onready var menu_selection   :=  0

#ray
const RAY__SZ_MAX   := 10
@onready var ray_sz := 0.0

#attr
@onready var id                    := 0
@onready var subScene_panelID      := -1
@onready var framesSinceLastUpdate := 0

#world / panel / GUI
const worldGUI  := preload("res://sde/scene/worldGUI.tscn")
const panel_typ := preload("res://sde/script/panel.gd")






# -------- TOOLS --------

#movements
func move(deltaPos:Vector3):
	position += deltaPos
	for p in get_tree().root.get_node("sde/panels").get_children():
		if p.pinID == id:
			p.position += deltaPos

func turnX(deltaRot:float):
	rotation.x = clamp(rotation.x + deltaRot, ROTATE_X_MIN, ROTATE_X_MAX)
	for p in get_tree().root.get_node("sde/panels").get_children():
		if p.pinID == id:
			p.rotation.x = clamp(p.rotation.x + deltaRot, ROTATE_X_MIN, ROTATE_X_MAX)

func turnY(deltaRot:float):
	rotation.y += deltaRot
	for p in get_tree().root.get_node("sde/panels").get_children():
		if p.pinID == id:
			p.rotation.y += deltaRot



#user menu
func menu_open():
	var menu:MeshInstance3D = worldGUI.instantiate()
	menu.name               = "menu"
	menu.global_position    = position + transform.basis.z * MAIN_MENU__SPAWN_DISTANCE
	menu.global_rotation    = rotation + Vector3(0, PI, 0)
	add_child(menu)

	#main menu
	menu_switch(MENU_ID__MAIN)

func menu_close():
	$menu.queue_free()

	#no longer in any menu
	menu_id = MENU_ID__NONE

func menu_switch(menu_tgtId:int):
	var subViewPort:SubViewport = $menu.get_child(0)

	#rm prev GUI
	for c in subViewPort.get_children():
		c.queue_free()

	#select new GUI
	match menu_tgtId:
		MENU_ID__MAIN:
			subViewPort.add_child(MENU_GUI__MAIN.instantiate())
		MENU_ID__NEW_PANEL:
			subViewPort.add_child(MENU_GUI__NEW_PANEL.instantiate())

	#update controllers
	menu_id        = menu_tgtId
	menu_selection = 0






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(delta: float) -> void:

	#movements
	if moveZ != 0.0:
		move(transform.basis.z * moveZ * MOVE_SPEED * delta)
		moveZ = 0.0
	if moveX != 0.0:
		move(transform.basis.x * moveX * MOVE_SPEED * delta)
		moveX = 0.0

	#rotations
	if head_rotateX != 0.0:
		turnX(head_rotateX * ROTATE_SPEED * delta)
		head_rotateX = 0.0
	if head_rotateY != 0.0:
		turnY(head_rotateY * ROTATE_SPEED * delta)
		head_rotateY = 0.0

	#select btn
	if hand_select:
		$sound/handSelect.play()
		match menu_id:
			MENU_ID__NONE:
				pass
			MENU_ID__MAIN:
				menu_switch(MENU_ID__NEW_PANEL) #<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< tmp, just for testing now, that's not the right behavior
			MENU_ID__NEW_PANEL:
				pass
		hand_select = false

	#zooming out
	if hand_zoomOut:
		$sound/handZoomOut.play()
		hand_zoomOut = false

		#inside a scene: get out
		if subScene_panelID != -1:
			print("Going back in global scene.")
			subScene_panelID = 0

		#outside a scene: menu interactions
		else:
			match menu_id:
				MENU_ID__NONE:
					menu_open()
				MENU_ID__MAIN:
					menu_close()
				MENU_ID__NEW_PANEL:
					pass

	#scroll
	if hand_scroll != 0.0:

		#get scroll limit
		var maxEntryIdx := -1
		match menu_id:
			MENU_ID__NONE:
				pass
			MENU_ID__MAIN:
				maxEntryIdx = get_node("menu/GUI/main/entries").get_child_count()-2
			MENU_ID__NEW_PANEL:
				maxEntryIdx = get_node("menu/GUI/main/entries").get_child_count()-2

		#apply scroll under limitations
		menu_selection += int(hand_scroll)
		if menu_selection == -1:
			menu_selection = 0
		elif maxEntryIdx != -1:
			if menu_selection > maxEntryIdx:
				menu_selection = maxEntryIdx
		print("menu_selection - scroll update: %d" % menu_selection)
		hand_scroll = 0.0

	#ray extend
	if hand_rayExtend != 0.0:
		ray_sz += int(hand_rayExtend)
		if ray_sz < 0:             ray_sz = 0
		elif ray_sz < RAY__SZ_MAX: ray_sz = RAY__SZ_MAX
		print("ray sz update: %d" % ray_sz)
		hand_rayExtend = 0.0
