extends Button
@onready var play_clicked: NinePatchRect = $"../PlayClicked"
@onready var play_not_clicked: NinePatchRect = $"../PlayNotClicked"
@onready var options_clicked: NinePatchRect = $"../OptionsClicked"
@onready var options_not_clicked: NinePatchRect = $"../OptionsNotClicked"
@onready var credits_clicked: NinePatchRect = $"../CreditsClicked"
@onready var credits_not_clicked: NinePatchRect = $"../CreditsNotClicked"
@onready var mainScene = preload("res://Scenes/main.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_down() -> void:
	play_clicked.visible = true
	play_not_clicked.visible = false

func _on_button_up() -> void:
	play_not_clicked.visible = true
	play_clicked.visible = false
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_options_button_down() -> void:
	options_clicked.visible = true
	options_not_clicked.visible = false


func _on_options_button_up() -> void:
	options_not_clicked.visible = true
	options_clicked.visible = false


func _on_credits_button_down() -> void:
	credits_clicked.visible = true
	credits_not_clicked.visible = false


func _on_credits_button_up() -> void:
	credits_not_clicked.visible = true
	credits_clicked.visible = false
