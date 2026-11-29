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

#This is a reference to the AudioStreamPlayer connected to the Player to play the attack sfx
@onready var attack_sound_player: AudioStreamPlayer = $AttackSoundPlayer
@onready var heal_sound_player: AudioStreamPlayer = $HealSoundPlayer
var health: int = 5
var facing_direction: Vector2 = Vector2.DOWN
var controls_enabled: bool = true
var is_dead: bool = false

var _cooldown_remaining: float = 0.0
var _attack_flash_remaining: float = 0.0
var _invulnerability_remaining: float = 0.0
var _attack_shape: CircleShape2D = CircleShape2D.new()
var _walk_time: float = 0.0
var _dash_remaining: float = 0.0
var _dash_cooldown: float = 0.0
var _dash_held: bool = false
var _dash_direction: Vector2 = Vector2.DOWN


func _ready() -> void:
	health = max_health
	_attack_shape.radius = attack_radius
	health_changed.emit(health, max_health)
	queue_redraw()


func _physics_process(delta: float) -> void:
	_cooldown_remaining = maxf(0.0, _cooldown_remaining - delta)
	_attack_flash_remaining = maxf(0.0, _attack_flash_remaining - delta)
	_invulnerability_remaining = maxf(0.0, _invulnerability_remaining - delta)
	_dash_remaining = maxf(0.0, _dash_remaining - delta)
	_dash_cooldown = maxf(0.0, _dash_cooldown - delta)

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
		_walk_time += delta * 10.0
		facing_direction = direction.normalized()
	# Shift starts one short dash; holding it does not repeatedly trigger it.
	var dash_pressed := Input.is_physical_key_pressed(KEY_SHIFT)
	if dash_pressed and not _dash_held and _dash_cooldown <= 0.0:
		_dash_direction = direction.normalized() if direction.length_squared() > 0.0 else facing_direction
		_dash_remaining = 0.18
		_dash_cooldown = 1.0
	_dash_held = dash_pressed
	if _dash_remaining > 0.0:
		velocity = _dash_direction * 530.0
		facing_direction = _dash_direction
	move_and_slide() # Uses the CollisionShape2D to prevent walking through walls.

	# Holding Space or J attacks repeatedly, limited by the cooldown.
	if (Input.is_physical_key_pressed(KEY_SPACE) or Input.is_physical_key_pressed(KEY_J)) and _cooldown_remaining <= 0.0 and _dash_remaining <= 0.0:
		_perform_attack()
	queue_redraw()


func _perform_attack() -> void:
	_cooldown_remaining = attack_cooldown
	_attack_flash_remaining = 0.16
	if attack_sound_player != null and attack_sound_player.stream != null:
		attack_sound_player.play()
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
		var enemy = hit.get("collider") as Node2D
		if enemy != null and enemy.is_in_group("enemies") and enemy.has_method("take_damage"):
			# Prevent attacks from passing through solid dungeon walls.
			var wall_query := PhysicsRayQueryParameters2D.create(global_position, enemy.global_position, 1)
			if get_world_2d().direct_space_state.intersect_ray(wall_query).is_empty():
				enemy.take_damage(attack_damage, global_position)


func take_damage(amount: int) -> void:
	# Called by enemy attacks or damaging objects.
	if is_dead or _invulnerability_remaining > 0.0 or _dash_remaining > 0.0 or amount <= 0:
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
	if heal_sound_player != null and heal_sound_player.stream != null:
		heal_sound_player.play()
	health_changed.emit(health, max_health)
	queue_redraw()
	return true


