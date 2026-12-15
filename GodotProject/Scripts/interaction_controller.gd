extends Node
## Mobile-friendly interaction prompt and first-quest objective routing.

@export var interaction_distance: float = 4.0

var player: Node3D
var relic: Node3D
var gate_target: Node3D
var hud: CanvasLayer
var quest_manager: Node
var objective_label: Label
var interact_button: Button
var current_target: String = ""

func _ready() -> void:
    var scene := get_tree().current_scene
    player = scene.get_node_or_null("Player") as Node3D
    relic = scene.get_node_or_null("Relic") as Node3D
    gate_target = scene.get_node_or_null("NexusGateInteractionPoint") as Node3D
    hud = scene.get_node_or_null("HUD") as CanvasLayer
    quest_manager = scene.get_node_or_null("QuestManager")
    if player == null or relic == null or gate_target == null or hud == null or quest_manager == null:
        push_error("InteractionController: required scene nodes are missing.")
        set_process(false)
        return
    _create_hud()
    quest_manager.objective_changed.connect(_on_objective_changed)
    objective_label.text = quest_manager.get_objective()
    # Keep the world state consistent with saved quest progress after relaunch.
    relic.visible = int(quest_manager.stage) == 0

func _create_hud() -> void:
    objective_label = Label.new()
    objective_label.name = "QuestObjective"
    objective_label.position = Vector2(28, 24)
    objective_label.size = Vector2(620, 96)
    objective_label.add_theme_font_size_override("font_size", 24)
    objective_label.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0))
    objective_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.02, 0.06, 0.9))
    objective_label.add_theme_constant_override("shadow_offset_x", 2)
    objective_label.add_theme_constant_override("shadow_offset_y", 2)
    hud.add_child(objective_label)

    interact_button = Button.new()
    interact_button.name = "InteractButton"
    interact_button.text = "INTERACT  /  تفاعل"
    interact_button.size = Vector2(220, 76)
    interact_button.anchor_left = 1.0
    interact_button.anchor_top = 1.0
    interact_button.anchor_right = 1.0
    interact_button.anchor_bottom = 1.0
    interact_button.offset_left = -252
    interact_button.offset_top = -112
    interact_button.offset_right = -32
    interact_button.offset_bottom = -36
    interact_button.add_theme_font_size_override("font_size", 22)
    interact_button.pressed.connect(_on_interact_pressed)
    interact_button.visible = false
    hud.add_child(interact_button)

func _process(_delta: float) -> void:
    if player == null or quest_manager == null:
        return
    current_target = _find_target()
    interact_button.visible = not current_target.is_empty()

func _find_target() -> String:
    var stage: int = int(quest_manager.stage)
    if stage >= 2:
        return ""
    if stage == 0 and _horizontal_distance(player.global_position, relic.global_position) <= interaction_distance:
        return "relic"
    if stage == 1 and _horizontal_distance(player.global_position, gate_target.global_position) <= interaction_distance:
        return "gate"
    return ""

func _horizontal_distance(a: Vector3, b: Vector3) -> float:
    return Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))

func _on_interact_pressed() -> void:
    if current_target.is_empty() or quest_manager == null:
        return
    var completed_target := current_target
    quest_manager.advance_quest()
    if completed_target == "relic":
        relic.hide()
    current_target = ""
    interact_button.visible = false

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
        _on_interact_pressed()

func _on_objective_changed(text: String) -> void:
    if objective_label != null:
        objective_label.text = text
