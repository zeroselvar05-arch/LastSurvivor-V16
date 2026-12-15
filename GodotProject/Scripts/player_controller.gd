extends CharacterBody3D
class_name LastSurvivorPlayer

@export var move_speed: float = 5.2
@export var acceleration: float = 18.0
@export var gravity: float = 18.0
@export var camera_sensitivity: float = 0.004
@export var min_camera_pitch: float = -0.85
@export var max_camera_pitch: float = 0.35

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Camera3D
var joystick: Control
var camera_yaw: float = 0.0
var camera_pitch: float = -0.12

func _ready() -> void:
    camera_yaw = rotation.y
    var checkpoint := SaveService.get_player_checkpoint()
    if not checkpoint.is_empty():
        global_position = checkpoint.get("position", global_position)
        camera_yaw = float(checkpoint.get("yaw", camera_yaw))
        camera_pitch = float(checkpoint.get("pitch", camera_pitch))
        rotation.y = camera_yaw
    camera_pivot.rotation.x = camera_pitch
    var hud := get_tree().current_scene.get_node_or_null("HUD")
    if hud != null:
        joystick = hud.get_node_or_null("VirtualJoystick")
    camera.current = true

func _physics_process(delta: float) -> void:
    var move_input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if joystick != null and joystick.has_method("get_output"):
        var touch_input: Vector2 = joystick.get_output()
        if touch_input.length() > 0.08:
            move_input = touch_input

    var forward := -camera.global_basis.z
    var right := camera.global_basis.x
    forward.y = 0.0
    right.y = 0.0
    forward = forward.normalized()
    right = right.normalized()
    var direction := (right * move_input.x + forward * -move_input.y).normalized()

    if direction.length() > 0.01:
        velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
        var target_angle := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_angle, min(12.0 * delta, 1.0))
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenDrag:
        if event.position.x > get_viewport().get_visible_rect().size.x * 0.34:
            _rotate_camera(event.relative)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        _rotate_camera(event.relative)

func _rotate_camera(relative: Vector2) -> void:
    camera_yaw -= relative.x * camera_sensitivity
    camera_pitch = clamp(camera_pitch - relative.y * camera_sensitivity, min_camera_pitch, max_camera_pitch)
    rotation.y = camera_yaw
    camera_pivot.rotation.x = camera_pitch
