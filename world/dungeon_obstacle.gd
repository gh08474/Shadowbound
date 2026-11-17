extends StaticBody2D
## Shared look for collidable dungeon obstacles.
## CollisionShape2D lives in each .tscn; artwork and physics stay aligned.

@export_enum("Stone Pillar", "Wooden Crate", "Ruined Wall") var style: int = 0
@export var obstacle_size: Vector2 = Vector2(58.0, 58.0)

func _draw() -> void:
    var rect: Rect2 = Rect2(-obstacle_size * 0.5, obstacle_size)
    var top: Vector2 = rect.position
    var last: Vector2 = rect.end
    var shadow: Color = Color(0.03, 0.03, 0.07, 0.42)
    draw_rect(Rect2(top + Vector2(4, 5), obstacle_size), shadow)

    if style == 1:
        # Wooden crate, with dark outlines and diagonal wooden braces.
        draw_rect(rect, Color("211923"))
        draw_rect(Rect2(top + Vector2(3, 3), obstacle_size - Vector2(6, 6)), Color("72503e"))
        draw_rect(Rect2(top + Vector2(8, 8), obstacle_size - Vector2(16, 16)), Color("8a6350"))
        draw_line(top + Vector2(7, 7), last - Vector2(7, 7), Color("372830"), 5.0)
        draw_line(Vector2(top.x + 7, last.y - 7), Vector2(last.x - 7, top.y + 7), Color("372830"), 5.0)
        for corner in [top + Vector2(6, 6), Vector2(last.x - 6, top.y + 6), Vector2(top.x + 6, last.y - 6), last - Vector2(6, 6)]:
            draw_circle(corner, 2.0, Color("c8b2a0"))
    elif style == 2:
        # Cracked low barricade made of rectangular stone blocks.
        draw_rect(rect, Color("211e2d"))
        draw_rect(Rect2(top + Vector2(3, 3), obstacle_size - Vector2(6, 6)), Color("555164"))
        draw_rect(Rect2(top + Vector2(7, 5), obstacle_size - Vector2(14, 12)), Color("706a7b"))
        draw_line(Vector2(top.x + obstacle_size.x * 0.45, top.y + 3), Vector2(top.x + obstacle_size.x * 0.45, last.y - 3), Color("3d3949"), 3.0)
        draw_line(top + Vector2(4, obstacle_size.y * 0.65), last - Vector2(4, obstacle_size.y * 0.35), Color("3d3949"), 2.0)
        draw_line(top + Vector2(13, 7), top + Vector2(25, 15), Color("9992a3"), 2.0)
    else:
        # Stone pillar with bevelled edges and a small purple rune.
        draw_rect(rect, Color("22202e"))
        draw_rect(Rect2(top + Vector2(4, 4), obstacle_size - Vector2(8, 8)), Color("656173"))
        draw_rect(Rect2(top + Vector2(10, 9), obstacle_size - Vector2(20, 18)), Color("777187"))
        draw_line(top + Vector2(8, 8), Vector2(last.x - 8, top.y + 8), Color("a19aab"), 2.0)
        draw_line(top + Vector2(8, 8), Vector2(top.x + 8, last.y - 8), Color("a19aab"), 2.0)
        draw_colored_polygon(PackedVector2Array([
            Vector2(0, -9), Vector2(6, 0), Vector2(0, 9), Vector2(-6, 0)
        ]), Color("593d74"))
        draw_line(Vector2(0, -7), Vector2(0, 7), Color("c18cff"), 1.5)
