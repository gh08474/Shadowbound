extends ColorRect
## Subtle dungeon-floor artwork. Visual only: collisions live on obstacle scenes.
## Everything uses Godot drawing commands; no extra textures are required.

@export_enum("Forgotten", "Corrupted", "Throne") var dungeon_theme: int = 0

func _draw() -> void:
    var w: float = size.x
    var h: float = size.y
    var tile: int = 64
    var seam: Color = Color(0.30, 0.27, 0.36, 0.24)
    var alternate: Color = Color(0.23, 0.21, 0.29, 0.20)

    var accent := Color("b66aff")
    if dungeon_theme == 1:
        accent = Color("63d8b5")
        seam = Color(0.28, 0.50, 0.44, 0.24)
        alternate = Color(0.20, 0.37, 0.32, 0.20)
    elif dungeon_theme == 2:
        accent = Color("e8a26d")
        seam = Color(0.52, 0.28, 0.30, 0.24)
        alternate = Color(0.38, 0.20, 0.26, 0.20)
    # Uneven stone tiles and mortar lines.
    for x in range(0, int(w), tile):
        for y in range(0, int(h), tile):
            if (int(x / tile) + int(y / tile)) % 2 == 0:
                draw_rect(Rect2(Vector2(x + 2, y + 2), Vector2(tile - 4, tile - 4)), alternate)
            draw_line(Vector2(x, y), Vector2(x, minf(y + tile, h)), seam, 1.0)
            draw_line(Vector2(x, y), Vector2(minf(x + tile, w), y), seam, 1.0)

    # A few cracked tiles and chipped stones give the level some texture.
    var cracks: Array[Vector2] = [
        Vector2(180, 250), Vector2(310, 555), Vector2(405, 340),
        Vector2(590, 180), Vector2(850, 235), Vector2(1020, 460),
        Vector2(190, 525), Vector2(555, 390), Vector2(870, 530)
    ]
    for p in cracks:
        draw_line(p, p + Vector2(13, -7), Color(0.06, 0.06, 0.10, 0.45), 2.0)
        draw_line(p + Vector2(13, -7), p + Vector2(19, -1), Color(0.06, 0.06, 0.10, 0.45), 2.0)
        draw_line(p + Vector2(7, -4), p + Vector2(5, 5), Color(0.06, 0.06, 0.10, 0.35), 1.0)

    # A faint magical circle marks the far end where the boss is encountered.
    var altar: Vector2 = Vector2(850, 324) if dungeon_theme == 2 else Vector2(1040, 320) if dungeon_theme == 0 else Vector2(1040, 115)
    draw_circle(altar, 86.0, Color(accent, 0.07))
    draw_arc(altar, 78.0, 0.0, TAU, 64, Color(accent, 0.24), 2.0, true)
    draw_arc(altar, 63.0, 0.0, TAU, 64, Color(accent, 0.16), 1.0, true)
    for i in range(8):
        var a: float = float(i) * TAU / 8.0
        var mark: Vector2 = altar + Vector2.RIGHT.rotated(a) * 70.0
        draw_circle(mark, 3.0, Color(accent, 0.42))

    # Purple wall torches: small enough to fit the student's simple art style.
    var torches: Array[Vector2] = [
        Vector2(90, 77), Vector2(345, 77), Vector2(680, 77), Vector2(1060, 77),
        Vector2(90, 565), Vector2(490, 565), Vector2(1060, 565)
    ]
    for t in torches:
        draw_circle(t, 24.0, Color(accent, 0.09))
        draw_circle(t, 13.0, Color(accent, 0.16))
        draw_rect(Rect2(t + Vector2(-4, 2), Vector2(8, 12)), Color(0.22, 0.20, 0.27))
        draw_colored_polygon(PackedVector2Array([
            t + Vector2(0, -12), t + Vector2(7, 0),
            t + Vector2(0, 6), t + Vector2(-7, 0)
        ]), accent)
        draw_circle(t + Vector2(0, -1), 3.0, Color(0.88, 0.71, 1.0))
