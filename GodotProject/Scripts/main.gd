extends Node3D
## Runtime shell: pause overlay, local checkpoint saving, and camera settings.

@onready var relic: MeshInstance3D = $Relic
@onready var player: LastSurvivorPlayer = $Player

var menu_layer: CanvasLayer
var pause_button: Button
var pause_panel: PanelContainer
var status_label: Label
var sensitivity_slider: HSlider
var title_layer: CanvasLayer
var title_panel: PanelContainer
var hud_layer: CanvasLayer

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    for child in get_children():
        if child.name != "DialogueController":
            child.process_mode = Node.PROCESS_MODE_PAUSABLE
    var dialogue_node := get_node_or_null("DialogueController")
    if dialogue_node != null:
        dialogue_node.process_mode = Node.PROCESS_MODE_ALWAYS
        dialogue_node.dialogue_opened.connect(_on_dialogue_opened)
        dialogue_node.dialogue_closed.connect(_on_dialogue_closed)
    _create_pause_menu()
    _create_title_screen()

func _process(delta: float) -> void:
    if relic.visible and not get_tree().paused:
        relic.rotate_y(delta * 0.35)

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
        _save_checkpoint()

func _unhandled_input(event: InputEvent) -> void:
    if title_layer != null and title_layer.visible:
        return
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
        _set_paused(not get_tree().paused)
        get_viewport().set_input_as_handled()

func _create_pause_menu() -> void:
    menu_layer = CanvasLayer.new()
    menu_layer.name = "RuntimeMenuLayer"
    menu_layer.layer = 20
    menu_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(menu_layer)

    pause_button = Button.new()
    pause_button.name = "PauseButton"
    pause_button.text = "Ⅱ"
    pause_button.tooltip_text = "Pause"
    pause_button.anchor_left = 1.0
    pause_button.anchor_right = 1.0
    pause_button.offset_left = -92
    pause_button.offset_right = -24
    pause_button.offset_top = 24
    pause_button.offset_bottom = 92
    pause_button.add_theme_font_size_override("font_size", 28)
    pause_button.pressed.connect(func(): _set_paused(true))
    menu_layer.add_child(pause_button)

    pause_panel = PanelContainer.new()
    pause_panel.name = "PausePanel"
    pause_panel.set_anchors_preset(Control.PRESET_CENTER)
    pause_panel.offset_left = -230
    pause_panel.offset_top = -250
    pause_panel.offset_right = 230
    pause_panel.offset_bottom = 250
    pause_panel.custom_minimum_size = Vector2(460, 500)
    pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
    pause_panel.visible = false
    menu_layer.add_child(pause_panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 18)
    pause_panel.add_child(layout)

    var heading := Label.new()
    heading.text = "NEXUS PAUSED"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 30)
    layout.add_child(heading)

    var subtitle := Label.new()
    subtitle.text = "Your journey is saved on this device."
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 16)
    layout.add_child(subtitle)

    var resume_button := _make_menu_button("RESUME  /  متابعة")
    resume_button.pressed.connect(func(): _set_paused(false))
    layout.add_child(resume_button)

    var save_button := _make_menu_button("SAVE CHECKPOINT  /  حفظ التقدم")
    save_button.pressed.connect(_on_save_pressed)
    layout.add_child(save_button)

    var sensitivity_title := Label.new()
    sensitivity_title.text = "CAMERA SENSITIVITY  /  حساسية الكاميرا"
    sensitivity_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(sensitivity_title)

    sensitivity_slider = HSlider.new()
    sensitivity_slider.min_value = 0.001
    sensitivity_slider.max_value = 0.009
    sensitivity_slider.step = 0.001
    sensitivity_slider.value = player.camera_sensitivity
    sensitivity_slider.custom_minimum_size = Vector2(360, 36)
    sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
    layout.add_child(sensitivity_slider)

    status_label = Label.new()
    status_label.text = "OFFLINE SAVE  /  حفظ محلي دون إنترنت"
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 14)
    layout.add_child(status_label)

func _create_title_screen() -> void:
    hud_layer = get_node_or_null("HUD") as CanvasLayer
    if hud_layer != null:
        hud_layer.visible = false

    title_layer = CanvasLayer.new()
    title_layer.name = "TitleScreenLayer"
    title_layer.layer = 30
    title_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(title_layer)

    title_panel = PanelContainer.new()
    title_panel.name = "TitlePanel"
    title_panel.set_anchors_preset(Control.PRESET_CENTER)
    title_panel.offset_left = -330
    title_panel.offset_top = -250
    title_panel.offset_right = 330
    title_panel.offset_bottom = 250
    title_panel.custom_minimum_size = Vector2(660, 500)
    title_layer.add_child(title_panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 20)
    title_panel.add_child(layout)

    var title := Label.new()
    title.text = "LAST SURVIVOR"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 42)
    title.add_theme_color_override("font_color", Color(0.78, 0.72, 1.0))
    layout.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "THE ECHOES OF THE NEXUS\nA journey across four forgotten realms"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 20)
    layout.add_child(subtitle)

    var spacer := Control.new()
    spacer.custom_minimum_size = Vector2(1, 18)
    layout.add_child(spacer)

    var enter_button := _make_menu_button("CONTINUE JOURNEY  /  متابعة الرحلة" if SaveService.has_saved_progress() else "BEGIN JOURNEY  /  ابدأ الرحلة")
    enter_button.pressed.connect(_enter_game)
    layout.add_child(enter_button)

    var exit_button := _make_menu_button("EXIT  /  خروج")
    exit_button.pressed.connect(func(): get_tree().quit())
    layout.add_child(exit_button)

    var footer := Label.new()
    footer.text = "OFFLINE ADVENTURE  •  LOCAL SAVE"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size", 14)
    footer.add_theme_color_override("font_color", Color(0.55, 0.72, 0.86))
    layout.add_child(footer)

    pause_button.visible = false
    get_tree().paused = true

func _enter_game() -> void:
    title_layer.visible = false
    if hud_layer != null:
        hud_layer.visible = true
    pause_button.visible = true
    get_tree().paused = false
    if SaveService.get_player_checkpoint().is_empty():
        _save_checkpoint()

func _on_dialogue_opened() -> void:
    if pause_button != null:
        pause_button.visible = false

func _on_dialogue_closed() -> void:
    if pause_button != null:
        pause_button.visible = not get_tree().paused

func _make_menu_button(caption: String) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(390, 62)
    button.add_theme_font_size_override("font_size", 19)
    return button

func _set_paused(paused: bool) -> void:
    get_tree().paused = paused
    pause_panel.visible = paused
    pause_button.visible = not paused

func _on_save_pressed() -> void:
    if _save_checkpoint():
        status_label.text = "CHECKPOINT SAVED  /  تم حفظ التقدم"
    else:
        status_label.text = "SAVE FAILED  /  تعذر الحفظ"

func _save_checkpoint() -> bool:
    if player == null:
        return false
    return SaveService.save_player_checkpoint(player.global_position, player.camera_yaw, player.camera_pitch)

func _on_sensitivity_changed(value: float) -> void:
    if player != null:
        player.camera_sensitivity = value
