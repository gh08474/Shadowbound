extends Node2D
## Simple enemy projectile. A swept ray catches walls and players even at high speed.
var direction: Vector2 = Vector2.RIGHT
var speed: float = 270.0
var damage: int = 1
var tint: Color = Color("78dfcb")
var _life: float = 2.6

func _physics_process(delta: float) -> void:
    _life -= delta
    if _life <= 0.0:
        queue_free()
        return
    var next_position := global_position + direction * speed * delta
    var query := PhysicsRayQueryParameters2D.create(global_position, next_position, 3)
    query.hit_from_inside = true
    var hit := get_world_2d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var body = hit.get("collider")
        if is_instance_valid(body) and body.is_in_group("player"):
            body.take_damage(damage)
        queue_free()
        return
    global_position = next_position

func _draw() -> void:
    draw_circle(Vector2.ZERO, 10, Color(tint, 0.20))
    draw_circle(Vector2.ZERO, 5, tint)
    draw_circle(Vector2.ZERO, 2, Color.WHITE)
