
extends Node3D

var car: Node3D
var hud: Label
var speed := 0.0
var money := 0
var accelerating := false
var braking := false
var left_pressed := false
var right_pressed := false
var delivery_z := -180.0
var delivered := false

const MAX_SPEED := 24.0
const CAR_MODEL_PATH := "res://pride_151_pickup.glb"

func _ready() -> void:
    _make_world()
    _make_car()
    _make_ui()

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.9
    return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
    var n := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    n.mesh = mesh
    n.position = pos
    n.material_override = _mat(color)
    parent.add_child(n)

func _make_world() -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY

    var sky := Sky.new()
    sky.sky_material = ProceduralSkyMaterial.new()
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.65, 0.68, 0.72)
    env.ambient_light_energy = 0.8
    env_node.environment = env
    add_child(env_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.shadow_enabled = true
    add_child(sun)

    _box(self, Vector3(0, -0.3, -95), Vector3(18, 0.5, 310), Color(0.25, 0.26, 0.27))
    _box(self, Vector3(-10, -0.1, -95), Vector3(2, 0.3, 310), Color(0.48, 0.46, 0.40))
    _box(self, Vector3(10, -0.1, -95), Vector3(2, 0.3, 310), Color(0.48, 0.46, 0.40))

    for z in range(10, -250, -12):
        _box(self, Vector3(-4.5, 0.0, z), Vector3(0.14, 0.04, 5.5), Color(0.95, 0.90, 0.72))
        _box(self, Vector3(4.5, 0.0, z), Vector3(0.14, 0.04, 5.5), Color(0.95, 0.90, 0.72))

    var colors := [
        Color(0.62, 0.56, 0.47),
        Color(0.68, 0.65, 0.58),
        Color(0.50, 0.55, 0.59),
        Color(0.72, 0.67, 0.57)
    ]

    for i in range(13):
        var z := 8.0 - float(i) * 20.0
        var h := 9.0 + float((i * 7) % 5) * 2.0
        _make_building(-16.0, z, h, colors[i % colors.size()])
        _make_building(16.0, z - 7.0, h + 2.0, colors[(i + 2) % colors.size()])
        _make_tree(-10.2, z - 9.0)
        _make_tree(10.2, z - 1.0)

    _box(self, Vector3(0, 0.06, delivery_z), Vector3(8, 0.08, 1.2), Color(0.12, 0.65, 0.25))

func _make_building(x: float, z: float, h: float, color: Color) -> void:
    var b := Node3D.new()
    b.position = Vector3(x, 0, z)
    add_child(b)

    _box(b, Vector3(0, h / 2.0, 0), Vector3(9, h, 12), color)
    _box(b, Vector3(0, h + 0.12, 0), Vector3(9.3, 0.24, 12.3), Color(0.30, 0.31, 0.32))

    for row in range(int(h / 2.5)):
        for col in range(2):
            _box(b, Vector3(4.52, 1.5 + row * 2.5, -3.0 + col * 5.5), Vector3(0.04, 1.0, 1.2), Color(0.17, 0.29, 0.38))

func _make_tree(x: float, z: float) -> void:
    var t := Node3D.new()
    t.position = Vector3(x, 0, z)
    add_child(t)

    _box(t, Vector3(0, 1, 0), Vector3(0.25, 2, 0.25), Color(0.28, 0.17, 0.09))

    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.0
    sphere.height = 2.0
    crown.mesh = sphere
    crown.position = Vector3(0, 2.7, 0)
    crown.material_override = _mat(Color(0.15, 0.36, 0.18))
    t.add_child(crown)

func _wheel(parent: Node3D, x: float, z: float) -> void:
    var w := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.42
    mesh.bottom_radius = 0.42
    mesh.height = 0.28
    w.mesh = mesh
    w.rotation_degrees.z = 90
    w.position = Vector3(x, 0.48, z)
    w.material_override = _mat(Color(0.045, 0.05, 0.055))
    parent.add_child(w)

func _make_car() -> void:
    car = Node3D.new()
    add_child(car)

    var model_scene = load(CAR_MODEL_PATH)

    if model_scene is PackedScene:
        var model := model_scene.instantiate() as Node3D
        if model != null:
            car.add_child(model)
            model.position = Vector3(0, -0.08, 0)
            model.scale = Vector3.ONE
        else:
            _make_fallback_car()
    else:
        push_warning("Pride model could not be loaded. Using fallback car.")
        _make_fallback_car()

    var camera := Camera3D.new()
    camera.position = Vector3(0, 5.5, 10.5)
    camera.fov = 70
    car.add_child(camera)
    camera.look_at(Vector3(0, 0.8, -12), Vector3.UP)
    camera.current = true

func _make_fallback_car() -> void:
    _box(car, Vector3(0, 0.68, 0), Vector3(1.95, 0.45, 4.1), Color(0.86, 0.87, 0.88))
    _box(car, Vector3(0, 1.32, -0.78), Vector3(1.82, 1.0, 1.75), Color(0.84, 0.87, 0.89))
    _box(car, Vector3(0, 1.40, 0.95), Vector3(1.82, 0.18, 1.7), Color(0.70, 0.72, 0.74))
    _box(car, Vector3(-0.88, 1.02, 0.95), Vector3(0.12, 0.55, 1.7), Color(0.78, 0.80, 0.82))
    _box(car, Vector3(0.88, 1.02, 0.95), Vector3(0.12, 0.55, 1.7), Color(0.78, 0.80, 0.82))
    _box(car, Vector3(0, 1.42, 0.10), Vector3(1.55, 0.62, 0.05), Color(0.18, 0.30, 0.38))
    _box(car, Vector3(0, 1.40, -1.67), Vector3(1.5, 0.58, 0.05), Color(0.18, 0.30, 0.38))
    _box(car, Vector3(-0.72, 1.45, -1.72), Vector3(0.22, 0.15, 0.08), Color(1.0, 0.93, 0.72))
    _box(car, Vector3(0.72, 1.45, -1.72), Vector3(0.22, 0.15, 0.08), Color(1.0, 0.93, 0.72))
    _box(car, Vector3(-0.72, 0.82, 2.06), Vector3(0.25, 0.18, 0.08), Color(0.75, 0.06, 0.04))
    _box(car, Vector3(0.72, 0.82, 2.06), Vector3(0.25, 0.18, 0.08), Color(0.75, 0.06, 0.04))

    for x in [-1.0, 1.0]:
        for z in [-1.35, 1.35]:
            _wheel(car, x, z)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(root)

    hud = Label.new()
    hud.position = Vector2(20, 18)
    hud.add_theme_font_size_override("font_size", 22)
    hud.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(hud)

    var help := Label.new()
    help.position = Vector2(20, 52)
    help.text = "به مقصد سبز برس و بار را تحویل بده"
    help.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(help)

    _button(root, "◀", Vector2(22, -100), true, "left")
    _button(root, "▶", Vector2(112, -100), true, "right")
    _button(root, "گاز", Vector2(-110, -100), false, "gas")
    _button(root, "ترمز", Vector2(-205, -100), false, "brake")
    _button(root, "تحویل بار", Vector2(-145, -175), false, "deliver")

    _update_hud()

func _button(root: Control, caption: String, offset: Vector2, left_side: bool, action: String) -> void:
    var b := Button.new()
    b.text = caption
    b.size = Vector2(82, 62)
    b.add_theme_font_size_override("font_size", 18)

    if left_side:
        b.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    else:
        b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)

    b.position = offset
    root.add_child(b)

    if action == "gas":
        b.button_down.connect(func(): accelerating = true)
        b.button_up.connect(func(): accelerating = false)
    elif action == "brake":
        b.button_down.connect(func(): braking = true)
        b.button_up.connect(func(): braking = false)
    elif action == "left":
        b.button_down.connect(func(): left_pressed = true)
        b.button_up.connect(func(): left_pressed = false)
    elif action == "right":
        b.button_down.connect(func(): right_pressed = true)
        b.button_up.connect(func(): right_pressed = false)
    elif action == "deliver":
        b.pressed.connect(_deliver)

func _deliver() -> void:
    if delivered:
        return

    if absf(car.position.z - delivery_z) < 20.0:
        money += 3000000
        delivered = true
        _update_hud()
    else:
        hud.text = "هنوز به محل تحویل نرسیدی!"

func _update_hud() -> void:
    hud.text = "راننده تهران | پول: %d | سرعت: %d" % [money, int(speed * 3.6)]

func _process(delta: float) -> void:
    if accelerating:
        speed = minf(speed + 10.0 * delta, MAX_SPEED)
    else:
        speed = move_toward(speed, 0.0, 1.0 * delta)

    if braking:
        speed = move_toward(speed, 0.0, 22.0 * delta)

    var steer := 0.0

    if left_pressed:
        steer -= 1.0

    if right_pressed:
        steer += 1.0

    car.position.x = clampf(car.position.x + steer * delta * (2.0 + speed * 0.12), -6.0, 6.0)
    car.position.z -= speed * delta

    if not delivered and absf(car.position.z - delivery_z) < 20.0:
        hud.text = "به مقصد رسیدی! دکمه تحویل بار را بزن"
    else:
        _update_hud()

