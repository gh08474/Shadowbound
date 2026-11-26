extends CharacterBody2D
## Original pursuit, melee, health and knockback extended with enemy roles.
signal health_changed(current_health: int, maximum_health: int)
signal died

@export_enum("Melee", "Stalker", "Mage", "Guardian") var enemy_type: int = 0
@export var is_boss: bool = false
@export var max_health: int = 3
@export var move_speed: float = 95.0
@export var detection_radius: float = 475.0
@export var attack_radius: float = 42.0
@export var attack_damage: int = 1
@export var attack_cooldown: float = 1.15
@export var knockback_strength: float = 220.0
@export var pulse_radius: float = 112.0
@export var pulse_damage: int = 2
@export var pulse_interval: float = 4.5
@export var pulse_warning: float = 1.0
const BOLT = preload("res://scripts/shadow_bolt.gd")
var health: int = 3
var _player = null
var _attack_timer: float = 0.4
var _pulse_timer: float = 3.0
var _warning_timer: float = 0.0
var _hit_flash: float = 0.0
var _knockback_velocity: Vector2 = Vector2.ZERO
var _defeated: bool = false
var _phase_two: bool = false
var _path_timer: float = 0.0
var _path: PackedVector2Array = PackedVector2Array()

func _ready() -> void:
    add_to_group("enemies")
    if is_boss:
        add_to_group("boss")
    else:
        match enemy_type:
            1:
                max_health = 2
                move_speed = 140.0
                attack_cooldown = 0.9
                $Sprite2D.modulate = Color("d88d8d")
                $Sprite2D.scale = Vector2(0.86, 0.86)
            2:
                max_health = 3
                move_speed = 78.0
                attack_radius = 245.0
                attack_cooldown = 1.85
                $Sprite2D.modulate = Color("73dfbf")
            3:
                max_health = 5
                move_speed = 65.0
                attack_damage = 2
                attack_radius = 48.0
                attack_cooldown = 1.7
                knockback_strength = 105.0
                $Sprite2D.modulate = Color("e8c48d")
                $Sprite2D.scale = Vector2(1.12, 1.12)
    health = max_health
    _find_player()
    health_changed.emit(health, max_health)
    queue_redraw()

func _find_player() -> void:
    _player = get_tree().get_first_node_in_group("player") as Node2D

func _clear_line(target: Vector2, width: float = 0.0) -> bool:
    var side := global_position.direction_to(target).orthogonal() * width
    for offset in [Vector2.ZERO, side, -side]:
        var query := PhysicsRayQueryParameters2D.create(global_position + offset, target + offset, 1)
        if not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
            return false
    return true

func _chase_direction(delta: float) -> Vector2:
    if _clear_line(_player.global_position, 17.0):
        _path_timer = 0.0
        return global_position.direction_to(_player.global_position)
    _path_timer -= delta
    if _path_timer <= 0.0:
        _path_timer = 0.3
        var manager = get_tree().get_first_node_in_group("level_controller")
        if manager != null:
            _path = manager.path_between(global_position, _player.global_position)
    while _path.size() > 0 and global_position.distance_to(_path[0]) < 11.0:
        _path.remove_at(0)
    if _path.size() > 0:
        return global_position.direction_to(_path[0])
    return global_position.direction_to(_player.global_position)

func _physics_process(delta: float) -> void:
    if _defeated:
        return
    _attack_timer = maxf(0.0, _attack_timer - delta)
    _hit_flash = maxf(0.0, _hit_flash - delta)
    _knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, 700.0 * delta)
    if not is_instance_valid(_player):
        _find_player()
    var chase_velocity := Vector2.ZERO
    if is_instance_valid(_player) and not _player.get("is_dead"):
        var distance: float = global_position.distance_to(_player.global_position)
        if _warning_timer > 0.0:
            _warning_timer -= delta
            if _warning_timer <= 0.0:
                if distance <= pulse_radius and _clear_line(_player.global_position):
                    _player.take_damage(pulse_damage)
                if _phase_two:
                    for i in range(8):
                        _shoot(Vector2.RIGHT.rotated(float(i) * TAU / 8.0))
                _pulse_timer = pulse_interval
        elif distance <= detection_radius:
            if distance > attack_radius or not _clear_line(_player.global_position):
                chase_velocity = _chase_direction(delta) * move_speed
            elif _attack_timer <= 0.0:
                if enemy_type == 2 and not is_boss:
                    _shoot(global_position.direction_to(_player.global_position))
                else:
                    _player.take_damage(attack_damage)
                _attack_timer = attack_cooldown
            if is_boss:
                _pulse_timer -= delta
                if _pulse_timer <= 0.0:
                    _warning_timer = pulse_warning
    velocity = chase_velocity + _knockback_velocity
    move_and_slide()
    queue_redraw()

