extends Node3D
class_name NexusWaystone
## Persistent exploration puzzle marker attached to one of the ancient Nexus stones.

@export var waystone_id: String = "east"
var glow: MeshInstance3D

func _ready() -> void:
    add_to_group("nexus_waystone")
    var ring := TorusMesh.new()
    ring.inner_radius = 0.38
    ring.outer_radius = 0.48
    var ring_instance := MeshInstance3D.new()
    ring_instance.mesh = ring
    ring_instance.position.y = 1.55
    ring_instance.material_override = _glow_material(Color(0.2, 0.8, 1.0))
    add_child(ring_instance)

    var orb_mesh := SphereMesh.new()
    orb_mesh.radius = 0.2
    orb_mesh.height = 0.4
    glow = MeshInstance3D.new()
    glow.mesh = orb_mesh
    glow.position.y = 1.55
    glow.material_override = _glow_material(Color(0.5, 0.28, 1.0))
    add_child(glow)

    var label := Label3D.new()
    label.text = "WAYSTONE"
    label.position.y = 2.25
    label.font_size = 25
    label.pixel_size = 0.009
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.modulate = Color(0.65, 0.9, 1.0)
    add_child(label)

    refresh_state()

func _process(delta: float) -> void:
    if visible and glow != null:
        glow.rotate_y(delta * 1.2)
        glow.position.y = 1.55 + sin(Time.get_ticks_msec() * 0.0018) * 0.08

func _glow_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.emission_enabled = true
    material.emission = color
    material.emission_energy_multiplier = 2.0
    metallic_material(material)
    return material

func metallic_material(material: StandardMaterial3D) -> void:
    material.metallic = 0.2
    material.roughness = 0.28

func is_activated() -> bool:
    return SaveService.get_flag("waystone_" + waystone_id)

func activate() -> bool:
    if is_activated():
        return false
    if not SaveService.set_flag("waystone_" + waystone_id, true):
        return false
    refresh_state()
    return true

func refresh_state() -> void:
    visible = not is_activated()
