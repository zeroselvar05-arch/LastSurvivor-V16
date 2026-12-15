extends Node3D

@onready var relic: MeshInstance3D = $Relic

func _process(delta: float) -> void:
    relic.rotate_y(delta * 0.35)
