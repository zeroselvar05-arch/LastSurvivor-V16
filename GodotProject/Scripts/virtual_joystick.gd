extends Control
class_name LastSurvivorVirtualJoystick

@export var base_radius: float = 66.0
@export var knob_radius: float = 27.0
@export var deadzone: float = 0.12
@export var base_position: Vector2 = Vector2(126.0, -126.0)

var output: Vector2 = Vector2.ZERO
var active_touch: int = -1
var active_mouse: bool = false
var knob_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_process_input(true)
    queue_redraw()

func get_output() -> Vector2:
    return output

func _center() -> Vector2:
    var viewport_size := get_viewport_rect().size
    return Vector2(base_position.x, viewport_size.y + base_position.y)

func _input(event: InputEvent) -> void:
    var center := _center()
    if event is InputEventScreenTouch:
        if event.pressed and active_touch == -1 and event.position.distance_to(center) <= base_radius * 1.65:
            active_touch = event.index
            _update_stick(event.position, center)
            get_viewport().set_input_as_handled()
        elif not event.pressed and event.index == active_touch:
            active_touch = -1
            _release_stick()
            get_viewport().set_input_as_handled()
    elif event is InputEventScreenDrag and event.index == active_touch:
        _update_stick(event.position, center)
        get_viewport().set_input_as_handled()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed and active_touch == -1 and event.position.distance_to(center) <= base_radius * 1.65:
            active_mouse = true
            _update_stick(event.position, center)
            get_viewport().set_input_as_handled()
        elif not event.pressed and active_mouse:
            active_mouse = false
            _release_stick()
            get_viewport().set_input_as_handled()
    elif event is InputEventMouseMotion and active_mouse:
        _update_stick(event.position, center)
        get_viewport().set_input_as_handled()

func _update_stick(position: Vector2, center: Vector2) -> void:
    knob_offset = position - center
    if knob_offset.length() > base_radius:
        knob_offset = knob_offset.normalized() * base_radius
    output = knob_offset / base_radius
    if output.length() < deadzone:
        output = Vector2.ZERO
    queue_redraw()

func _release_stick() -> void:
    output = Vector2.ZERO
    knob_offset = Vector2.ZERO
    queue_redraw()

func _draw() -> void:
    var center := _center()
    draw_circle(center, base_radius, Color(0.08, 0.06, 0.15, 0.38))
    draw_arc(center, base_radius, 0.0, TAU, 64, Color(0.72, 0.62, 1.0, 0.72), 3.0, true)
    draw_circle(center + knob_offset, knob_radius, Color(0.55, 0.38, 0.95, 0.82))
    draw_arc(center + knob_offset, knob_radius, 0.0, TAU, 48, Color(0.94, 0.88, 1.0, 0.9), 2.0, true)
