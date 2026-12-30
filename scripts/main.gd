extends Node3D

var balance := 50000
var clock_minutes := 9.0 * 60.0
var active_sessions := {}
var money_label: Label
var status_label: Label
var time_label: Label
var hint_label: Label
var player: CharacterBody3D

func _ready() -> void:
    _build_world()
    _build_warnet()
    _build_player()
    _build_ui()
    _update_ui()

func _process(delta: float) -> void:
    clock_minutes += int(delta * 2.0)
    if clock_minutes >= 24 * 60:
        clock_minutes -= 24 * 60
    if time_label:
        time_label.text = "HARI 1  •  %02d:%02d" % [int(clock_minutes) / 60, int(clock_minutes) % 60]
    for computer in active_sessions.keys():
        active_sessions[computer] -= delta
        if active_sessions[computer] <= 0:
            balance += 5000
            active_sessions.erase(computer)
            _set_status("Sesi selesai. +Rp5.000")
            _update_ui()

func _box(object_name: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = object_name
    body.position = pos
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.72
    mesh.material = material
    mesh_instance.mesh = mesh
    body.add_child(mesh_instance)
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    shape_node.shape = shape
    body.add_child(shape_node)
    return body

func _add_wall(pos: Vector3, size: Vector3, color: Color) -> void:
    add_child(_box("Dinding", pos, size, color))

func _build_world() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.62, 0.68, 0.78)
    env.ambient_light_energy = 0.65
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 0.8
    sun.shadow_enabled = true
    add_child(sun)

    var floor := _box("Lantai", Vector3(0, -0.15, 0), Vector3(14, 0.3, 12), Color(0.22, 0.24, 0.27))
    add_child(floor)
    _add_wall(Vector3(0, 2, -6), Vector3(14, 4, 0.25), Color(0.72, 0.72, 0.68))
    _add_wall(Vector3(-7, 2, 0), Vector3(0.25, 4, 12), Color(0.66, 0.69, 0.7))
    _add_wall(Vector3(7, 2, 0), Vector3(0.25, 4, 12), Color(0.66, 0.69, 0.7))
    _add_wall(Vector3(0, 2, 6), Vector3(14, 4, 0.25), Color(0.72, 0.72, 0.68))

    var ceiling := _box("Plafon", Vector3(0, 4.1, 0), Vector3(14, 0.2, 12), Color(0.82, 0.83, 0.8))
    add_child(ceiling)

    for x in [-4.0, 0.0, 4.0]:
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(x, 3.75, -1.5)
        lamp.light_color = Color(0.82, 0.9, 1.0)
        lamp.light_energy = 1.3
        lamp.omni_range = 6
        add_child(lamp)

func _build_warnet() -> void:
    for row in range(2):
        for col in range(3):
            var x := -4.0 + col * 4.0
            var z := -3.7 + row * 7.0
            _make_computer_station(Vector3(x, 0, z), "PC-%02d" % (row * 3 + col + 1))

    add_child(_box("Meja kasir", Vector3(0, 0.65, 4.8), Vector3(3.0, 1.3, 0.8), Color(0.28, 0.17, 0.11)))
    add_child(_box("Papan nama", Vector3(0, 2.8, -5.82), Vector3(4.2, 0.8, 0.12), Color(0.04, 0.12, 0.18)))
    var sign_text := Label3D.new()
    sign_text.text = "WARNET  •  GAME ZONE"
    sign_text.position = Vector3(0, 2.8, -5.72)
    sign_text.font_size = 48
    sign_text.modulate = Color(0.25, 0.85, 1.0)
    sign_text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    add_child(sign_text)

    for p in [Vector3(-5.8, 0, 4.8), Vector3(5.8, 0, -4.8)]:
        add_child(_box("Pot tanaman", p + Vector3(0, 0.25, 0), Vector3(0.7, 0.5, 0.7), Color(0.35, 0.2, 0.12)))
        var plant := _box("Daun", p + Vector3(0, 0.9, 0), Vector3(0.45, 1.0, 0.45), Color(0.12, 0.35, 0.18))
        add_child(plant)

