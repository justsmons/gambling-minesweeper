extends Label

@export var onesec: Timer
@export var labelll: Label
@export var timeRemaining: int = 500

func _ready() -> void:
	text=str(timeRemaining)

func _process(_delta: float) -> void:
	text=str(timeRemaining)

func _on_timer_timeout() -> void:
	if timeRemaining > 0:
		timeRemaining -= 1
	else:
		onesec.stop()
		
	if timeRemaining<=100:
		label_settings.font_color = Color.RED
	else:
		label_settings.font_color = Color.BLACK

func _on_minegrid_add_time(addTime) -> void:
	timeRemaining+=addTime


func _on_minegrid_board_generated() -> void:
	onesec.start()