func _draw() -> void:
	# Small top-down dungeon rogue. Everything is drawn in code: no sprite or
	# external art files to import. The scene and collision shape are unchanged.
	# The design rotates to match the player's current movement direction.
	var facing_angle: float = facing_direction.angle() - PI / 2.0

	if _dash_remaining > 0.0:
		draw_circle(-_dash_direction * 16.0, 18.0, Color(0.7, 0.4, 1.0, 0.30))
	# Ground shadow stays below the character to make the shape readable.
	draw_circle(Vector2(1, 7), 15.0, Color(0.03, 0.02, 0.07, 0.30))
	draw_set_transform(Vector2.ZERO, facing_angle)

	var step: float = sin(_walk_time) * 2.0 if velocity.length_squared() > 10.0 else 0.0
	var ink: Color = Color("151422")
	var cloak_edge: Color = Color("392647")
	var cloak: Color = Color("483052")
	var armor: Color = Color("555b6c")
	var silver: Color = Color("a8aaba")
	var purple: Color = Color("b56df8")
	var glow: Color = Color("e4c3ff")

	# Boots, visible below the cape; subtle alternating walking animation.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-11, 10 + step), Vector2(-3, 10 + step),
		Vector2(-3, 21 + step), Vector2(-11, 21 + step)
	]), ink)
	draw_colored_polygon(PackedVector2Array([
		Vector2(3, 10 - step), Vector2(11, 10 - step),
		Vector2(11, 21 - step), Vector2(3, 21 - step)
	]), ink)
	draw_line(Vector2(-10, 17 + step), Vector2(-4, 17 + step), Color("806771"), 2.0)
	draw_line(Vector2(4, 17 - step), Vector2(10, 17 - step), Color("806771"), 2.0)

	# Hooded cloak: dark purple trim and a torn lower hem.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, -12), Vector2(-18, 4), Vector2(-16, 19),
		Vector2(-10, 15), Vector2(-4, 21), Vector2(0, 16),
		Vector2(5, 20), Vector2(12, 14), Vector2(16, 18),
		Vector2(18, 3), Vector2(12, -12)
	]), ink)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-11, -11), Vector2(-16, 4), Vector2(-13, 15),
		Vector2(-8, 12), Vector2(-2, 17), Vector2(4, 14),
		Vector2(10, 12), Vector2(13, 15), Vector2(16, 3),
		Vector2(11, -11)
	]), cloak_edge)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -7), Vector2(-12, 5), Vector2(-6, 13),
		Vector2(7, 13), Vector2(12, 5), Vector2(8, -7)
	]), cloak)

	# Leather chest armor, belt, and steel shoulder plates.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10, -2), Vector2(10, -2), Vector2(9, 10), Vector2(-9, 10)
	]), ink)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -1), Vector2(0, 3), Vector2(8, -1),
		Vector2(6, 9), Vector2(-6, 9)
	]), armor)
	draw_line(Vector2(-8, 9), Vector2(8, 9), Color("a17e6c"), 3.0)
	draw_line(Vector2(-1, 9), Vector2(2, 9), silver, 2.0)
	draw_circle(Vector2(-11, -3), 5.0, ink)
	draw_circle(Vector2(-11, -4), 3.8, silver)
	draw_circle(Vector2(11, -3), 5.0, ink)
	draw_circle(Vector2(11, -4), 3.8, armor)

	# Hood / face. A purple outline makes the silhouette recognizable.
	draw_circle(Vector2(0, -8), 11.5, ink)
	draw_circle(Vector2(0, -8), 10.0, Color("765088"))
	draw_circle(Vector2(0, -7), 8.0, Color("282133"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-6, -5), Vector2(6, -5), Vector2(4, 0), Vector2(-4, 0)
	]), Color("b99880"))
	draw_line(Vector2(-4, -4), Vector2(-1, -4), glow, 1.3)
	draw_line(Vector2(1, -4), Vector2(4, -4), glow, 1.3)
	draw_line(Vector2(-8, -13), Vector2(0, -18), purple, 1.5)
	draw_line(Vector2(0, -18), Vector2(8, -13), purple, 1.5)

	# Glowing amethyst clasp on the chest.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 1), Vector2(3, 5), Vector2(0, 9), Vector2(-3, 5)
	]), purple)
	draw_line(Vector2(0, 2), Vector2(0, 7), glow, 1.0)

	# Short sword in the right hand. The purple gem matches the game's logo.
	# During an attack the sword shifts forward slightly.
	var sword_y: float = -2.0 if _attack_flash_remaining > 0.0 else 3.0
	draw_line(Vector2(13, sword_y), Vector2(17, 13 + sword_y), ink, 5.0)
	draw_line(Vector2(13, 7 + sword_y), Vector2(21, 7 + sword_y), silver, 3.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(15, 11 + sword_y), Vector2(21, 11 + sword_y),
		Vector2(20, 26 + sword_y), Vector2(18, 30 + sword_y)
	]), silver)
	draw_line(Vector2(18, 13 + sword_y), Vector2(18, 26 + sword_y), purple, 1.6)
	draw_circle(Vector2(17, 9 + sword_y), 2.0, glow)

	# A bright slash appears when attacking. This is visual only; the actual
	# hit detection above still uses the original attack shape and damage.
	if _attack_flash_remaining > 0.0 and not is_dead:
		draw_arc(Vector2(0, 1), 35.0, 0.28, PI - 0.28, 22, Color(0.73, 0.34, 1.0, 0.55), 6.0, true)
		draw_arc(Vector2(0, 1), 35.0, 0.28, PI - 0.28, 22, glow, 2.3, true)

	# Visual feedback when damaged or dead; no changes to health logic.
	if _invulnerability_remaining > 0.0 and int(_invulnerability_remaining * 12.0) % 2 == 0:
		draw_circle(Vector2(0, -1), 14.0, Color(0.9, 0.5, 1.0, 0.25))
	if is_dead:
		draw_circle(Vector2.ZERO, 20.0, Color(0.07, 0.06, 0.09, 0.55))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)  # Restore default drawing transform.
