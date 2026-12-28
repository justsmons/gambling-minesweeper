extends ProgressBar

signal healthBarChanged
signal healthZero

@export var mineGrid: TileMapLayer
@export var healthDisplay: Label

@onready var timer := $Timer
@onready var damageBar := $DamageBar

var _bar_tween: Tween
var _dmg_tween: Tween


func _pct() -> float:
	return 0.0 if mineGrid.maxHealth <= 0 else float(mineGrid.health) * 100.0 / float(mineGrid.maxHealth)


func _tween_prop(node: Object, prop: String, to: float, dur: float, prev: Tween) -> Tween:
	if prev and prev.is_valid():
		prev.kill()
	var t := create_tween()
	t.tween_property(node, prop, to, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	return t


func update() -> void:
	var p := _pct()
	healthDisplay.text = str(int(round(p)))
	_bar_tween = _tween_prop(self, "value", p, 0.2, _bar_tween)
	timer.start()
	healthBarChanged.emit()
	if p <= 0.0:
		healthZero.emit()


func _ready() -> void:
	mineGrid.healthChanged.connect(update)
	var p := _pct()
	value = p
	damageBar.value = p
	healthDisplay.text = str(int(round(p)))


func _on_timer_timeout() -> void:
	_dmg_tween = _tween_prop(damageBar, "value", _pct(), 0.35, _dmg_tween)
