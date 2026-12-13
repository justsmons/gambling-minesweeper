extends AnimatedSprite2D

func _ready() -> void:
	play("mineExplosion")
	animation_finished.connect(queue_free)
