extends Node
## Mobile interactions, first quest, persistent pickup, and NPC dialogue.

@export var interaction_distance: float = 4.0

var player: Node3D
var relic: Node3D
var memory_shard: Node3D
var gate_target: Node3D
var wayfinder: Node3D
var waystones: Array[NexusWaystone] = []
var current_waystone: NexusWaystone
var hud: CanvasLayer
var quest_manager: Node
var dialogue_controller: Node
var objective_label: Label
var inventory_label: Label
var interact_button: Button
var current_target: String = ""

func _ready() -> void:
    var scene := get_tree().current_scene
    player = scene.get_node_or_null("Player") as Node3D
    relic = scene.get_node_or_null("Relic") as Node3D
    memory_shard = scene.get_node_or_null("MemoryShard") as Node3D
    gate_target = scene.get_node_or_null("NexusGateInteractionPoint") as Node3D
    wayfinder = scene.get_node_or_null("NexusWayfinder") as Node3D
    for waystone_node in get_tree().get_nodes_in_group("nexus_waystone"):
        if waystone_node is NexusWaystone:
            waystones.append(waystone_node)
    hud = scene.get_node_or_null("HUD") as CanvasLayer
    quest_manager = scene.get_node_or_null("QuestManager")
    dialogue_controller = scene.get_node_or_null("DialogueController")
    if player == null or relic == null or memory_shard == null or gate_target == null or wayfinder == null or waystones.size() != 3 or hud == null or quest_manager == null or dialogue_controller == null:
        push_error("InteractionController: required scene nodes are missing.")
        set_process(false)
        return
    _create_hud()
    quest_manager.objective_changed.connect(_on_objective_changed)
    objective_label.text = quest_manager.get_objective()
    relic.visible = int(quest_manager.stage) == 0
    memory_shard.visible = SaveService.get_item_count("memory_shard") == 0
    _refresh_inventory_label()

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

    inventory_label = Label.new()
    inventory_label.name = "InventoryCounter"
    inventory_label.position = Vector2(28, 124)
    inventory_label.size = Vector2(420, 42)
    inventory_label.add_theme_font_size_override("font_size", 20)
    inventory_label.add_theme_color_override("font_color", Color(0.65, 0.9, 1.0))
    hud.add_child(inventory_label)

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
    if player == null or quest_manager == null or dialogue_controller.active:
        return
    current_target = _find_target()
    interact_button.visible = not current_target.is_empty()
    match current_target:
        "memory_shard":
            interact_button.text = "COLLECT  /  اجمع"
        "wayfinder":
            interact_button.text = "TALK  /  تحدث"
        "waystone":
            interact_button.text = "AWAKEN  /  تفعيل"
        _:
            interact_button.text = "INTERACT  /  تفاعل"

func _find_target() -> String:
    if memory_shard.visible and _horizontal_distance(player.global_position, memory_shard.global_position) <= interaction_distance:
        return "memory_shard"
    var stage: int = int(quest_manager.stage)
    if stage == 1:
        for waystone in waystones:
            if not waystone.is_activated() and _horizontal_distance(player.global_position, waystone.global_position) <= interaction_distance:
                current_waystone = waystone
                return "waystone"
    if _horizontal_distance(player.global_position, wayfinder.global_position) <= interaction_distance + 0.8:
        return "wayfinder"
    if stage == 0 and relic.visible and _horizontal_distance(player.global_position, relic.global_position) <= interaction_distance:
        return "relic"
    # Stage 2 is the gate stage after the three persistent waystone flags are complete.
    if stage == 2 and _horizontal_distance(player.global_position, gate_target.global_position) <= interaction_distance:
        return "gate"
    return ""

func _horizontal_distance(a: Vector3, b: Vector3) -> float:
    return Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))

func _on_interact_pressed() -> void:
    if current_target.is_empty() or dialogue_controller.active:
        return
    var completed_target := current_target
    if completed_target == "memory_shard":
        if SaveService.add_item("memory_shard", 1):
            memory_shard.hide()
            _refresh_inventory_label()
        current_target = ""
        interact_button.visible = false
        return
    if completed_target == "wayfinder":
        _talk_to_wayfinder()
        return
    if completed_target == "waystone":
        if current_waystone != null and current_waystone.activate():
            quest_manager.refresh_objective()
            if quest_manager.get_activated_waystone_count() >= 3:
                quest_manager.advance_quest()
        current_waystone = null
        current_target = ""
        interact_button.visible = false
        return
    quest_manager.advance_quest()
    if completed_target == "relic":
        relic.hide()
    current_target = ""
    interact_button.visible = false

func _talk_to_wayfinder() -> void:
    var lines := PackedStringArray()
    match int(quest_manager.stage):
        0:
            lines = PackedStringArray([
                "Traveler, welcome to the quiet edge of the Nexus. The four realms once shared one path.",
                "A relic rests among these ruins. Find it, and the old gate may remember its purpose.",
                "تذكّر: لا تحتاج إلى العجلة. استكشف المكان وابحث عن الأثر القديم."
            ])
        1:
            lines = PackedStringArray([
                "The relic has revealed three sleeping waystones around the ruins. Each one holds a fragment of the Nexus signal.",
                "Find all three and awaken them. Their light will restore the path to the central gate.",
                "لقد كشف الأثر عن ثلاثة أحجار نكسوس خامدة. ابحث عنها جميعاً وأعد إليها النور."
            ])
        2:
            lines = PackedStringArray([
                "All three waystones are awake. Their light has reached the central gate.",
                "Return to the gate and interact with its seal to complete the first echo.",
                "أصبحت الأحجار الثلاثة مضيئة. عد إلى البوابة المركزية وتفاعل مع ختمها."
            ])
        _:
            lines = PackedStringArray([
                "The Nexus has awakened. This is only the first echo of a much larger journey.",
                "Beyond these ruins lie four realms, each holding a different memory of the Great Fracture.",
                "لقد بدأت الرحلة الحقيقية. ستقودنا آثار النكسوس إلى العوالم الأربعة."
            ])
    dialogue_controller.start_dialogue("NEXUS WAYFINDER  /  مرشد النكسوس", lines)

func _refresh_inventory_label() -> void:
    if inventory_label != null:
        inventory_label.text = "MEMORY SHARDS  /  شظايا الذاكرة: %d" % SaveService.get_item_count("memory_shard")

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
        _on_interact_pressed()

func _on_objective_changed(text: String) -> void:
    if objective_label != null:
        objective_label.text = text