func _shoot(direction: Vector2) -> void:
    var bolt = BOLT.new()
    bolt.direction = direction
    bolt.position = global_position
    if is_boss:
        bolt.tint = Color("e29cff")
        bolt.speed = 235.0
    get_parent().call_deferred("add_child", bolt)

func take_damage(damage: int, attacker_position: Vector2 = Vector2.ZERO) -> void:
    if _defeated or damage <= 0:
        return
    health = maxi(0, health - damage)
    _hit_flash = 0.18
    health_changed.emit(health, max_health)
    if health == 0:
        _defeated = true
        velocity = Vector2.ZERO
        set_deferred("collision_layer", 0)
        set_deferred("collision_mask", 0)
        died.emit()
        var tween := create_tween()
        tween.tween_property(self, "modulate:a", 0.0, 0.22)
        tween.tween_callback(queue_free)
        return
    if is_boss and not _phase_two and health * 2 <= max_health:
        _phase_two = true
        move_speed = 110.0
        attack_cooldown = 0.85
        pulse_interval = 2.8
        pulse_radius = 130.0
        _pulse_timer = minf(_pulse_timer, 1.0)
        $Sprite2D.modulate = Color("ff719f")
    var away := global_position - attacker_position
    if away.length_squared() > 0.01:
        _knockback_velocity = away.normalized() * knockback_strength
    queue_redraw()

func _draw() -> void:
    if is_boss:
        draw_circle(Vector2.ZERO, 30, Color(0.75, 0.22, 0.45, 0.22) if _phase_two else Color(0.50, 0.22, 0.72, 0.22))
        # A crown and expanding warning ring distinguish the boss.
        draw_colored_polygon(PackedVector2Array([Vector2(-13,-28), Vector2(-14,-41), Vector2(-6,-35), Vector2(0,-45), Vector2(6,-35), Vector2(14,-41), Vector2(13,-28)]), Color("e3ba73"))
        if _warning_timer > 0.0:
            draw_circle(Vector2.ZERO, pulse_radius, Color(0.72, 0.30, 0.94, 0.15))
            draw_arc(Vector2.ZERO, pulse_radius, 0.0, TAU, 64, Color("e69bff"), 4.0, true)
            draw_arc(Vector2.ZERO, pulse_radius * (1.0 - clampf(_warning_timer / pulse_warning, 0.0, 1.0)), 0.0, TAU, 48, Color("d782c9"), 2.0, true)
    elif enemy_type == 1:
        draw_line(Vector2(-17, 8), Vector2(-23, 1), Color("f1a3a3"), 3)
        draw_line(Vector2(17, 8), Vector2(23, 1), Color("f1a3a3"), 3)
    elif enemy_type == 2:
        draw_line(Vector2(19, 12), Vector2(19, -15), Color("876b54"), 4)
        draw_circle(Vector2(19,-15), 5, Color("73dfbf"))
    elif enemy_type == 3:
        draw_rect(Rect2(-24,-5,10,19), Color("e8c48d"))
        draw_rect(Rect2(-22,-3,6,15), Color("806a55"))
    if _hit_flash > 0.0:
        draw_circle(Vector2.ZERO, 22.0 if is_boss else 17.0, Color(1.0, 0.7, 0.7, 0.35))
    var bar_width := 50.0 if is_boss else 32.0
    var bar_top := -51.0 if is_boss else -29.0
    draw_rect(Rect2(-bar_width / 2.0, bar_top, bar_width, 5.0), Color("2b2432"))
    draw_rect(Rect2(-bar_width / 2.0, bar_top, bar_width * float(health) / float(maxi(1, max_health)), 5.0), Color("be78f5") if is_boss else Color("df728a"))
