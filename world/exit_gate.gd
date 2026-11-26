extends Node2D
## A visible exit marker; the level controller checks entry once unlocked.
var unlocked: bool = false

func set_open(value: bool) -> void:
    unlocked = value
    queue_redraw()

func _draw() -> void:
    var glow := Color("79e5bb") if unlocked else Color("b37787")
    draw_circle(Vector2.ZERO, 37, Color(glow, 0.11))
    draw_rect(Rect2(-25, -36, 50, 68), Color("1a1824"))
    draw_rect(Rect2(-21, -32, 42, 60), glow, false, 3)
    if not unlocked:
        for x in range(-14, 15, 7):
            draw_line(Vector2(x, -28), Vector2(x, 25), Color("817184"), 3)
    else:
        draw_rect(Rect2(-16, -27, 32, 50), Color(glow, 0.25))
        draw_colored_polygon(PackedVector2Array([Vector2(-8,-12), Vector2(10,0), Vector2(-8,12)]), glow)
    draw_string(ThemeDB.fallback_font, Vector2(-29, 48), "EXIT" if unlocked else "LOCKED", HORIZONTAL_ALIGNMENT_CENTER, 58, 13, glow)
