extends Node2D
## Hooks the group's player, dungeon, enemy and UI scenes together.
@onready var player = $Player
@onready var boss = $Boss
@onready var hud = $HUD
var _ending: bool = false

func _ready() -> void:
    # Show all of Nathan's 1152x648 world instead of centering on the player.
    player.get_node("Camera2D").enabled = false
    $WorldCamera.make_current()
    player.health_changed.connect(hud.update_health)
    player.died.connect(_on_player_died)
    boss.died.connect(_on_boss_died)
    hud.update_health(player.health, player.max_health)

func _on_player_died() -> void:
    if _ending:
        return
    _ending = true
    call_deferred("_change_to", "res://ui/GameOverScreen.tscn")

func _on_boss_died() -> void:
    if _ending:
        return
    _ending = true
    player.controls_enabled = false
    call_deferred("_change_to", "res://ui/VictoryScreen.tscn")

func _change_to(scene_path: String) -> void:
    get_tree().change_scene_to_file(scene_path)
