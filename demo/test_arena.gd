extends Node2D
## A small temporary test scene so you can demonstrate only your player work.

@onready var player = $Player
@onready var status_label: Label = $CanvasLayer/StatusLabel

func _ready() -> void:
    player.health_changed.connect(_on_health_changed)
    player.died.connect(_on_player_died)
    _on_health_changed(player.health, player.max_health)
    queue_redraw()

func _on_health_changed(current: int, maximum: int) -> void:
    status_label.text = "PLAYER HEALTH: %d / %d  |  WASD / ARROWS: MOVE  |  SPACE / J: ATTACK  |  R: RESTART" % [current, maximum]

func _on_player_died() -> void:
    status_label.text = "YOU DIED - PRESS R TO RESTART"

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
        get_tree().reload_current_scene()

func _draw() -> void:
    # Dungeon-like placeholder graphics. The level teammate replaces this scene later.
    draw_rect(Rect2(-480.0, -270.0, 960.0, 540.0), Color("192631"))
    for x in range(-480, 481, 40):
        draw_line(Vector2(float(x), -270.0), Vector2(float(x), 270.0), Color("22323d"), 1.0)
    for y in range(-270, 271, 40):
        draw_line(Vector2(-480.0, float(y)), Vector2(480.0, float(y)), Color("22323d"), 1.0)
    var stone: Color = Color("536375")
    draw_rect(Rect2(-480.0, -270.0, 960.0, 24.0), stone)
    draw_rect(Rect2(-480.0, 246.0, 960.0, 24.0), stone)
    draw_rect(Rect2(-480.0, -270.0, 24.0, 540.0), stone)
    draw_rect(Rect2(456.0, -270.0, 24.0, 540.0), stone)
    draw_rect(Rect2(90.0, -130.0, 80.0, 80.0), stone)
