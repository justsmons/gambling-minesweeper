extends Camera2D

@export var decay_rate: float = 5.0 
@export var max_offset: Vector2 = Vector2(12.0, 12.0)
var trauma: float = 0

var edgeMargin = 5
var cameraSpeed = 200
var boardSize = Vector2i(475,475)
var viewportSize = Vector2i(400,400)
var zoom_x = 2
var zoom_y = 2

var zoomSpeed = Vector2(0.1,0.1)
var minZoom = Vector2(0.8,0.8)
var maxZoom = Vector2(2,2)

func _ready() -> void:
	pass
	
func _process(delta: float) -> void:
	
	var mousePos = get_viewport().get_mouse_position()
	var moveVector = Vector2.ZERO
	
	if Input.is_action_just_released("scroll_up"):
		zoom = clamp(zoom,minZoom,maxZoom) + zoomSpeed
	if Input.is_action_just_released("scroll_down"):
		zoom = clamp(zoom,minZoom,maxZoom) - zoomSpeed
	
	if mousePos.x<=edgeMargin:
		moveVector.x=-cameraSpeed*delta
	elif mousePos.x >= viewportSize.x-edgeMargin:
		moveVector.x=cameraSpeed*delta
	
	if mousePos.y<=edgeMargin:
		moveVector.y=-cameraSpeed*delta
	elif mousePos.y>=viewportSize.y-edgeMargin:
		moveVector.y=cameraSpeed*delta
	position+=moveVector
	
	
	#screenshake
	if trauma > 0.0:
		trauma = max(trauma - decay_rate * delta, 0.0)
		var shake_amount = trauma * trauma
		offset = Vector2(
			randf_range(-1.0, 1.0) * max_offset.x * shake_amount,
			randf_range(-1.0, 1.0) * max_offset.y * shake_amount
		)
	else:
		offset = Vector2.ZERO

func shake(amount: float) -> void:
	trauma = trauma + amount


func _on_minegrid_mine_exploded() -> void:
	shake(5)


func _on_minegrid_game_over() -> void:
	shake(10)
