extends CharacterBody2D
## Shadowbound player: movement, melee attacks, health, healing, and death.
## Designed for Godot 4.x. Teammates can instance scenes/Player.tscn.

signal health_changed(current_health: int, maximum_health: int)
signal damage_received(amount: int)
signal attacked
signal died

@export var move_speed: float = 220.0
@export var max_health: int = 5
@export var attack_damage: int = 1
@export var attack_reach: float = 33.0
@export var attack_radius: float = 25.0
@export var attack_cooldown: float = 0.35
@export var invulnerability_seconds: float = 0.75

var health: int = 5
var facing_direction: Vector2 = Vector2.DOWN
var controls_enabled: bool = true
var is_dead: bool = false

var _cooldown_remaining: float = 0.0
var _attack_flash_remaining: float = 0.0
var _invulnerability_remaining: float = 0.0
var _attack_shape: CircleShape2D = CircleShape2D.new()


func _ready() -> void:
    health = max_health
    _attack_shape.radius = attack_radius
    health_changed.emit(health, max_health)
    queue_redraw()


func _physics_process(delta: float) -> void:
    _cooldown_remaining = maxf(0.0, _cooldown_remaining - delta)
    _attack_flash_remaining = maxf(0.0, _attack_flash_remaining - delta)
    _invulnerability_remaining = maxf(0.0, _invulnerability_remaining - delta)

    if is_dead or not controls_enabled:
        velocity = Vector2.ZERO
        queue_redraw()
        return

    # Built-in arrow-key actions + physical WASD (no Input Map changes needed).
    var horizontal: float = Input.get_axis("ui_left", "ui_right")
    var vertical: float = Input.get_axis("ui_up", "ui_down")
    if Input.is_physical_key_pressed(KEY_A):
        horizontal -= 1.0
    if Input.is_physical_key_pressed(KEY_D):
        horizontal += 1.0
    if Input.is_physical_key_pressed(KEY_W):
        vertical -= 1.0
    if Input.is_physical_key_pressed(KEY_S):
        vertical += 1.0

    var direction: Vector2 = Vector2(horizontal, vertical).limit_length(1.0)
    velocity = direction * move_speed
    if direction.length_squared() > 0.0:
        facing_direction = direction.normalized()
    move_and_slide() # Uses the CollisionShape2D to prevent walking through walls.

    # Holding Space or J attacks repeatedly, limited by the cooldown.
    if (Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_J)) and _cooldown_remaining <= 0.0:
        _perform_attack()
    queue_redraw()


func _perform_attack() -> void:
    _cooldown_remaining = attack_cooldown
    _attack_flash_remaining = 0.16
    attacked.emit()

    # Check a circle directly ahead of the player against enemy collision layer 3.
    # The physics query runs in _physics_process, so no Area2D timing issues.
    _attack_shape.radius = attack_radius
    var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
    query.shape = _attack_shape
    query.transform = Transform2D(0.0, global_position + facing_direction * attack_reach)
    query.collision_mask = 4 # Enemy layer 3 (bit value 4).
    query.collide_with_bodies = true
    query.collide_with_areas = false
    query.exclude = [get_rid()]

    var hits: Array[Dictionary] = get_world_2d().direct_space_state.intersect_shape(query, 16)
    for hit in hits:
        var enemy: Node = hit.get("collider") as Node
        if enemy != null and enemy.is_in_group("enemies") and enemy.has_method("take_damage"):
            enemy.take_damage(attack_damage)


func take_damage(amount: int) -> void:
    # Called by enemy attacks or damaging objects.
    if is_dead or _invulnerability_remaining > 0.0 or amount <= 0:
        return
    var previous_health: int = health
    health = maxi(0, health - amount)
    _invulnerability_remaining = invulnerability_seconds
    health_changed.emit(health, max_health)
    damage_received.emit(previous_health - health)
    if health <= 0:
        is_dead = true
        velocity = Vector2.ZERO
        died.emit()
    queue_redraw()


func heal(amount: int) -> bool:
    # Called by health pickups. Returns true if any health was restored.
    if is_dead or amount <= 0 or health >= max_health:
        return false
    health = mini(max_health, health + amount)
    health_changed.emit(health, max_health)
    queue_redraw()
    return true


func _draw() -> void:
    # Placeholder art; Member 4 can replace this with a Sprite2D later.
    var body_color: Color = Color("698cd0")
    if is_dead:
        body_color = Color("50505c")
    elif _invulnerability_remaining > 0.0 and int(_invulnerability_remaining * 12.0) % 2 == 0:
        body_color.a = 0.35
    draw_circle(Vector2.ZERO, 13.0, Color("17293d"))
    draw_circle(Vector2.ZERO, 11.0, body_color)
    draw_circle(facing_direction * 6.0, 3.0, Color("eaf5ff"))
    draw_circle(facing_direction * 7.0, 1.6, Color("17293d"))
    if _attack_flash_remaining > 0.0 and not is_dead:
        draw_arc(facing_direction * attack_reach, attack_radius, 0.0, TAU, 30, Color("f2d36c"), 4.0, true)
