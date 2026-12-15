extends Node
## Lightweight offline inventory overlay. All item counts come from SaveService.

var hud: CanvasLayer
var inventory_button: Button
var inventory_panel: PanelContainer
var item_count_label: Label
var empty_state_label: Label

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    hud = get_parent().get_node_or_null("HUD") as CanvasLayer
    if hud == null:
        push_error("InventoryController: HUD node is missing.")
        set_process(false)
        return
    _build_inventory_ui()

func _build_inventory_ui() -> void:
    inventory_button = Button.new()
    inventory_button.name = "InventoryButton"
    inventory_button.text = "BAG  /  الحقيبة"
    inventory_button.anchor_left = 1.0
    inventory_button.anchor_right = 1.0
    inventory_button.offset_left = -218
    inventory_button.offset_right = -112
    inventory_button.offset_top = 24
    inventory_button.offset_bottom = 92
    inventory_button.add_theme_font_size_override("font_size", 17)
    inventory_button.process_mode = Node.PROCESS_MODE_ALWAYS
    inventory_button.pressed.connect(_open_inventory)
    hud.add_child(inventory_button)

    inventory_panel = PanelContainer.new()
    inventory_panel.name = "InventoryPanel"
    inventory_panel.set_anchors_preset(Control.PRESET_CENTER)
    inventory_panel.offset_left = -245
    inventory_panel.offset_top = -205
    inventory_panel.offset_right = 245
    inventory_panel.offset_bottom = 205
    inventory_panel.custom_minimum_size = Vector2(490, 410)
    inventory_panel.process_mode = Node.PROCESS_MODE_ALWAYS
    inventory_panel.visible = false
    hud.add_child(inventory_panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 16)
    inventory_panel.add_child(layout)

    var heading := Label.new()
    heading.text = "INVENTORY  /  الحقيبة"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 28)
    heading.add_theme_color_override("font_color", Color(0.78, 0.72, 1.0))
    layout.add_child(heading)

    var subtitle := Label.new()
    subtitle.text = "Collected memories from the Nexus"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 16)
    layout.add_child(subtitle)

    var divider := HSeparator.new()
    layout.add_child(divider)

    var item_row := HBoxContainer.new()
    item_row.add_theme_constant_override("separation", 14)
    layout.add_child(item_row)

    var item_icon := Label.new()
    item_icon.text = "✧"
    item_icon.custom_minimum_size = Vector2(54, 54)
    item_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    item_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    item_icon.add_theme_font_size_override("font_size", 38)
    item_icon.add_theme_color_override("font_color", Color(0.3, 0.82, 1.0))
    item_row.add_child(item_icon)

    var item_details := VBoxContainer.new()
    item_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    item_row.add_child(item_details)

    var item_title := Label.new()
    item_title.text = "MEMORY SHARD  /  شظية ذاكرة"
    item_title.add_theme_font_size_override("font_size", 18)
    item_details.add_child(item_title)

    item_count_label = Label.new()
    item_count_label.add_theme_font_size_override("font_size", 16)
    item_count_label.add_theme_color_override("font_color", Color(0.65, 0.9, 1.0))
    item_details.add_child(item_count_label)

    empty_state_label = Label.new()
    empty_state_label.text = "No memories collected yet. Explore the ruins."
    empty_state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    empty_state_label.add_theme_font_size_override("font_size", 15)
    empty_state_label.add_theme_color_override("font_color", Color(0.72, 0.76, 0.84))
    layout.add_child(empty_state_label)

    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(spacer)

    var close_button := Button.new()
    close_button.text = "CLOSE  /  إغلاق"
    close_button.custom_minimum_size = Vector2(220, 58)
    close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    close_button.add_theme_font_size_override("font_size", 18)
    close_button.pressed.connect(_close_inventory)
    layout.add_child(close_button)

    _refresh_inventory()

func _open_inventory() -> void:
    if inventory_panel == null or inventory_panel.visible:
        return
    _refresh_inventory()
    inventory_panel.visible = true
    inventory_button.visible = false
    get_tree().paused = true

func _close_inventory() -> void:
    if inventory_panel == null:
        return
    inventory_panel.visible = false
    inventory_button.visible = true
    get_tree().paused = false

func _refresh_inventory() -> void:
    var shard_count := SaveService.get_item_count("memory_shard")
    if item_count_label != null:
        item_count_label.text = "Quantity: %d" % shard_count
    if empty_state_label != null:
        empty_state_label.visible = shard_count == 0

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I:
        if inventory_panel != null and inventory_panel.visible:
            _close_inventory()
        elif hud != null and hud.visible and not get_tree().paused:
            _open_inventory()
        get_viewport().set_input_as_handled()
