extends Node
## Lightweight reusable bilingual dialogue panel for NPC conversations.

signal dialogue_opened
signal dialogue_closed

var layer: CanvasLayer
var panel: PanelContainer
var title_label: Label
var body_label: Label
var action_button: Button
var dialogue_lines: PackedStringArray = PackedStringArray()
var line_index: int = 0
var active: bool = false

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _build_ui()

func _build_ui() -> void:
    layer = CanvasLayer.new()
    layer.name = "DialogueLayer"
    layer.layer = 15
    layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(layer)

    panel = PanelContainer.new()
    panel.name = "DialoguePanel"
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.offset_left = -390
    panel.offset_top = 150
    panel.offset_right = 390
    panel.offset_bottom = 365
    panel.custom_minimum_size = Vector2(780, 215)
    panel.visible = false
    layer.add_child(panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 12)
    panel.add_child(layout)

    title_label = Label.new()
    title_label.text = "NEXUS WAYFINDER"
    title_label.add_theme_font_size_override("font_size", 24)
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(title_label)

    body_label = Label.new()
    body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    body_label.custom_minimum_size = Vector2(720, 105)
    body_label.add_theme_font_size_override("font_size", 20)
    body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    body_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    layout.add_child(body_label)

    action_button = Button.new()
    action_button.text = "NEXT  /  التالي"
    action_button.custom_minimum_size = Vector2(240, 54)
    action_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    action_button.pressed.connect(_advance)
    layout.add_child(action_button)

func start_dialogue(speaker: String, lines: PackedStringArray) -> void:
    if lines.is_empty():
        return
    dialogue_lines = lines
    line_index = 0
    title_label.text = speaker
    active = true
    panel.visible = true
    get_tree().paused = true
    dialogue_opened.emit()
    _show_current_line()

func _show_current_line() -> void:
    body_label.text = dialogue_lines[line_index]
    action_button.text = "CLOSE  /  إغلاق" if line_index >= dialogue_lines.size() - 1 else "NEXT  /  التالي"

func _advance() -> void:
    if not active:
        return
    line_index += 1
    if line_index >= dialogue_lines.size():
        active = false
        panel.visible = false
        get_tree().paused = false
        dialogue_closed.emit()
        return
    _show_current_line()
