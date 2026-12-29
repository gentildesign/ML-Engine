extends Camera3D
## Walks through the street: Z Q S D or arrows, mouse to look, Shift to run, Escape frees the mouse.

@export var speed := 2.2
var _turn := Vector2.ZERO
var _bob := 0.0
@onready var _eye := position.y

func _ready() -> void:
	_turn = Vector2(rotation.y, rotation.x)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_turn -= e.relative * 0.0022
		_turn.y = clampf(_turn.y, -1.3, 1.3)

func _process(dt: float) -> void:
	# Physical keys: the same place under the hand on French and English keyboards
	var x := Input.get_axis("ui_left", "ui_right") + float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	var z := Input.get_axis("ui_up", "ui_down") + float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	rotation = Vector3(_turn.y, _turn.x, 0)
	var way := Basis(Vector3.UP, _turn.x) * Vector3(x, 0, z).limit_length()
	if way.length() > 0.05:
		_bob += dt * (13.0 if Input.is_key_pressed(KEY_SHIFT) else 8.5)
		position += way * speed * (2.2 if Input.is_key_pressed(KEY_SHIFT) else 1.0) * dt
		position.x = clampf(position.x, -6.6, 6.6)
		position.z = clampf(position.z, -32.0, 6.0)
	position.y = _eye + sin(_bob) * 0.022
