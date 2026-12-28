extends Button

@onready var stats_clicked: NinePatchRect = $"../StatsClicked"
@onready var stats_not_clicked: NinePatchRect = $"../StatsNotClicked"
@onready var statsScene = preload("res://Scenes/RunStats.tscn")

func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_down() -> void:
	stats_clicked.visible = true
	stats_not_clicked.visible = false

func _on_button_up() -> void:
	stats_not_clicked.visible = true
	stats_clicked.visible = false
	get_tree().change_scene_to_file("res://Scenes/RunStats.tscn")
