extends Node2D

@export var cell_size: int = 64
@export var block_scene: PackedScene

@onready var buildings_parent: Node2D = $Buildings
@onready var ghost: ColorRect = $GhostPreview

var occupied_cells: Dictionary = {}

func place_block(cell: Vector2i) -> void:
	if occupied_cells.has(cell) or block_scene == null:
		return
	var block: Node2D = block_scene.instantiate()
	block.global_position = cell_to_center(cell)
	buildings_parent.add_child(block)
	occupied_cells[cell] = block

func cell_to_center(cell: Vector2i) -> Vector2:
	var center_x = (cell.x + 0.5) * cell_size
	var center_y = (cell.y + 0.5) * cell_size
	return Vector2(center_x, center_y)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		var cell: Vector2i = world_to_cell(get_global_mouse_position())
		if event.button_index == MOUSE_BUTTON_LEFT:
			
			place_block(cell)
		if event.button_index == MOUSE_BUTTON_RIGHT:
			remove_block(cell)
			
func world_to_cell(world_pos: Vector2) -> Vector2i:
	var x = floori(world_pos.x / cell_size)
	var y = floori(world_pos.y / cell_size)
	return Vector2i(x, y)

func remove_block(cell: Vector2i) -> void:
	if not occupied_cells.has(cell): 
		return
	var block: Node2D = occupied_cells[cell]
	block.queue_free()
	occupied_cells.erase(cell)
