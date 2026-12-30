extends CharacterBody3D

signal interact_requested

@export var walk_speed := 4.0
@export var run_speed := 6.5
@export var mouse_sensitivity := 0.0022
@export var gravity := 18.0

var camera: Camera3D
var move_touch_id := -1
var look_touch_id := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var screen_size := Vector2.ZERO
var touch_mode := false

func _ready() -> void:
    camera = get_node("Camera3D")
    screen_size = get_viewport().get_visible_rect().size
    touch_mode = DisplayServer.is_touchscreen_available()
    if not touch_mode:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        if not touch_mode:
            interact_requested.emit()
    elif event is InputEventKey and event.pressed:
        if event.keycode == KEY_E:
            interact_requested.emit()
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < screen_size.x * 0.48 and move_touch_id == -1:
                move_touch_id = event.index
                move_origin = event.position
                move_vector = Vector2.ZERO
            elif event.position.x >= screen_size.x * 0.48 and look_touch_id == -1:
                look_touch_id = event.index
        else:
            if event.index == move_touch_id:
                move_touch_id = -1
                move_vector = Vector2.ZERO
            if event.index == look_touch_id:
                look_touch_id = -1
    elif event is InputEventScreenDrag:
        if event.index == move_touch_id:
            move_vector = (event.position - move_origin).limit_length(85.0) / 85.0
        elif event.index == look_touch_id:
            _look(event.relative)

func _look(delta: Vector2) -> void:
    rotate_y(-delta.x * mouse_sensitivity)
    camera.rotate_x(-delta.y * mouse_sensitivity)
    camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-82), deg_to_rad(82))

func _physics_process(delta: float) -> void:
    var input_vector := Vector2.ZERO
    if touch_mode:
        input_vector = move_vector
    else:
        input_vector = Vector2(
            float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
            float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
        ).limit_length(1.0)
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    var speed := run_speed if (Input.is_key_pressed(KEY_SHIFT) or get_meta("running", false)) else walk_speed
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0
    move_and_slide()
