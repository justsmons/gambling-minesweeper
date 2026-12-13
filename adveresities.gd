extends Node
var active_adversities: Dictionary = {}
var adversities:Array = [
	"Think fast!"
]
signal adversity_added(name)
signal adversity_removed(name)
func add_adversity(name: String, duration: float = -1.0) -> void:
	if active_adversities.has(name):
		print(name, " is already active!")
		return
	if !(adversities.has(name)):
		push_error("Not a adversity")
		return
	active_adversities[name] = {
		"clears_left": duration,
		"permanent": duration <= 0
	}
	adversity_removed.emit(name)
	print("Adversity activated: ", name)
func remove_adversity(name: String) -> void:
	if not active_adversities.has(name):
		return
	adversity_removed.emit(name)
	active_adversities.erase(name)
	print("Adversity removed: ", name)
func has_adversity(name: String) -> bool:
	return active_adversities.has(name)
# Called when the node enters the scene tree for the first time.
func adversity_update() ->void:
	for adversity in active_adversities:
		if active_adversities[adversity]["clears_left"] == 1:
			remove_adversity(adversity)
		if active_adversities[adversity]["permanent"]:
			active_adversities[adversity]["clears_left"] -= 1
