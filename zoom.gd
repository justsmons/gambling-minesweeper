extends Camera2D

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
	#position.x=clamp(position.x,viewportSize.x/zoom_x,boardSize.x-viewportSize.x/zoom_x)
	#position.y=clamp(position.y,viewportSize.y/zoom_y,boardSize.y-viewportSize.y/zoom_y)
