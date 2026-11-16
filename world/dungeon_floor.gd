
extends ColorRect

func _draw() -> void:
	var tile_size := 64
	var floor_size := size

	# Draw subtle stone tile lines.
	for x in range(0, int(floor_size.x), tile_size):
		draw_line(
			Vector2(x, 0),
			Vector2(x, floor_size.y),
			Color(0.30, 0.27, 0.36, 0.35),
			2.0
		)

	for y in range(0, int(floor_size.y), tile_size):
		draw_line(
			Vector2(0, y),
			Vector2(floor_size.x, y),
			Color(0.30, 0.27, 0.36, 0.35),
			2.0
		)
