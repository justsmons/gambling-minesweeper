extends TileMapLayer

signal healthChanged
signal addTime()
signal mineExploded
signal boardGenerated
signal gameOver

@export var maxHealth:int = 60
@export var columns:int
@export var rows:int
@export var numberOfMines:int
@export var mineCounter: Label
@export var timeRemaining: Label
@export var ExplosionSFX: AudioStreamPlayer2D
@export var BigExplosionSFX: AudioStreamPlayer2D
@export var active:bool = true

const EXPLOSION = preload("res://Scenes/explosion.tscn")
const GAMEOVEREXPLOSION = preload("res://Scenes/gameOverExplosion.tscn")
const HOLE = preload("res://Scenes/hole.tscn")
const STATS = preload("res://Scenes/RunStats.tscn")

var background_width = (21 * rows) + 20
var background_height = (21 * columns) + 63
var rng = RandomNumberGenerator.new()
var randomCellPos = Vector2i(rng.randi_range(0, rows-1), rng.randi_range(0, columns-1))
var surroundingCells = []
var currentMineCount = 0
var numberOfAdjacentMines = 0

@onready var panel: Panel = $"../../Panel"
@onready var nine_patch_rect: NinePatchRect = $"../../NinePatchRect"
@onready var nine_patch_rect_2: NinePatchRect = $"../../NinePatchRect2"
@onready var health = maxHealth


const ATLAS_POSITIONS = {
	"CLOSED": Vector2i(0,3),
	"CLEAR": Vector2i(2,0),
	"MINE": Vector2i(3,2),
	"EXPLODED_MINE": Vector2i(1,4),
	"WRONG_MINE": Vector2i(0,0),
	"FLAG": Vector2i(1,3),
# ? and faces
}
const ATLAS_NUMBER_POSTIONS = {
	"1": Vector2i(2,2),
	"2": Vector2i(1,2),
	"3": Vector2i(0,2),
	"4": Vector2i(3,1),
	"5": Vector2i(2,1),
	"6": Vector2i(1,1),
	"7": Vector2i(0,1),
	"8": Vector2i(3,0),
}


#on play
func _ready():
	SetUp()


func update_background():
	var background_width = (21 * rows) + 20+6
	var background_height = (21 * (columns+1)) + 60+3+10
	var board_width1 = 21*rows + 3+1
	var board_height1 = 21*columns + 3+1
	var board_width2 = 21*rows + 3
	var board_height2 = 56.0
	panel.size = Vector2(
		background_width,
		background_height
	)
	nine_patch_rect.size = Vector2(
		board_width1,
		board_height1
	)
	nine_patch_rect_2.size = Vector2(
		board_width2,
		board_height2
	)


#Fills the board with unopened tiles
func SetUp():
	mineCounter.text=str(numberOfMines)
	for y in columns:
		for x in rows:
			set_cell(Vector2i(x,y), 0, ATLAS_POSITIONS["CLOSED"], 0)
	update_background()
	
func resetBoard():
	for y in columns:
		for x in rows:
			erase_cell(Vector2i(x,y))
	update_background()


#handles user input
func _input(event: InputEvent) -> void:
	var cellCoords: Vector2i = local_to_map(get_local_mouse_position())
	if cellCoords.x < 0 or cellCoords.x >= columns or cellCoords.y < 0 or cellCoords.y >= rows:
		return
	
	if event.is_action_released("reveal"): # LMB
		if not enabled:
			return
		if currentMineCount == 0 && numberOfMines<=rows*columns:
			placeMines(cellCoords)
			boardGenerated.emit()
		elif numberOfMines>rows*columns:
			print("Too many mines!!!!!!!!")
		var cellAtlasCoords = get_cell_atlas_coords(cellCoords)
		if cellAtlasCoords != ATLAS_POSITIONS["CLOSED"]:
			return
		var tile_data = get_cell_tile_data(cellCoords)
		var is_mine = tile_data != null and tile_data.get_custom_data("has_regular_mine")
		if is_mine:
			revealCell(cellCoords, "MINE")
			hitMine(cellCoords)
		else:
			revealCell(cellCoords, "CLEAR")
			checkBoardClear()
			

	elif event.is_action_released("place_flag") && boardGenerated: # RMB
		placeFlag(cellCoords)


 #LMB, places flag
