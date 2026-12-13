extends Camera3D



# -------- GBL DCL --------

#cfg: movements & rotation
const MOVE_SPEED   := 10.0
const ROTATE_SPEED := 0.01
const ROTATE_X_MIN := deg_to_rad(-30)
const ROTATE_X_MAX := deg_to_rad( 30)

#inputs
@onready var head_rotateX := 0.0
@onready var head_rotateY := 0.0
@onready var hand_rotateX := 0.0
@onready var hand_rotateY := 0.0
@onready var hand_select  := false
@onready var hand_zoomOut := false
@onready var hand_scroll  := 0.0
@onready var moveX        := 0.0
@onready var moveZ        := 0.0

#criteria for keeping alive
@onready var framesSinceLastUpdate = 0






# -------- EXE --------

#ini
func _ready() -> void:
	pass



#run
func _process(delta: float) -> void:

	#movements
	if moveZ != 0.0:
		position += transform.basis.z * moveZ * MOVE_SPEED * delta
		moveZ = 0.0
	if moveX != 0.0:
		position += transform.basis.x * moveX * MOVE_SPEED * delta
		moveX = 0.0

	#rotations
	if head_rotateX != 0.0:
		rotation.x = clamp(
			rotation.x + (head_rotateX * ROTATE_SPEED * delta),
			ROTATE_X_MIN,
			ROTATE_X_MAX
		)
		head_rotateX = 0.0
	if head_rotateY != 0.0:
		rotation.y += head_rotateY * ROTATE_SPEED * delta
		head_rotateY = 0.0

	#select btn
	if hand_select:
		hand_select = false

	#zooming out
	if hand_zoomOut:
		hand_zoomOut = false

	#scroll
	if hand_scroll != 0.0:
		hand_scroll = 0.0
