extends CharacterBody2D

## Under the Enemy -> CollisionObject2D property, the Collision is at 2 with no mask, so that it doesn't push the player
## Make sure the player's attack hitbox's mask is on the same layer as the Enemy (so Layer 2)

const SPEED: int = 300
const KNOCKBACK_FORCE: int = 100

var is_alive: bool = true
var health: int = 3 ## Health Points; you can change it to whatever you want
var target = null ## no target in sight

func _physics_process(delta: float) -> void:
	if is_alive and target: ## Player in sight
		_attack(delta)
	if Input.is_action_just_pressed("ui_accept"): ## Spacebar press; delete this and put condition in Player script
		take_damage(1, position)

func _attack(delta: float) -> void:  ## Chase & Attack
	var direction = (target.position - position).normalized()
	position += direction * SPEED * delta

func take_damage(damage: int, attacker_position: Vector2) -> void: ## Lose Health; call this in Player script
	health -= damage
	print(health)
	if health <= 0:
		_die()
	else:
		# Knockback
		var knockback_direction = (position - attacker_position).normalized()
		var target_position = position + knockback_direction * KNOCKBACK_FORCE
		
		var tween = create_tween() ##Ease in effecte
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self, "position", target_position, 0.5)

func _die() -> void:
	is_alive = false
	
	# Disable collisions
	$CollisionShape2D.set_deferred("disabled", true)
	$Sight/Range.set_deferred("disabled", true)

func _on_sight_body_entered(body: Node2D) -> void: ## If the Player enters the range
	if body.name == "Player":
		target = body
		print("Player detected")

func _on_sight_body_exited(body: Node2D) -> void: ## If Player leaves range
	if body.name == "Player":
		target = null
		print("Player gone!")
