extends Control

## Path to the main playable level scene (update if the main scene is named differently) (can be done in inspector)
@export_file("*.tscn") var main_game_scene: String = "res://world/GameScene.tscn"
## Path to the start screen scene
@export_file("*.tscn") var start_screen_scene: String = "res://ui/StartScreen.tscn"

@onready var retry_button: Button = $CenterContainer/VBoxContainer/RetryButton
@onready var menu_button: Button = $CenterContainer/VBoxContainer/MenuButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

func _ready() -> void:
	#Makes the mouse useable
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	retry_button.grab_focus()

func _on_retry_pressed() -> void:
	if ResourceLoader.exists(main_game_scene):
		get_tree().change_scene_to_file(main_game_scene)
	else:
		print("Retry pressed! Waiting for Gabe's main scene at: ", main_game_scene)

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(start_screen_scene)

func _on_quit_pressed() -> void:
	get_tree().quit()
