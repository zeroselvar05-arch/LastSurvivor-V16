extends Node3D
class_name NexusWayfinder
## Stylized non-combat guide character built from lightweight primitive meshes.

var orb: MeshInstance3D
var float_time: float = 0.0

func _ready() -> void:
    _build_character()

func _process(delta: float) -> void:
    float_time += delta
    if orb != null:
        orb.position.y = 2.15 + sin(float_time * 1.7) * 0.12
        orb.rotate_y(delta * 0.8)

func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.48
    if glow:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 1.7
    return material

func _mesh(mesh: PrimitiveMesh, material: Material, position: Vector3, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.material_override = material
    instance.position = position
    instance.scale = scale_value
    add_child(instance)
    return instance

func _build_character() -> void:
    var robe := _material(Color(0.12, 0.16, 0.32))
    var trim := _material(Color(0.28, 0.72, 0.86), true)
    var face := _material(Color(0.82, 0.72, 0.67))
    var hood := _material(Color(0.055, 0.07, 0.15))
    var body := CapsuleMesh.new()
    body.radius = 0.42
    body.height = 1.45
    _mesh(body, robe, Vector3(0, 0.92, 0))
    var head := SphereMesh.new()
    head.radius = 0.3
    head.height = 0.6
    _mesh(head, face, Vector3(0, 1.82, 0))
    var hood_mesh := SphereMesh.new()
    hood_mesh.radius = 0.35
    hood_mesh.height = 0.7
    _mesh(hood_mesh, hood, Vector3(0, 1.94, -0.1), Vector3(1.0, 1.0, 0.85))
    var collar := TorusMesh.new()
    collar.inner_radius = 0.31
    collar.outer_radius = 0.39
    _mesh(collar, trim, Vector3(0, 1.52, 0))
    var orb_mesh := SphereMesh.new()
    orb_mesh.radius = 0.16
    orb_mesh.height = 0.32
    orb = _mesh(orb_mesh, trim, Vector3(0.62, 2.15, 0))
    var label := Label3D.new()
    label.text = "NEXUS WAYFINDER"
    label.position = Vector3(0, 2.65, 0)
    label.font_size = 32
    label.pixel_size = 0.008
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = Color(0.7, 0.92, 1.0)
    add_child(label)
