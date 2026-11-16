
extends Area2D

@export var heal_amount: int = 25

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("heal"):
		var healed: bool = body.heal(heal_amount)

		if healed:
			queue_free()
