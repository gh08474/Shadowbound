extends Area2D
## Practice hazard. Damage is throttled by the player's invulnerability timer.

@export var damage_amount: int = 1

func _physics_process(_delta: float) -> void:
    for body in get_overlapping_bodies():
        if body.is_in_group("player") and body.has_method("take_damage"):
            body.take_damage(damage_amount)

func _draw() -> void:
    draw_rect(Rect2(-46.0, -22.0, 92.0, 44.0), Color("482c3c"))
    for x in range(-36, 37, 18):
        var points: PackedVector2Array = PackedVector2Array([
            Vector2(float(x) - 8.0, 13.0),
            Vector2(float(x), -15.0),
            Vector2(float(x) + 8.0, 13.0)
        ])
        draw_colored_polygon(points, Color("dc6870"))
