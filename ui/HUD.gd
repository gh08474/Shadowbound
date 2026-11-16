extends CanvasLayer

@onready var health_bar: ProgressBar = $HealthBar

func _ready() -> void:
	# Initialize bar at full health
	update_health(100, 100)

## Updates the HUD health bar and label.
## Connect Player's health_changed(current_health, max_health) signal to this function. (Or the equivalent existing func)
func update_health(current_health: int, max_health: int) -> void:
	health_bar.max_value = max_health
	health_bar.value = clamp(current_health, 0, max_health)
