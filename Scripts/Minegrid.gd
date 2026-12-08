extends TileMapLayer

class_name Minegrid

signal flag_change(number_of_flags)
signal game_lost
signal game_won

const CELLS = {
	"WRONG": Vector2i(0,0),
	"QUESTION": Vector2i(1,0),
	"CLEAR": Vector2i(2,0),
	"8": Vector2i(3,0),
	"7": Vector2i(4,0),
	"6": Vector2i(0,1),
	"5": Vector2i(1,1),
	"4": Vector2i(2,1),
	"3": Vector2i(3,1),
	"2": Vector2i(4,1),
	"1": Vector2i(0,2),
	"MINE": Vector2i(1,2),
	"HOVER": Vector2i(2,2),
	"DEFAULT": Vector2i(3,2),
	"FLAG": Vector2i(4,2),
	"WOW": Vector2i(0,3),
	"HAPPY": Vector2i(1,3),
	"DEAD": Vector2i(2,3),
	"COOL": Vector2i(3,3),
	"MINE_RED": Vector2i(4,3),
}

@export var columns = 8
@export var rows = 8
@export var no_of_mines = 5

var cells_with_mines = []
var cells_checked_recursively = []
var is_game_finished = false

func _ready():
	clear()
	
	for i in rows:
		for j in columns:
			@warning_ignore("integer_division")
			var cell_coord = Vector2(i-rows/2,j-columns/2)
			set_tile_cell(cell_coord,"DEFAULT")
			
	place_mines()

func _input(event: InputEvent):
	if !(event is InputEventMouseButton) || !event.pressed:
		return
	var clicked_cell_coord=local_to_map(get_local_mouse_position())
	
	if event.button_index == 1:
		on_cell_clicked(clicked_cell_coord)
	elif event.button_index == 2:
		#placeflag
		return

func place_mines():
	for i in no_of_mines:
		var cell_coordinates = Vector2(randi_range(-rows/2,rows/2-1),randi_range(-columns/2,rows/2-1))
		
		while cells_with_mines.has(cell_coordinates):
			cell_coordinates = Vector2(randi_range(-rows/2,rows/2-1),randi_range(-columns/2,rows/2-1))
			
		cells_with_mines.append(cell_coordinates)
		
	for cell in cells_with_mines:
		erase_cell(cell)
		set_cell(cell,0,CELLS.DEFAULT, 1)

func set_tile_cell(cell_coord:Vector2,cell_type):
	set_cell(cell_coord,0,CELLS[cell_type])
func Get_surrounding_cells(cell: Vector2i) -> Array:
	var surrounding_cells = []

	for x in range(-1, 2):
		for y in range(-1, 2):

			# Don't include the current cell
			if x == 0 and y == 0:
				continue

			var neighbor = cell + Vector2i(x, y)

			# Check if the neighbor is inside the board
			if neighbor.x >= 0 and neighbor.x < columns and neighbor.y >= 0 and neighbor.y < rows:
				surrounding_cells.append(neighbor)

	return surrounding_cells
func on_cell_clicked(cell_coord:Vector2i):
	if cells_with_mines.any(func(cell):return cell.x == cell_coord.x && cell.y == cell_coord.y):
		lose(cell_coord)
		return
	cells_checked_recursively.append(cell_coord)
	handle_cells(cell_coord, true)

func handle_cells(cell_coord: Vector2i, should_stop_after_mine: bool = false): #handles the situation where a tile with no mine is clicked
	var tile_data = get_cell_tile_data(cell_coord)
		
	if tile_data == null:
		return
		
	var cell_has_mine = tile_data.get_custom_data("has_mine")
	
	if cell_has_mine && should_stop_after_mine:
		return
		
	var mine_count = get_surrounding_cells_mine_count(cell_coord)
	
	if mine_count == 0:
		set_tile_cell(cell_coord,"CLEAR")
		var surrounding_cells = get_surrounding_cells(cell_coord)
		for cell in surrounding_cells:
			handle_surrounding_cells(cell)
	else:
		set_tile_cell(cell_coord, "%d" % mine_count)

func handle_surrounding_cells(cell_coord:Vector2i):
	if cells_checked_recursively.has(cell_coord):
		return
		
	cells_checked_recursively.append(cell_coord)
	handle_cells(cell_coord)

func get_surrounding_cells_mine_count(cell_coord:Vector2i): #self-explainitory
	var mine_count = 0
	var surrounding_cells = get_surrounding_cells(cell_coord)
	
	for cell in surrounding_cells:
		var tile_data = get_cell_tile_data(cell)
		if tile_data and tile_data.get_custom_data("has_mine"):
			mine_count+=1
			
	return mine_count

func lose(cell_coord:Vector2i):
	game_lost.emit()
	is_game_finished = true
	
	#for cell in cells_with_mines:
		#set_tile_cell(cell,"MINE") this reveals all mines
		
	set_tile_cell(cell_coord, "MINE")
	
