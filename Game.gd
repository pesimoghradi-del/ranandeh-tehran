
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
var car_model_loaded := false
var cameras: Array[Camera3D] = []
var camera_index := 0

const MAX_SPEED := 24.0
const CAR_MODEL_PATH := "res://pride_151_pickup.glb"

func _ready() -> void:
    _make_world()
    _make_car()
    _make_ui()

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 0.82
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
    env.ambient_light_color = Color(0.72, 0.74, 0.78)
    env.ambient_light_energy = 1.0
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = Color(0.58, 0.64, 0.70)
    env.fog_density = 0.0018
    env_node.environment = env
    add_child(env_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 90.0
    add_child(sun)

    _box(self, Vector3(0, -0.3, -95), Vector3(18, 0.5, 310), Color(0.19, 0.20, 0.21))
    _box(self, Vector3(-10, -0.1, -95), Vector3(2, 0.3, 310), Color(0.55, 0.52, 0.45))
    _box(self, Vector3(10, -0.1, -95), Vector3(2, 0.3, 310), Color(0.55, 0.52, 0.45))

    _box(self, Vector3(-9.05, 0.08, -95), Vector3(0.16, 0.16, 310), Color(0.72, 0.69, 0.61))
    _box(self, Vector3(9.05, 0.08, -95), Vector3(0.16, 0.16, 310), Color(0.72, 0.69, 0.61))
    _box(self, Vector3(0, -0.015, -95), Vector3(0.10, 0.025, 310), Color(0.30, 0.31, 0.32))

    for z in range(10, -250, -12):
        _box(self, Vector3(-4.5, 0.0, z), Vector3(0.14, 0.04, 5.5), Color(0.95, 0.91, 0.78))
        _box(self, Vector3(4.5, 0.0, z), Vector3(0.14, 0.04, 5.5), Color(0.95, 0.91, 0.78))

    var colors := [
        Color(0.72, 0.65, 0.53),
        Color(0.77, 0.75, 0.68),
        Color(0.56, 0.62, 0.66),
        Color(0.82, 0.77, 0.65),
        Color(0.67, 0.63, 0.58)
    ]

    for i in range(13):
        var z := 8.0 - float(i) * 20.0
        var h := 9.0 + float((i * 7) % 5) * 2.0
        _make_building(-16.0, z, h, colors[i % colors.size()], i)
        _make_building(16.0, z - 7.0, h + 2.0, colors[(i + 2) % colors.size()], i + 1)
        _make_tree(-10.2, z - 9.0)
        _make_tree(10.2, z - 1.0)

        if i % 2 == 0:
            _make_streetlight(-8.8, z - 4.0)
            _make_streetlight(8.8, z - 12.0)

    _box(self, Vector3(0, 0.06, delivery_z), Vector3(8, 0.08, 1.2), Color(0.12, 0.65, 0.25))

func _make_building(x: float, z: float, h: float, color: Color, style: int) -> void:
    var b := Node3D.new()
    b.position = Vector3(x, 0, z)
    add_child(b)

    var facade_x := -signf(x) * 4.56
    var glass := Color(0.12, 0.24, 0.31)
    var trim := Color(0.88, 0.84, 0.75)

    _box(b, Vector3(0, h / 2.0, 0), Vector3(9, h, 12), color)
    _box(b, Vector3(0, h + 0.15, 0), Vector3(9.35, 0.3, 12.35), Color(0.35, 0.34, 0.32))
    _box(b, Vector3(facade_x, 1.0, 0), Vector3(0.08, 2.0, 11.8), Color(0.35, 0.31, 0.27))

    _box(b, Vector3(facade_x, 1.45, -2.7), Vector3(0.10, 1.45, 2.6), glass)
    _box(b, Vector3(facade_x, 1.45, 1.2), Vector3(0.10, 1.45, 2.5), glass)
    _box(b, Vector3(facade_x * 1.01, 2.35, 0), Vector3(0.18, 0.22, 11.7), trim)
    _box(b, Vector3(facade_x * 1.02, 2.75, 0), Vector3(0.22, 0.48, 3.2), Color(0.20, 0.27, 0.30))

    var floors := int(h / 2.6)

    for row in range(1, floors):
        var y := 1.0 + float(row) * 2.45

        for col in range(3):
            var win_z := -4.0 + float(col) * 4.0
            _box(b, Vector3(facade_x, y, win_z), Vector3(0.10, 1.15, 1.45), glass)
            _box(b, Vector3(facade_x * 1.015, y - 0.66, win_z), Vector3(0.18, 0.10, 1.65), trim)

            if style % 3 == 0:
                _box(b, Vector3(facade_x * 1.02, y - 0.55, win_z), Vector3(0.32, 0.12, 1.7), Color(0.48, 0.46, 0.41))
                _box(b, Vector3(facade_x * 1.02, y - 0.25, win_z - 0.72), Vector3(0.25, 0.55, 0.08), trim)
                _box(b, Vector3(facade_x * 1.02, y - 0.25, win_z + 0.72), Vector3(0.25, 0.55, 0.08), trim)

    for row in range(1, floors):
        for side_z in [-5.0, 0.0, 5.0]:
            _box(b, Vector3(-signf(x) * 2.5, 1.0 + float(row) * 2.45, side_z), Vector3(1.3, 1.1, 0.08), glass)

    for row in range(1, floors):
        if (style + row) % 2 == 0:
            var balcony_y := 1.0 + float(row) * 2.45 - 0.35

            for balcony_z in [-3.8, 3.8]:
                _box(b, Vector3(facade_x * 1.04, balcony_y, balcony_z), Vector3(0.85, 0.12, 2.2), trim)
                _box(b, Vector3(facade_x * 1.08, balcony_y + 0.48, balcony_z - 1.0), Vector3(0.06, 0.85, 0.06), Color(0.24, 0.25, 0.25))
                _box(b, Vector3(facade_x * 1.08, balcony_y + 0.48, balcony_z + 1.0), Vector3(0.06, 0.85, 0.06), Color(0.24, 0.25, 0.25))
                _box(b, Vector3(facade_x * 1.08, balcony_y + 0.88, balcony_z), Vector3(0.06, 0.07, 2.05), Color(0.24, 0.25, 0.25))

    _box(b, Vector3(facade_x * 1.04, 1.0, -0.75), Vector3(0.13, 1.95, 1.05), Color(0.10, 0.16, 0.19))
    _box(b, Vector3(facade_x * 1.06, 2.18, 0.0), Vector3(0.16, 0.48, 3.6), Color(0.16, 0.28, 0.34))
    _box(b, Vector3(facade_x * 1.08, 2.48, 0.0), Vector3(0.20, 0.10, 3.8), Color(0.90, 0.72, 0.36))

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
    crown.material_override = _mat(Color(0.12, 0.31, 0.15))
    t.add_child(crown)

func _make_streetlight(x: float, z: float) -> void:
    var lamp := Node3D.new()
    lamp.position = Vector3(x, 0, z)
    add_child(lamp)

    _box(lamp, Vector3(0, 2.6, 0), Vector3(0.12, 5.2, 0.12), Color(0.20, 0.21, 0.22))
    _box(lamp, Vector3(-signf(x) * 0.45, 5.15, 0), Vector3(0.95, 0.12, 0.18), Color(0.20, 0.21, 0.22))
    _box(lamp, Vector3(-signf(x) * 0.85, 5.0, 0), Vector3(0.42, 0.22, 0.45), Color(0.94, 0.86, 0.62))

func _make_car() -> void:
    car = Node3D.new()
    add_child(car)

    var model_resource: Resource = ResourceLoader.load(CAR_MODEL_PATH, "", ResourceLoader.CACHE_MODE_REPLACE)

    if model_resource is PackedScene:
        var model_instance: Node = (model_resource as PackedScene).instantiate()
        var model_holder := Node3D.new()
        car.add_child(model_holder)
        model_holder.add_child(model_instance)

        if model_instance is Node3D:
            var model_node := model_instance as Node3D
            model_node.position = Vector3.ZERO
            model_node.rotation_degrees = Vector3.ZERO

        model_holder.position = Vector3(0.0, -0.08, 0.0)
        model_holder.scale = Vector3.ONE
        car_model_loaded = true
        print("Pride GLB loaded successfully: ", CAR_MODEL_PATH)
    else:
        push_error("Could not load Pride GLB at " + CAR_MODEL_PATH)
        _make_fallback_car()

    var chase := Camera3D.new()
    chase.position = Vector3(0, 4.2, 8.8)
    chase.fov = 64
    chase.near = 0.05
    chase.far = 450.0
    car.add_child(chase)
    chase.look_at(Vector3(0, 1.0, -8.0), Vector3.UP)
    cameras.append(chase)

    var front := Camera3D.new()
    front.position = Vector3(0, 2.5, -5.0)
    front.fov = 72
    car.add_child(front)
    front.look_at(Vector3(0, 1.0, 1.0), Vector3.UP)
    cameras.append(front)

    var cabin := Camera3D.new()
    cabin.position = Vector3(0, 1.25, -0.35)
    cabin.fov = 82
    car.add_child(cabin)
    cabin.look_at(Vector3(0, 1.25, -18.0), Vector3.UP)
    cameras.append(cabin)

    camera_index = 0
    cameras[camera_index].make_current()

func _switch_camera() -> void:
    if cameras.is_empty():
        return

    camera_index = (camera_index + 1) % cameras.size()
    cameras[camera_index].make_current()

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
    _button(root, "تغییر نما", Vector2(-245, -175), false, "camera")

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
    elif action == "camera":
        b.pressed.connect(_switch_camera)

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
    var model_text := "مدل وانت: بارگذاری شد" if car_model_loaded else "مدل وانت: جایگزین آزمایشی"
    hud.text = "%s | پول: %d | سرعت: %d" % [model_text, money, int(speed * 3.6)]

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


    
    

