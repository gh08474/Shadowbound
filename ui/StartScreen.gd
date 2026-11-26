extends Control

## Path to the main playable level scene (update if the main scene is named differently) (can be done in inspector)
@export_file("*.tscn") var main_game_scene: String = "res://world/GameScene.tscn"

@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

func _ready() -> void:
	#This makes the mouse cursor visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	$CenterContainer/VBoxContainer/ControlsButton.pressed.connect(_toggle_controls)
	
	# Highlight StartButton automatically for controlling via keyboard
	start_button.grab_focus()

func _on_start_pressed() -> void:
	if ResourceLoader.exists(main_game_scene):
		get_tree().change_scene_to_file(main_game_scene)
	else:
		print("Start pressed! Waiting for main scene at: ", main_game_scene)

func _on_quit_pressed() -> void:
	get_tree().quit()

func _toggle_controls() -> void:
	var controls = $CenterContainer/VBoxContainer/ControlsText
	controls.visible = not controls.visible
