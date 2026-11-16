extends StaticBody2D
## Practice target only, not the real enemy AI.

@export var health: int = 3

func _ready() -> void:
    add_to_group("enemies")
    queue_redraw()

func take_damage(amount: int) -> void:
    health = maxi(0, health - amount)
    if health == 0:
        queue_free()
    else:
        queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(-16.0, -16.0, 32.0, 32.0), Color("9d4b50"))
    draw_rect(Rect2(-10.0, -8.0, 7.0, 5.0), Color("fff4d6"))
    draw_rect(Rect2(3.0, -8.0, 7.0, 5.0), Color("fff4d6"))
    for i in range(health):
        draw_circle(Vector2(-9.0 + i * 9.0, -24.0), 3.0, Color("f1d36d"))
