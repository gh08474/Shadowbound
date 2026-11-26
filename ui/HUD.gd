extends CanvasLayer
## Keeps the original health bar, plus objectives, boss health and pause controls.
@onready var health_bar: ProgressBar = $HealthBar
var level_label: Label
var objective_label: Label
var boss_bar: ProgressBar
var boss_label: Label
var pause_overlay: Control
var allow_pause: bool = true

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    update_health(5, 5)
    health_bar.show_percentage = false
    level_label = _label(Vector2(200, 7), Vector2(410, 27), 19)
    objective_label = _label(Vector2(645, 8), Vector2(485, 25), 16)
    boss_label = _label(Vector2(326, 609), Vector2(500, 16), 15)
    boss_bar = ProgressBar.new()
    boss_bar.position = Vector2(326, 629)
    boss_bar.size = Vector2(500, 12)
    boss_bar.show_percentage = false
    var fill := StyleBoxFlat.new()
    fill.bg_color = Color("c66fb9")
    boss_bar.add_theme_stylebox_override("fill", fill)
    add_child(boss_bar)
    boss_bar.hide()
    boss_label.hide()
    var controls := _label(Vector2(18, 615), Vector2(285, 25), 13)
    controls.text = "WASD  |  Space: attack  |  Shift: dodge"
    var pause_hint := _label(Vector2(905, 615), Vector2(225, 25), 13)
    pause_hint.text = "Esc: pause"
    pause_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _build_pause()
    # Brief fade at the start of each level, without blocking player input.
    var fade := ColorRect.new()
    fade.color = Color("16121f")
    fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(fade)
    fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var tween := fade.create_tween()
    tween.tween_property(fade, "modulate:a", 0.0, 0.35)
    tween.tween_callback(fade.queue_free)

func _label(at: Vector2, dimensions: Vector2, font_size: int) -> Label:
    var label := Label.new()
    label.position = at
    label.size = dimensions
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", Color("efe2d9"))
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(label)
    return label

func setup_level(number: int, level_name: String) -> void:
    level_label.text = "%d / 3   %s" % [number, level_name]

func set_objective(value: String) -> void:
    objective_label.text = value
    objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func update_health(current_health: int, max_health: int) -> void:
    health_bar.max_value = max_health
    health_bar.value = clampi(current_health, 0, max_health)
    health_bar.tooltip_text = "Health: %d / %d" % [current_health, max_health]
    var label: Label = health_bar.get_node_or_null("HealthText") as Label
    if label == null:
        label = Label.new()
        label.name = "HealthText"
        health_bar.add_child(label)
        label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    label.text = "%d / %d HP" % [current_health, max_health]

func update_boss(current: int, maximum: int) -> void:
    boss_bar.show()
    boss_label.show()
    boss_bar.max_value = maximum
    boss_bar.value = current
    boss_label.text = "SHADOW KING   |   %s   |   %d / %d" % ["PHASE II" if current * 2 <= maximum else "PHASE I", current, maximum]
    boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _build_pause() -> void:
    pause_overlay = Control.new()
    add_child(pause_overlay)
    pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var shade := ColorRect.new()
    shade.color = Color(0.04, 0.03, 0.07, 0.82)
    pause_overlay.add_child(shade)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var center := CenterContainer.new()
    pause_overlay.add_child(center)
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var menu := VBoxContainer.new()
    menu.add_theme_constant_override("separation", 14)
    center.add_child(menu)
    var heading := Label.new()
    heading.text = "PAUSED"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 36)
    menu.add_child(heading)
    for title in ["Resume", "Restart Level", "Main Menu"]:
        var button := Button.new()
        button.text = title
        button.custom_minimum_size = Vector2(220, 42)
        menu.add_child(button)
        match title:
            "Resume": button.pressed.connect(_resume)
            "Restart Level": button.pressed.connect(_restart)
            "Main Menu": button.pressed.connect(_main_menu)
    pause_overlay.hide()

func _input(event: InputEvent) -> void:
    if allow_pause and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
        get_viewport().set_input_as_handled()
        if get_tree().paused:
            _resume()
        else:
            pause_overlay.show()
            get_tree().paused = true

func _resume() -> void:
    pause_overlay.hide()
    get_tree().paused = false

func _restart() -> void:
    _resume()
    get_tree().call_deferred("reload_current_scene")

func _main_menu() -> void:
    _resume()
    get_tree().call_deferred("change_scene_to_file", "res://ui/StartScreen.tscn")
