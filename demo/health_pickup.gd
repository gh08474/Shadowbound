extends Area2D
## Practice healing item. Member 3 can reuse this pattern for pickups.

@export var heal_amount: int = 2

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    queue_redraw()

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player") and body.has_method("heal"):
        if body.heal(heal_amount):
            queue_free()

func _draw() -> void:
    draw_circle(Vector2.ZERO, 14.0, Color("278e65"))
    draw_rect(Rect2(-3.0, -9.0, 6.0, 18.0), Color("e4fff0"))
    draw_rect(Rect2(-9.0, -3.0, 18.0, 6.0), Color("e4fff0"))
