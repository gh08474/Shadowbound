extends Control

## Path to the main playable level scene (update if the main scene is named differently) (can be done in inspector)
@export_file("*.tscn") var main_game_scene: String = "res://world/GameScene.tscn"
## Path to the start screen scene
@export_file("*.tscn") var start_screen_scene: String = "res://ui/StartScreen.tscn"

@onready var play_again_button: Button = $CenterContainer/VBoxContainer/PlayAgainButton
@onready var menu_button: Button = $CenterContainer/VBoxContainer/MenuButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

func _ready() -> void:
	#This makes the mouse cursor visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	play_again_button.pressed.connect(_on_play_again_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	play_again_button.grab_focus()

func _on_play_again_pressed() -> void:
	if ResourceLoader.exists(main_game_scene):
		get_tree().change_scene_to_file(main_game_scene)
	else:
		print("Play Again pressed! Waiting for Gabe's main scene at: ", main_game_scene)
		

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file(start_screen_scene)

func _on_quit_pressed() -> void:
	get_tree().quit()
