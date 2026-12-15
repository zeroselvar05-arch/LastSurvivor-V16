extends Node3D
## First environment blockout for Nexus Frontier. All geometry is generated from primitives
## so the Android build has no external asset dependencies.

var stone: StandardMaterial3D
var dark_stone: StandardMaterial3D
var rune_glow: StandardMaterial3D
var crystal_mat: StandardMaterial3D
var grass: StandardMaterial3D

func _ready() -> void:
    stone = _material(Color(0.16, 0.19, 0.29), 0.08, 0.88)
    dark_stone = _material(Color(0.055, 0.065, 0.12), 0.18, 0.72)
    rune_glow = _material(Color(0.18, 0.72, 0.95), 0.45, 0.28, true)
    crystal_mat = _material(Color(0.46, 0.19, 0.9), 0.3, 0.25, true)
    grass = _material(Color(0.075, 0.16, 0.17), 0.0, 1.0)
    _build_outer_ruins()
    _build_waystones()
    _build_crystal_garden()
    _build_nexus_gate()

func _material(color: Color, metallic: float, roughness: float, emission: bool = false) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.metallic = metallic
    mat.roughness = roughness
    if emission:
        mat.emission_enabled = true
        mat.emission = color
        mat.emission_energy_multiplier = 1.6
    return mat

func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, rot_y: float = 0.0) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = mat
    mesh_instance.position = pos
    mesh_instance.rotation.y = rot_y
    parent.add_child(mesh_instance)
    return mesh_instance

func _cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, mat: Material, sides: int = 8) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = sides
    mesh_instance.mesh = mesh
    mesh_instance.material_override = mat
    mesh_instance.position = pos
    parent.add_child(mesh_instance)
    return mesh_instance

func _build_outer_ruins() -> void:
    for i in range(12):
        var angle := TAU * float(i) / 12.0
        var radius := 15.0
        var p := Vector3(cos(angle) * radius, -0.05, sin(angle) * radius)
        var pillar_height := 2.4 + float(i % 3) * 0.55
        _box(self, p + Vector3(0, pillar_height * 0.5, 0), Vector3(1.0, pillar_height, 1.0), stone, angle)
        _box(self, p + Vector3(0, pillar_height + 0.12, 0), Vector3(1.35, 0.24, 1.35), dark_stone, angle)

func _build_waystones() -> void:
    for i in range(7):
        var angle := TAU * float(i) / 7.0
        var p := Vector3(cos(angle) * 8.0, 0.0, sin(angle) * 8.0)
        _cylinder(self, p + Vector3(0, 0.65, 0), 0.48, 1.3, dark_stone, 6)
        _box(self, p + Vector3(0, 1.34, 0), Vector3(0.72, 0.12, 0.72), rune_glow, angle)

func _build_crystal_garden() -> void:
    for i in range(9):
        var angle := TAU * float(i) / 9.0
        var radius := 5.0 + float(i % 3) * 0.65
        var p := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
        var crystal := _cylinder(self, p + Vector3(0, 0.85 + float(i % 2) * 0.3, 0), 0.28, 1.7 + float(i % 3) * 0.45, crystal_mat, 5)
        crystal.rotation.z = 0.16 if i % 2 == 0 else -0.16
        _cylinder(self, p + Vector3(0, 0.12, 0), 0.58, 0.24, dark_stone, 7)

func _build_nexus_gate() -> void:
    _box(self, Vector3(0, 2.5, -10.0), Vector3(6.5, 0.45, 0.7), dark_stone)
    _box(self, Vector3(-2.8, 1.25, -10.0), Vector3(0.55, 2.5, 0.8), stone)
    _box(self, Vector3(2.8, 1.25, -10.0), Vector3(0.55, 2.5, 0.8), stone)
    _box(self, Vector3(0, 2.55, -9.55), Vector3(4.9, 0.12, 0.12), rune_glow)
    _box(self, Vector3(0, 0.08, -10.0), Vector3(5.4, 0.12, 2.0), grass)