func _make_computer_station(pos: Vector3, pc_name: String) -> void:
    add_child(_box("Meja " + pc_name, pos + Vector3(0, 0.75, 0), Vector3(2.4, 0.12, 1.0), Color(0.30, 0.20, 0.14)))
    var leg_mat := Color(0.12, 0.13, 0.15)
    for dx in [-1.0, 1.0]:
        for dz in [-0.35, 0.35]:
            add_child(_box("Kaki meja", pos + Vector3(dx, 0.35, dz), Vector3(0.09, 0.7, 0.09), leg_mat))

    var monitor := _box(pc_name, pos + Vector3(0, 1.45, -0.22), Vector3(0.95, 0.62, 0.12), Color(0.025, 0.035, 0.045))
    monitor.add_to_group("computers")
    monitor.set_meta("pc_name", pc_name)
    monitor.set_meta("hourly_price", 5000)
    add_child(monitor)
    var screen := _box("Layar " + pc_name, pos + Vector3(0, 1.46, -0.145), Vector3(0.82, 0.48, 0.025), Color(0.05, 0.42, 0.55))
    screen.add_to_group("computers")
    screen.set_meta("pc_name", pc_name)
    screen.set_meta("hourly_price", 5000)
    add_child(screen)
    add_child(_box("Keyboard", pos + Vector3(0, 0.86, 0.18), Vector3(0.72, 0.045, 0.25), Color(0.06, 0.07, 0.08)))
    add_child(_box("Mouse", pos + Vector3(0.55, 0.88, 0.18), Vector3(0.12, 0.06, 0.18), Color(0.08, 0.08, 0.09)))

    add_child(_box("Kursi", pos + Vector3(0, 0.55, 1.15), Vector3(0.75, 0.15, 0.75), Color(0.08, 0.1, 0.13)))
    add_child(_box("Sandaran kursi", pos + Vector3(0, 1.05, 1.48), Vector3(0.75, 0.95, 0.15), Color(0.08, 0.1, 0.13)))

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 0.1, 4.0)
    var collider := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.32
    capsule.height = 1.7
    collider.shape = capsule
    collider.position.y = 0.85
    player.add_child(collider)

    var camera := Camera3D.new()
    camera.name = "Camera3D"
    camera.position.y = 1.55
    camera.current = true
    camera.fov = 78
    player.add_child(camera)

    player.set_script(load("res://scripts/player.gd"))
    add_child(player)
    player.interact_requested.connect(_on_interact_requested)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(root)

    money_label = _label(root, "UANG  Rp50.000", Vector2(24, 20), 26, Color(0.45, 1.0, 0.65))
    time_label = _label(root, "HARI 1  •  09:00", Vector2(24, 58), 18, Color.WHITE)
    status_label = _label(root, "Selamat datang di warnetmu!", Vector2(24, 92), 18, Color(0.9, 0.92, 1))
    hint_label = _label(root, "Dekati monitor lalu tekan INTERAKSI", Vector2(24, -55), 17, Color(0.95, 0.9, 0.65))
    hint_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    hint_label.position = Vector2(24, -54)

    var cross := _label(root, "+", Vector2.ZERO, 30, Color.WHITE)
    cross.set_anchors_preset(Control.PRESET_CENTER)
    cross.position = Vector2(-7, -20)

    var interact := Button.new()
    interact.text = "INTERAKSI"
    interact.custom_minimum_size = Vector2(150, 58)
    interact.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    interact.position = Vector2(-178, -92)
    interact.pressed.connect(_on_interact_requested)
    root.add_child(interact)

    var run := Button.new()
    run.text = "LARI"
    run.custom_minimum_size = Vector2(100, 48)
    run.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    run.position = Vector2(-178, -158)
    run.button_down.connect(func(): player.set_meta("running", true))
    run.button_up.connect(func(): player.set_meta("running", false))
    root.add_child(run)

    var help := _label(root, "KIRI: GERAK  •  KANAN: LIHAT", Vector2(24, -95), 15, Color(0.85, 0.88, 0.92))
    help.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    help.position = Vector2(24, -95)

func _label(parent: Control, value: String, pos: Vector2, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = value
    label.position = pos
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    parent.add_child(label)
    return label

func _on_interact_requested() -> void:
    var camera: Camera3D = player.get_node("Camera3D")
    var from := camera.global_position
    var to := from + -camera.global_transform.basis.z * 3.2
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.collide_with_areas = true
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        _set_status("Tidak ada komputer di depanmu.")
        return
    var target: Object = hit.collider
    if not target.is_in_group("computers"):
        _set_status("Arahkan pandangan ke monitor komputer.")
        return
    if active_sessions.has(target):
        _set_status(str(target.get_meta("pc_name")) + " sedang digunakan.")
        return
    active_sessions[target] = 12.0
    _set_status("Memulai sesi " + str(target.get_meta("pc_name")) + " • tunggu 12 detik.")
    _update_ui()

func _set_status(message: String) -> void:
    if status_label:
        status_label.text = message

func _update_ui() -> void:
    if money_label:
        money_label.text = "UANG  Rp%0.0f" % balance
