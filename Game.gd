extends Node3D

var car: Node3D
var camera: Camera3D
var speed := 0.0
var money := 0
var job_done := false
var hud: Label

func _ready() -> void:
    _make_world()
    _make_car()
    _make_ui()

func _make_world() -> void:
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(90, 90)
    ground.mesh = plane
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.20, 0.22, 0.23)
    ground.material_override = mat
    add_child(ground)
    for i in range(-4, 5):
        _box(Vector3(i * 8.0, 0.08, 0), Vector3(0.12, 0.02, 90), Color(0.95, 0.85, 0.25))
    for i in range(12):
        var h := randf_range(4.0, 13.0)
        _box(Vector3(randf_range(-35,35), h/2, randf_range(-35,35)), Vector3(5,h,5), Color(0.48,0.50,0.53))
    _box(Vector3(0,0.12,-12), Vector3(10,0.04,0.18), Color.WHITE)

func _box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    var m := BoxMesh.new()
    m.size = size
    n.mesh = m
    n.position = pos
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    n.material_override = material
    add_child(n)
    return n

func _make_car() -> void:
    car = Node3D.new()
    add_child(car)
    _box_car_part(Vector3(0,0.65,0), Vector3(2.0,0.8,3.7), Color(0.88,0.89,0.9))
    _box_car_part(Vector3(0,1.25,0.55), Vector3(1.7,0.7,1.6), Color(0.75,0.85,0.9))
    _box_car_part(Vector3(0,0.95,-1.25), Vector3(1.85,0.35,1.0), Color(0.82,0.83,0.84))
    camera = Camera3D.new()
    camera.position = Vector3(0,4,8)
    camera.rotation_degrees = Vector3(-18,0,0)
    car.add_child(camera)
    camera.current = true

func _box_car_part(pos: Vector3, size: Vector3, color: Color) -> void:
    var n := MeshInstance3D.new()
    var m := BoxMesh.new()
    m.size = size
    n.mesh = m
    n.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    n.material_override = mat
    car.add_child(n)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    hud = Label.new()
    hud.position = Vector2(20,20)
    hud.add_theme_font_size_override("font_size", 24)
    hud.text = "راننده تهران | پول: 0 | سرعت: 0"
    layer.add_child(hud)
    var help := Label.new()
    help.position = Vector2(20,60)
    help.text = "حرکت: دکمه های پایین | این نسخه نمونه اولیه است"
    layer.add_child(help)
    _button(layer, "گاز", Vector2(30, -110), func(): speed = min(speed + 0.5, 12.0))
    _button(layer, "ترمز", Vector2(145, -110), func(): speed = max(speed - 1.0, 0.0))
    _button(layer, "تحویل بار", Vector2(270, -110), func(): money += 500000)

func _button(layer: CanvasLayer, title: String, pos: Vector2, action: Callable) -> void:
    var b := Button.new()
    b.text = title
    b.position = Vector2(pos.x, get_viewport().get_visible_rect().size.y + pos.y)
    b.size = Vector2(105, 65)
    b.pressed.connect(action)
    layer.add_child(b)

func _process(delta: float) -> void:
    if car:
        car.position.z -= speed * delta
        hud.text = "راننده تهران | پول: %d | سرعت: %d" % [money, int(speed * 10)]
