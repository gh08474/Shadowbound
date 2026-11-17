extends CharacterBody2D
## Group integration: Malcolm's sprite and knockback + enemy pursuit and damage.
## Works with Player.tscn's attack query: layer 3 and take_damage(damage, attacker_position).

signal health_changed(current_health: int, maximum_health: int)
signal died

@export var is_boss: bool = false
@export var max_health: int = 3
@export var move_speed: float = 95.0
@export var detection_radius: float = 340.0
@export var attack_radius: float = 42.0
@export var attack_damage: int = 1
@export var attack_cooldown: float = 1.15
@export var knockback_strength: float = 220.0
@export var pulse_radius: float = 112.0
@export var pulse_damage: int = 2
@export var pulse_interval: float = 4.5
@export var pulse_warning: float = 1.0

var health: int = 3
var _player: Node2D = null
var _attack_timer: float = 0.0
var _pulse_timer: float = 3.0
var _warning_timer: float = 0.0
var _hit_flash: float = 0.0
var _knockback_velocity: Vector2 = Vector2.ZERO
var _defeated: bool = false

func _ready() -> void:
    add_to_group("enemies")
    if is_boss:
        add_to_group("boss")
    health = max_health
    _find_player()
    health_changed.emit(health, max_health)
    queue_redraw()

func _find_player() -> void:
    _player = get_tree().get_first_node_in_group("player") as Node2D

func _physics_process(delta: float) -> void:
    if _defeated:
        return

    _attack_timer = maxf(0.0, _attack_timer - delta)
    _hit_flash = maxf(0.0, _hit_flash - delta)
    _knockback_velocity = _knockback_velocity.move_toward(Vector2.ZERO, 700.0 * delta)

    if not is_instance_valid(_player):
        _find_player()

    var chase_velocity: Vector2 = Vector2.ZERO
    if is_instance_valid(_player) and not _player.get("is_dead"):
        var distance: float = global_position.distance_to(_player.global_position)
        if _warning_timer > 0.0:
            # Warning circle gives the player time to escape the boss attack.
            _warning_timer -= delta
            if _warning_timer <= 0.0:
                if global_position.distance_to(_player.global_position) <= pulse_radius:
                    _player.take_damage(pulse_damage)
                _pulse_timer = pulse_interval
        else:
            if distance <= detection_radius:
                if distance > attack_radius:
                    chase_velocity = global_position.direction_to(_player.global_position) * move_speed
                elif _attack_timer <= 0.0:
                    _player.take_damage(attack_damage)
                    _attack_timer = attack_cooldown
            if is_boss and distance <= detection_radius:
                _pulse_timer -= delta
                if _pulse_timer <= 0.0:
                    _warning_timer = pulse_warning

    velocity = chase_velocity + _knockback_velocity
    move_and_slide()  # Honors dungeon walls and player collisions.
    queue_redraw()

func take_damage(damage: int, attacker_position: Vector2 = Vector2.ZERO) -> void:
    # The second argument preserves Malcolm's new knockback integration.
    if _defeated or damage <= 0:
        return
    health = maxi(0, health - damage)
    _hit_flash = 0.18
    health_changed.emit(health, max_health)
    if health == 0:
        _defeated = true
        died.emit()
        queue_free()
        return

    var away: Vector2 = global_position - attacker_position
    if away.length_squared() > 0.01:
        _knockback_velocity = away.normalized() * knockback_strength
    queue_redraw()

func _draw() -> void:
    # The enemy sprite itself is Malcolm's res://world/enemy.png.
    # These are small additions, not a replacement for that artwork.
    if is_boss:
        draw_circle(Vector2.ZERO, 30.0, Color(0.50, 0.22, 0.72, 0.22))
        if _warning_timer > 0.0:
            draw_circle(Vector2.ZERO, pulse_radius, Color(0.72, 0.30, 0.94, 0.15))
            draw_arc(Vector2.ZERO, pulse_radius, 0.0, TAU, 64, Color(0.88, 0.55, 1.0, 0.95), 4.0, true)

    if _hit_flash > 0.0:
        draw_circle(Vector2.ZERO, 22.0 if is_boss else 17.0, Color(1.0, 0.7, 0.7, 0.28))

    var bar_width: float = 50.0 if is_boss else 32.0
    var bar_top: float = -44.0 if is_boss else -29.0
    draw_rect(Rect2(-bar_width / 2.0, bar_top, bar_width, 5.0), Color("2b2432"))
    draw_rect(Rect2(-bar_width / 2.0, bar_top, bar_width * float(health) / float(maxi(1, max_health)), 5.0), Color("be78f5") if is_boss else Color("df728a"))
