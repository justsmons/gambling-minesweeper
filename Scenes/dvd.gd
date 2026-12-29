extends Control

@onready var dvd:Sprite2D=$DVD

var randneg:float=randf_range(-5,-0.7)
var randpos:float=randf_range(0.7,5) 	
var randval:int=randi_range(0,3)
var xAdd:float=0
var yAdd:float=0
var winWidth:float=0.0
var winHeight:float=0.0

func _ready() -> void:
	winWidth=self.get_rect().end.x
	winHeight=self.get_rect().end.y
	if randval==0:
		xAdd=randneg
		yAdd=randneg
	elif randval==1:
		xAdd=randpos
		yAdd=randneg
	elif randval==2:
		xAdd=randneg
		yAdd=randpos
	elif randval==3:
		xAdd=randpos
		yAdd=randpos

func _process(_delta: float) -> void:
	dvd.position.x+=xAdd
	dvd.position.y+=yAdd
	if dvd.position.x+50 >= winWidth:
		randneg=randf_range(-5,-0.7)
		xAdd=randneg
	if dvd.position.y+50 >= winHeight:
		randneg=randf_range(-5,-0.7)
		yAdd=randneg
	if dvd.position.y-50 <= 0:
		randpos=randf_range(0.7,5)
		yAdd=randpos
	if dvd.position.x-50 <= 0:
		randpos=randf_range(0.7,5)
		xAdd=randpos
