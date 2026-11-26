extends Node2D
## Shared controller for all three dungeon scenes.
@export_range(1, 3) var level_number: int = 1
@export var exit_position: Vector2 = Vector2(1040, 320)
const LEVEL_NAMES = ["The Forgotten Dungeon", "The Corrupted Depths", "The Shadow Throne"]
const NEXT_LEVELS = ["res://world/Level2.tscn", "res://world/Level3.tscn"]
const GATE = preload("res://world/exit_gate.gd")
@onready var player = $Player
@onready var hud = $HUD
var _ending: bool = false
var remaining_enemies: int = 0
var gate
var navigation: AStarGrid2D = AStarGrid2D.new()
const CELL: int = 32

func _ready() -> void:
    add_to_group("level_controller")
    player.get_node("Camera2D").enabled = false
    $WorldCamera.make_current()
    player.health_changed.connect(hud.update_health)
    player.died.connect(_on_player_died)
    hud.update_health(player.health, player.max_health)
    hud.setup_level(level_number, LEVEL_NAMES[level_number - 1])
    for enemy in get_tree().get_nodes_in_group("enemies"):
        remaining_enemies += 1
        enemy.connect("died", _on_enemy_died)
        if enemy.get("is_boss"):
            enemy.connect("health_changed", hud.update_boss)
            hud.update_boss(enemy.get("health"), enemy.get("max_health"))
    if level_number < 3:
        gate = GATE.new()
        gate.position = exit_position
        add_child(gate)
        gate.z_index = 1
    _build_navigation()
    _update_objective()

func _physics_process(_delta: float) -> void:
    if not _ending and level_number < 3 and remaining_enemies == 0:
        if player.global_position.distance_to(exit_position) < 34.0:
            _finish(NEXT_LEVELS[level_number - 1])

func _on_enemy_died() -> void:
    if _ending:
        return
    remaining_enemies = maxi(0, remaining_enemies - 1)
    _update_objective()
    if remaining_enemies == 0 and level_number == 3:
        _finish("res://ui/VictoryScreen.tscn")

func _update_objective() -> void:
    if level_number < 3:
        gate.set_open(remaining_enemies == 0)
        hud.set_objective("Exit unlocked - reach the glowing gate" if remaining_enemies == 0 else "Defeat all enemies  |  %d remaining" % remaining_enemies)
    else:
        hud.set_objective("Defeat the Shadow King")

func _on_player_died() -> void:
    _finish("res://ui/GameOverScreen.tscn")

func _finish(scene_path: String) -> void:
    if _ending:
        return
    _ending = true
    player.controls_enabled = false
    hud.allow_pause = false
    get_tree().paused = false
    get_tree().call_deferred("change_scene_to_file", scene_path)

# A small 32-pixel grid prevents enemies from running into the same wall forever.
# Mark cells that intersect a wall or obstacle (with clearance for enemy bodies).
func _build_navigation() -> void:
    navigation.region = Rect2i(0, 0, 36, 21)
    navigation.cell_size = Vector2(CELL, CELL)
    navigation.offset = Vector2(CELL / 2.0, CELL / 2.0)
    navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    navigation.update()
    var blocked: Array[Rect2] = []
    for node in find_children("*", "CollisionShape2D", true, false):
        var shape_node := node as CollisionShape2D
        if shape_node.get_parent() is StaticBody2D and shape_node.shape is RectangleShape2D:
            var extent: Vector2 = (shape_node.shape as RectangleShape2D).size
            var rect: Rect2 = shape_node.global_transform * Rect2(-extent / 2.0, extent)
            blocked.append(rect.grow(19.0))
    for x in range(36):
        for y in range(21):
            var cell := Vector2i(x, y)
            var point: Vector2 = navigation.get_point_position(cell)
            if point.y >= 648.0:
                navigation.set_point_solid(cell)
                continue
            for rect in blocked:
                if rect.has_point(point):
                    navigation.set_point_solid(cell)
                    break

func _nearest_open(point: Vector2) -> Vector2i:
    var center := Vector2i(floori(point.x / CELL), floori(point.y / CELL))
    var best := Vector2i(-1, -1)
    var distance := INF
    for x in range(center.x - 2, center.x + 3):
        for y in range(center.y - 2, center.y + 3):
            var cell := Vector2i(x, y)
            if navigation.is_in_boundsv(cell) and not navigation.is_point_solid(cell):
                var d := point.distance_squared_to(navigation.get_point_position(cell))
                if d < distance:
                    best = cell
                    distance = d
    return best

func path_between(start: Vector2, target: Vector2) -> PackedVector2Array:
    var a := _nearest_open(start)
    var b := _nearest_open(target)
    if a.x < 0 or b.x < 0:
        return PackedVector2Array()
    return navigation.get_point_path(a, b)
