extends Node3D



# -------- GBL DCL --------

#cfg: movements
const MOVE_SPEED   := 10.0
const ROTATE_SPEED := 0.01
const ROTATE_X_MIN := deg_to_rad(-70)
const ROTATE_X_MAX := deg_to_rad( 70)

#cfg: ray
const RAY__LEN_MIN      :=  1.0
const RAY__LEN_MAX      := 10.0
const RAY__EXTEND_RATIO :=  0.8 #0.2m

#cfg: paths
const MENU_ENTRIES_PATH := "menu/GUI/main/entries"

#inputs
@onready var moveX     := 0.0
@onready var moveY     := 0.0
@onready var moveZ     := 0.0
@onready var rotateX   := 0.0
@onready var rotateY   := 0.0
@onready var select    := false
@onready var askMenu   := false
@onready var scroll    := 0.0
@onready var rayExtend := 0.0






# -------- WORLD INTERACTIONS --------

#world interactions
func interactWithWorld():
	print("[DEBUG] hand " + str(get_path()) + " interacting with world")
	pass

	#inside a scene: get out
	#if user.subScene_panelID != -1:
	#	print("Going back in global scene.")
	#	user.subScene_panelID = 0

	#outside a scene: menu interactions
	#else:
	#	pass






# -------- EXE --------

#ini
func _ready() -> void:

	#ini laser
	$ray.length = RAY__LEN_MIN
	$ray.requestMeshUpdate()



#run
func customProcess(user, delta):



	#movements
	if moveX != 0.0:
		position += transform.basis.x * moveX * MOVE_SPEED * delta
		moveX = 0.0
	if moveY != 0.0:
		position += transform.basis.y * moveY * MOVE_SPEED * delta
		moveY = 0.0
	if moveZ != 0.0:
		position += transform.basis.z * moveZ * MOVE_SPEED * delta
		moveZ = 0.0

	#rotations
	if rotateX != 0.0:
		rotation.x = clamp(
			rotation.x + rotateX * ROTATE_SPEED * delta,
			ROTATE_X_MIN, ROTATE_X_MAX
		)
		rotateX = 0.0
	if rotateY != 0.0:
		rotation.y += rotateY * ROTATE_SPEED * delta
		rotateY = 0.0



	#input: select
	if select:
		select = false
		user.get_node("sound/hand_select").play()
		print("[DEBUG] hand " + str(get_path()) + " select")

		#depending on cur menu
		match user.menu_id:
			user.MENU_ID__NONE:
				interactWithWorld()
			user.MENU_ID__MAIN:
				user.menu_switch(user.MENU_ID__NEW_PANEL) #<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< tmp, just for testing now, that's not the right behavior
			user.MENU_ID__NEW_PANEL:
				var panels:Node3D        = user.panels
				var newPanel_name:String = panels.addEmpty(
					global_position - (transform.basis.z * user.MAIN_MENU__SPAWN_DISTANCE),
					global_rotation
				)
				panels.get_node(newPanel_name).setSubScene(
					panels.SUBSCENES[panels.SUBSCENE__CRAFTYCUBE].instantiate(),
					false, true
				)



	#input: ask menu
	if askMenu:
		askMenu = false
		user.get_node("sound/hand_askMenu").play()
		print("[DEBUG] hand " + str(get_path()) + " ask menu")

		#depending on cur menu
		match user.menu_id:
			user.MENU_ID__NONE:
				print("open menu")
				user.menu_open()
			user.MENU_ID__MAIN:
				print("close menu")
				user.menu_close()
			user.MENU_ID__NEW_PANEL:
				user.menu_switch(user.MENU_ID__MAIN)



	#input: scroll
	if scroll != 0.0:
		print("[DEBUG] hand " + str(get_path()) + " scrolled")

		#get scroll limit
		var maxEntryIdx := -1
		match user.menu_id:
			user.MENU_ID__NONE:
				pass
			user.MENU_ID__MAIN:
				maxEntryIdx = user.get_node(MENU_ENTRIES_PATH).get_child_count()-2
			user.MENU_ID__NEW_PANEL:
				maxEntryIdx = user.get_node(MENU_ENTRIES_PATH).get_child_count()-2

		#apply scroll under limitations
		user.menu_selection += int(scroll)
		if user.menu_selection == -1:
			user.menu_selection = 0
		elif maxEntryIdx != -1:
			if user.menu_selection > maxEntryIdx:
				user.menu_selection = maxEntryIdx
		print("[DEBUG] menu_selection - scroll update: %d" % user.menu_selection)
		scroll = 0.0



	#input: ray extend
	if rayExtend != 0.0:
		var rayLen_cur:float = $ray.length
		var rayLen_new:float = rayLen_cur - (rayExtend * RAY__EXTEND_RATIO)
		#print("[DEBUG] hand " + str(get_path()) + " extended ray (%f,%f,%f) %f => %f" % [rayLen_cur, rayExtend, RAY__EXTEND_RATIO, $ray.length, rayLen_new])
		if   rayLen_new < RAY__LEN_MIN: rayLen_new = RAY__LEN_MIN
		elif rayLen_new > RAY__LEN_MAX: rayLen_new = RAY__LEN_MAX
		#print("[DEBUG] ray len update: %f" % rayLen_new)
		$ray.length = rayLen_new
		$ray.requestMeshUpdate()
		rayExtend = 0.0



#run
func _process(_delta: float) -> void:
	pass