func placeFlag(cellCoords: Vector2i) -> void:
	var atlas = get_cell_atlas_coords(cellCoords)
	var tile_data = get_cell_tile_data(cellCoords)
	var is_mine = tile_data != null and tile_data.get_custom_data("has_regular_mine")
	if is_mine:
		if atlas == ATLAS_POSITIONS["CLOSED"]:
			set_cell(cellCoords, 0, ATLAS_POSITIONS["FLAG"], 1)
			mineCounter.text=str(currentMineCount)
		elif atlas == ATLAS_POSITIONS["FLAG"]:
			set_cell(cellCoords, 0, ATLAS_POSITIONS["CLOSED"], 1)
			
	if not is_mine:
		if atlas == ATLAS_POSITIONS["CLOSED"]:
			set_cell(cellCoords, 0, ATLAS_POSITIONS["FLAG"], 0)
		elif atlas == ATLAS_POSITIONS["FLAG"]:
			set_cell(cellCoords, 0, ATLAS_POSITIONS["CLOSED"], 0)


 #RMB, reveals clicked cell (and adjacent caves)
func revealCell(cellCoords: Vector2i, cellType: String) -> void:
	if cellType == "MINE":
		set_cell(cellCoords, 0, ATLAS_POSITIONS["EXPLODED_MINE"], 0)
		return

	if get_cell_atlas_coords(cellCoords) != ATLAS_POSITIONS["CLOSED"]:
		return

	var neighbors = getSurroundingCells3x3(cellCoords)
	var adjacent_mines := 0

	for pos in neighbors:
		var tile_data := get_cell_tile_data(pos)
		if tile_data != null and tile_data.get_custom_data("has_regular_mine"):
			adjacent_mines += 1

	if adjacent_mines > 0:
		set_cell(cellCoords, 0, ATLAS_NUMBER_POSTIONS.values()[adjacent_mines - 1], 0)
		return

	set_cell(cellCoords, 0, ATLAS_POSITIONS["CLEAR"], 0)

	for pos in neighbors:
		if get_cell_atlas_coords(pos) == ATLAS_POSITIONS["CLOSED"]:
			revealCell(pos, "CLEAR")


#avoidCell and first 2 lines makes sure the user does not click on a mine at first
#places mines randomly across the board (horribly inefficient prolly but it works)
func placeMines(avoidCell):
	var cellsWithMines = [avoidCell]
	for y in range(-1, 2):
		for x in range(-1, 2):
			cellsWithMines.append(Vector2i(avoidCell.x + x, avoidCell.y + y))
	
	while randomCellPos==avoidCell:
		randomCellPos = Vector2i(rng.randi_range(0, rows-1), rng.randi_range(0, columns-1))
	
	while currentMineCount < numberOfMines:
		randomCellPos = Vector2i(rng.randi_range(0, rows-1), rng.randi_range(0, columns-1))
		if not cellsWithMines.has(randomCellPos):
			erase_cell(randomCellPos)
			set_cell(randomCellPos, 0, ATLAS_POSITIONS["CLOSED"],1) #assigns custom data has_regular_mine
			cellsWithMines.append(randomCellPos)
			currentMineCount += 1
			randomCellPos = Vector2i(rng.randi_range(0, rows-1), rng.randi_range(0, columns-1))
		else:
			randomCellPos = Vector2i(rng.randi_range(0, rows-1), rng.randi_range(0, columns-1))
			
			
# indexes surrounding mines
func getSurroundingCells3x3(cellCoords):
	var coords_list = []
	for y in range(-1, 2):
		for x in range(-1, 2):
			if x == 0 and y == 0:
				continue
			var target := Vector2i(cellCoords.x + x, cellCoords.y + y)
			if target.x >= 0 and target.x < columns and target.y >= 0 and target.y < rows:
				coords_list.append(target)
	return coords_list


func mineExplosion(cellCoords,size):
	var boom = EXPLOSION.instantiate()
	boom.scale = Vector2(size,size)
	boom.global_position = to_global(map_to_local(cellCoords))
	get_tree().current_scene.add_child(boom)
	mineExploded.emit()


func gameOverExplosion(cellCoords,size):
	var boom = GAMEOVEREXPLOSION.instantiate()
	boom.scale = Vector2(size,size)
	boom.global_position = to_global(map_to_local(cellCoords))
	get_tree().current_scene.add_child(boom)
	mineExploded.emit()


func checkBoardClear():
	var matching_cells: Array[Vector2i] = get_used_cells_by_id(0, Vector2i(0,3), 0)

	if matching_cells.is_empty():
		print("Board Clear!")
		addTime.emit(40.0)
		resetBoard()
		SetUp()
		currentMineCount=0


func hitMine(cellCoords):
	ExplosionSFX.play()
	health-=20
	healthChanged.emit()
	mineExplosion(cellCoords,0.1)
	currentMineCount-=1
	mineCounter.text=str(currentMineCount)
	
	if health == 0:
		BigExplosionSFX.play()
		gameOverExplosion(cellCoords,15)
		gameOver.emit()
		var hole = HOLE.instantiate()
		hole.scale = Vector2(0.22,0.22)
		hole.global_position = Vector2(191.0,245.0)
		get_tree().current_scene.add_child(hole)
