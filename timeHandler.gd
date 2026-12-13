extends Label

@export var onesec: Timer
@export var timeRemaining: int = 500

func _ready() -> void:
	onesec.start()
	text=str(timeRemaining)

func _process(delta: float) -> void:
	text=str(timeRemaining)

func _on_timer_timeout() -> void:
	if timeRemaining > 0:
		timeRemaining -= 1
	else:
		onesec.stop()

func _on_minegrid_add_time(addTime) -> void:
	timeRemaining+=addTime
