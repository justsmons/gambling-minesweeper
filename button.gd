extends Button
@onready var button_not_pressed: NinePatchRect = $"../ButtonNotPressed"
@onready var button_press: NinePatchRect = $"../ButtonPressed"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_down() -> void:
	button_not_pressed.visible = false
	button_press.visible = true

func _on_button_up() -> void:
	button_not_pressed.visible = true
	button_press.visible = false
