extends Node2D

@export var cell_size: int = 32
@export var WIDTH: int = 20
@export var HEIGHT: int = 16

@onready var buildings_parent: Node2D = $Buildings
@onready var ghost: ColorRect = $GhostPreview

var machines: Dictionary[int, Machine] = {}
var cells := PackedInt32Array()
var next_id: int = 2 # DO NOT USE WITHOUT INCREMENTING!!!
# 0 for EMPTY
# 1 for SCRAP

var selected_machine: MachineStats
var placement_rotation: GlobalEnums.Direction

func _ready() -> void:
	cells.resize(WIDTH*HEIGHT)

func create_machine(origin: Vector2i, machine: MachineStats) -> void:
	if cells[origin.y * WIDTH + origin.x] != 0:
		return
	machines[next_id] = Machine.new(machine, origin, placement_rotation)
	place_machine(next_id)
	next_id += 1

func place_machine(id: int) -> void:
	var machine: Machine = machines[id]
	cells[machine.origin.y * WIDTH + machine.origin.x] = id
 
func cell_to_center(cell: Vector2i) -> Vector2:
	var center_x = (cell.x) * cell_size
	var center_y = (cell.y) * cell_size
	return Vector2(center_x, center_y)

func _process(delta: float) -> void:
	var cell: Vector2i = world_to_cell(get_global_mouse_position())
	ghost.set_position(cell_to_center(cell))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rotate_machine"):
		placement_rotation = (placement_rotation + 1) % 4

	if event is InputEventMouseButton and event.is_pressed():
		var cell: Vector2i = world_to_cell(get_global_mouse_position())
		if event.button_index == MOUSE_BUTTON_LEFT && selected_machine:
			create_machine(cell, selected_machine)
		if event.button_index == MOUSE_BUTTON_RIGHT:
			selected_machine = wipe_machine(cell)

func world_to_cell(world_pos: Vector2) -> Vector2i:
	var x = floori(world_pos.x / cell_size)
	var y = floori(world_pos.y / cell_size)
	return Vector2i(x, y)

func wipe_machine(cell: Vector2i) -> MachineStats:
	var id: int = cells[cell.y * WIDTH + cell.x]
	if id == 0:
		return
	cells[cell.y * WIDTH + cell.x] = 0
	var machine: MachineStats = machines[id].machine_data
	machines.erase(id)
	return machine

func destroy_machine(cell: Vector2i) -> MachineStats:
	var id: int = cells[cell.y * WIDTH + cell.x]
	if id == 0:
		return
	cells[cell.y * WIDTH + cell.x] = 1
	var machine: MachineStats = machines[id].machine_data
	machines.erase(id)
	return machine
