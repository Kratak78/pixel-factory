extends Node2D

@export var cell_size: int = 32
@export var WIDTH: int = 20
@export var HEIGHT: int = 16

@export var Item_scene: PackedScene
@export var belt_speed: float = 32.0 #1 tile/sec

@export var machine_selection: Dictionary[GlobalEnums.MachineType, MachineStats]

@export var handbook: Control
@export var handbook_pages: Array[Control]
var handbook_pos: int = 0
var handbook_open: bool = false

@export var esc_menu: Control
@export var esc_message: Control

@export var copper_ore: ItemData
@export var iron_ore: ItemData
@export var gold_ore: ItemData
@export var scrap_pile: PackedScene
@export var scrap_clicks: int = 15
var scrap_hp: Dictionary[Vector2i, int] = {}
var scrap: Dictionary[Vector2i, Node2D] = {}

signal item_delivered(item_data: ItemData)
var spawners_active: bool = true
@export var input_window_stats: MachineStats
@export var output_window_stats: MachineStats

@onready var buildings_parent: Node2D = $Buildings
@onready var ghost: ColorRect = $GhostPreview
@onready var items_parent: Node2D = $Items

@onready var machine_menu: HBoxContainer = $UI/MachineMenu

var cursor_pos: Vector2i

var machines: Dictionary[int, Machine] = {}
var machine_visuals: Dictionary[int, Node2D] = {}
var cells := PackedInt32Array()
var next_id: int = 2 # DO NOT USE WITHOUT INCREMENTING!!!
# 0 for EMPTY
# 1 for SCRAP

var last_input_tunnel: int

@export var selected_machine: MachineStats:
	set(value):
		if selected_machine == value:
			return
		selected_machine = value
		if is_node_ready():
			ghost_visual_update()
var ghost_visual: Node2D
var placement_rotation: GlobalEnums.Direction

func next_page() -> void:
	handbook_pages[handbook_pos].hide()
	handbook_pos = (handbook_pos +1) % handbook_pages.size()
	handbook_pages[handbook_pos].show()

func open_handbook():
	handbook.show()
	handbook_open = true
	handbook_pos = 0
	handbook_pages[handbook_pos].show()
	Engine.time_scale = 0.0000001

func close_handbook():
	handbook.hide()
	handbook_open = false
	handbook_pages[handbook_pos].hide()
	Engine.time_scale = 1

func _ready() -> void:
	cells.resize(WIDTH*HEIGHT)
	ghost.size = Vector2(cell_size, cell_size)
	ghost_visual_update()
	
	create_window(Vector2i(0, 4), output_window_stats, GlobalEnums.Direction.EAST, copper_ore)
	create_window(Vector2i(0, 7), output_window_stats, GlobalEnums.Direction.EAST, gold_ore)
	create_window(Vector2i(0, 10), output_window_stats, GlobalEnums.Direction.EAST, iron_ore)
	create_window(Vector2i(WIDTH - 1, 4), input_window_stats, GlobalEnums.Direction.EAST)
	create_window(Vector2i(WIDTH - 1, 7), input_window_stats, GlobalEnums.Direction.EAST)
	create_window(Vector2i(WIDTH - 1, 10), input_window_stats, GlobalEnums.Direction.EAST)
	
	for value in machine_selection.values():
		var button := Button.new()
		button.text = value.display_name
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(machine_selector.bind(value))
		machine_menu.add_child(button)
	if esc_message:
		await get_tree().create_timer(6.0).timeout
		if is_instance_valid(esc_message):
			esc_message.hide()

func machine_selector(machine: MachineStats) -> void:
	selected_machine = machine

func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < WIDTH and cell.y >= 0 and cell.y < HEIGHT

func create_machine(origin: Vector2i, machine: MachineStats) -> void:
	if not is_in_bounds(origin):
		return
	if cells[origin.y * WIDTH + origin.x] != 0:
		return
	machines[next_id] = Machine.new(machine, origin, placement_rotation)
	place_machine(next_id)
	next_id += 1
	if machine.type == GlobalEnums.MachineType.INPUT_TUNNEL:
		last_input_tunnel = next_id-1
		selected_machine = machine_selection[GlobalEnums.MachineType.OUTPUT_TUNNEL]
	elif machine.type == GlobalEnums.MachineType.OUTPUT_TUNNEL:
		if not machines.has(last_input_tunnel):
			return
		machines[last_input_tunnel].update_jump(roundi((origin - machines[last_input_tunnel].origin).length()))
		last_input_tunnel = 0
		selected_machine = machine_selection[GlobalEnums.MachineType.INPUT_TUNNEL]

func create_window(origin: Vector2i, machine: MachineStats, dir: GlobalEnums.Direction, spawn_data: ItemData = null):
	if not is_in_bounds(origin) or machine == null:
		return
	if cells[origin.y * WIDTH + origin.x] != 0:
		return
	var window := Machine.new(machine, origin, dir)
	window.is_locked = true
	window.spawn_data = spawn_data
	machines[next_id] = window
	place_machine(next_id)
	next_id += 1

func update_neighbors(origin: Vector2i) -> void:
	var dirs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	
	for dir in dirs:
		if not is_in_bounds(origin + dir):
			continue
		var g : int = cells[vec_to_linear(origin + dir)]
		if g < 2:
			continue
		var visual_scene: Node2D = machine_visuals[g]
		var incoming = incoming_belts(origin + dir)
		machines[g].is_junction = incoming.size() > 1
		if visual_scene.has_method("update_visual"):
			visual_scene.update_visual(incoming)

func place_machine(id: int) -> void:
	var machine: Machine = machines[id]
	var visual: PackedScene = machine.machine_data.visual
	cells[machine.origin.y * WIDTH + machine.origin.x] = id
	if visual == null:
		return
	var visual_scene: Node2D = visual.instantiate()
	buildings_parent.add_child(visual_scene)
	visual_scene.position = cell_to_center(machine.origin)
	machine_visuals[id] = visual_scene
	if visual_scene.has_method("set_logic_rep"):
		visual_scene.set_logic_rep(machine.rotation)
	var incoming = incoming_belts(machine.origin)
	machine.is_junction = incoming.size() > 1
	if visual_scene.has_method("update_visual"):
		visual_scene.update_visual(incoming)
	update_neighbors(machine.origin)

func cell_to_center(cell: Vector2i) -> Vector2:
	var center_x = (cell.x * cell_size) + cell_size / 2.0
	var center_y = (cell.y * cell_size) + cell_size / 2.0
	return Vector2(center_x, center_y)

func _process(delta: float) -> void:
	var new_pos = world_to_cell(get_global_mouse_position())
	if new_pos != cursor_pos:
		cursor_pos = new_pos
		ghost.set_position(cell_to_center(cursor_pos) - ghost.size / 2.0)
		ghost_visual_update()
	ghost.visible = is_in_bounds(cursor_pos)
	update_items(delta)

func collect_scrap(cell: Vector2i):
	scrap_hp[cell] -= 1
	if scrap_hp[cell] < 1:
		scrap_hp.erase(cell)
		scrap[cell].queue_free()
		scrap.erase(cell)
		cells[vec_to_linear(cell)] = 0

func vec_to_linear(vec: Vector2i):
	return vec.y * WIDTH + vec.x

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rotate_machine"):
		placement_rotation = (placement_rotation + 1) % 4 as GlobalEnums.Direction
		ghost_visual_update()
	if event.is_action_pressed("esc_menu"):
		if handbook_open:
			close_handbook()
		if esc_message:
			esc_message.hide()
		if esc_menu:
			esc_menu.visible = not esc_menu.visible
	if handbook_open and event.is_action_pressed("right_arrow"):
		next_page()
	if event.is_action_pressed("quick_belt"):
		selected_machine = machine_selection[GlobalEnums.MachineType.BELT]
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MOUSE_BUTTON_LEFT && selected_machine:
			if is_in_bounds(cursor_pos):
				create_machine(cursor_pos, selected_machine)
		elif event.button_index == MOUSE_BUTTON_LEFT && not selected_machine && is_in_bounds(cursor_pos):
			if cells[vec_to_linear(cursor_pos)] == 1:
				collect_scrap(cursor_pos)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			selected_machine = wipe_machine(cursor_pos)

func world_to_cell(world_pos: Vector2) -> Vector2i:
	var x = floori(world_pos.x / cell_size)
	var y = floori(world_pos.y / cell_size)
	return Vector2i(x, y)

func wipe_machine(cell: Vector2i) -> MachineStats:
	if not is_in_bounds(cell):
		return null
	var id: int = cells[cell.y * WIDTH + cell.x]
	if id < 2:
		return
	if machines[id].is_locked:
		return
	cells[cell.y * WIDTH + cell.x] = 0
	var machine: MachineStats = machines[id].machine_data
	if machines[id].held_item != null:
		machines[id].held_item.queue_free()
	machines.erase(id)
	if machine_visuals.has(id):
		machine_visuals[id].queue_free()
		machine_visuals.erase(id)
	update_neighbors(cell)
	return machine

func destroy_machine(cell: Vector2i) -> MachineStats:
	if not is_in_bounds(cell):
		return null
	var id: int = cells[cell.y * WIDTH + cell.x]
	if id < 2:
		return
	if machines[id].is_locked:
		return
	cells[cell.y * WIDTH + cell.x] = 1
	if scrap_pile != null:
		scrap_hp[cell] = scrap_clicks
		var scrap_visual: Node2D = scrap_pile.instantiate()
		buildings_parent.add_child(scrap_visual)
		scrap_visual.position = cell_to_center(cell)
		scrap[cell] = scrap_visual
	var machine: MachineStats = machines[id].machine_data
	if machines[id].held_item != null:
		machines[id].held_item.queue_free()
	machines.erase(id)
	if machine_visuals.has(id):
		machine_visuals[id].queue_free()
		machine_visuals.erase(id)
	update_neighbors(cell)
	return machine

func incoming_belts(pos: Vector2i) -> Array[Vector2i]:
	var in_belts: Array[Vector2i] = []
	
	var dirs: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	for dir in dirs:
		if not is_in_bounds(pos + dir):
			continue
		if cells[(pos.y + dir.y) * WIDTH + (pos.x + dir.x)] < 2:
			continue
		var neighbor: Machine = machines[cells[vec_to_linear(pos + dir)]]
		if neighbor.machine_data.type == GlobalEnums.MachineType.INPUT_WINDOW or neighbor.machine_data.type == GlobalEnums.MachineType.INPUT_TUNNEL:
			continue
		elif neighbor.machine_data.type == GlobalEnums.MachineType.SPLITTER:
			if GlobalEnums.direction_to_vec(neighbor.rotation) != dir:
				in_belts.append(dir)
		else:
			if GlobalEnums.direction_to_vec(neighbor.rotation) + dir == Vector2i.ZERO:
				in_belts.append(dir) 
	return in_belts

func ghost_visual_update() -> void:
	if ghost_visual != null:
		ghost_visual.queue_free()
		ghost_visual = null
	if selected_machine != null and selected_machine.visual != null:
		ghost_visual = selected_machine.visual.instantiate()
		ghost.add_child(ghost_visual)
		ghost_visual.modulate = Color(1, 1, 1, 0.5)
		ghost_visual.position = ghost.size / 2.0
		if ghost_visual.has_method("set_logic_rep"):
			ghost_visual.set_logic_rep(placement_rotation)
		if ghost_visual.has_method("update_visual"):
			ghost_visual.update_visual(incoming_belts(cursor_pos))

func spawn_item(cell: Vector2i, item_data: ItemData) -> void:
	if not is_in_bounds(cell) or Item_scene == null or item_data == null:
		return
	var id = cells[vec_to_linear(cell)]
	if id < 2:
		return
	var machine = machines[id]
	if machine.held_item != null:
		return
	var item: Item = Item_scene.instantiate()
	item.setup(item_data)
	item.position = cell_to_center(cell)
	items_parent.add_child(item)
	machine.held_item = item

func update_items(delta: float) -> void:
	for id: int in machines.keys():
		if not machines.has(id):
			continue
		var machine: Machine = machines[id]
		match machine.machine_data.type:
			GlobalEnums.MachineType.BELT:
				step_belt(machine)
			GlobalEnums.MachineType.PRESS, GlobalEnums.MachineType.EXTRUDER, GlobalEnums.MachineType.SHAPER, GlobalEnums.MachineType.SMELTER, GlobalEnums.MachineType.ASSEMBLER:
				step_machine(machine, delta)
			GlobalEnums.MachineType.SPLITTER:
				step_splitter(machine)
			GlobalEnums.MachineType.INPUT_WINDOW:
				step_input_window(machine)
			GlobalEnums.MachineType.OUTPUT_WINDOW:
				step_output_window(machine, delta)
			GlobalEnums.MachineType.INPUT_TUNNEL:
				step_tunnel(machine)
			GlobalEnums.MachineType.OUTPUT_TUNNEL:
				step_tunnel(machine, false)

func step_tunnel(machine, input:bool = true) -> void:
	if machine.held_item == null or machine.held_item.is_moving:
		return
	if input and machine.jump <= 0:
		return
	var next_cell = machine.origin + GlobalEnums.direction_to_vec(machine.rotation) * (machine.jump if input else 1)
	if not is_in_bounds(next_cell):
		return
	var next_cell_id = cells[vec_to_linear(next_cell)]
	if next_cell_id < 2:
		return
	var next_machine = machines[next_cell_id]
	if input and next_machine.machine_data.type != GlobalEnums.MachineType.OUTPUT_TUNNEL:
		return
	if not next_machine.can_accept_from(machine.rotation):
			return
	if next_machine.held_item != null:
		return
	var item: Item = machine.held_item
	hand_off(next_machine, item)
	machine.held_item = null
	item.position = cell_to_center(next_cell)
	#item.move_to(cell_to_center(machine.origin), cell_to_center(next_cell), belt_speed)

func step_belt(machine) -> void:
	if machine.held_item == null:
		machine.merge_wait += 1
		if machine.merge_wait >= 2:
			machine.split_index = (machine.split_index + 1) % 4
			machine.merge_wait = 0
		return
	if machine.held_item.is_moving:
		return
	var next_cell = machine.origin + GlobalEnums.direction_to_vec(machine.rotation)
	if not is_in_bounds(next_cell):
		return
	var next_cell_id = cells[vec_to_linear(next_cell)]
	if next_cell_id < 2:
		return
	var next_machine = machines[next_cell_id]
	if not next_machine.can_accept_from(machine.rotation):
			return
	if next_machine.held_item != null:
		return
	var item: Item = machine.held_item
	hand_off(next_machine, item)
	machine.held_item = null
	item.move_to(cell_to_center(machine.origin), cell_to_center(next_cell), belt_speed)

func step_machine(machine, delta) -> void:
	if machine.held_item != null and not machine.held_item.is_moving:
		var item_data: ItemData = machine.held_item.data
		machine.held_item.queue_free()
		machine.held_item = null
		if not machine.try_accept_item(item_data):
			destroy_machine(machine.origin)
			return
	machine.tick_crafting(delta)
	var visual = machine_visuals[cells[vec_to_linear(machine.origin)]]
	if machine.active_recipe != null:
		visual.play_sound()
	else:
		visual.stop_sound()
	if machine.output_queue.size() > 0:
		var next_cell = machine.origin + GlobalEnums.direction_to_vec(machine.rotation)
		if not is_in_bounds(next_cell):
			return
		var next_cell_id = cells[vec_to_linear(next_cell)]
		if next_cell_id < 2:
			return
		var next_machine = machines[next_cell_id]
		if not next_machine.can_accept_from(machine.rotation):
			return
		if next_machine.held_item != null:
			return
		var out_data: ItemData = machine.output_queue.pop_front()
		var item: Item = Item_scene.instantiate()
		item.setup(out_data)
		items_parent.add_child(item)
		hand_off(next_machine, item)
		item.move_to(cell_to_center(machine.origin), cell_to_center(next_cell), belt_speed)

func step_splitter(machine) -> void:
	if machine.held_item == null or machine.held_item.is_moving:
		return
	var out_dir
	match machine.split_index:
		0:
			out_dir = (machine.rotation + 3) % 4
			machine.split_index = (machine.split_index + 1) % 3
		1:
			out_dir = machine.rotation
			machine.split_index = (machine.split_index + 1) % 3
		2:
			out_dir = (machine.rotation + 1) % 4
			machine.split_index = (machine.split_index + 1) % 3
	var next_cell = machine.origin + GlobalEnums.direction_to_vec(out_dir)
	if not is_in_bounds(next_cell):
		return
	var next_cell_id = cells[vec_to_linear(next_cell)]
	if next_cell_id < 2:
		return
	var next_machine = machines[next_cell_id]
	if not next_machine.can_accept_from(out_dir):
			return
	if next_machine.held_item != null:
		return
	var item: Item = machine.held_item
	hand_off(next_machine, item)
	machine.held_item = null
	item.move_to(cell_to_center(machine.origin), cell_to_center(next_cell), belt_speed)

func step_input_window(machine) -> void:
	if machine.held_item != null and not machine.held_item.is_moving:
		var data = machine.held_item.data
		machine.held_item.queue_free()
		machine.held_item = null
		item_delivered.emit(data)
		print("delivered: ", data.display_name)

func step_output_window(machine, delta) -> void:
	if not spawners_active or machine.spawn_data == null:
		return
	machine.spawn_timer -= delta
	if machine.spawn_timer <= 0:
		var next_cell = machine.origin + GlobalEnums.direction_to_vec(machine.rotation)
		if not is_in_bounds(next_cell):
			return
		var next_cell_id = cells[vec_to_linear(next_cell)]
		if next_cell_id < 2:
			return
		var next_machine = machines[next_cell_id]
		if not next_machine.can_accept_from(machine.rotation):
			return
		if next_machine.held_item != null:
			return
		var item: Item = Item_scene.instantiate()
		item.setup(machine.spawn_data)
		items_parent.add_child(item)
		hand_off(next_machine, item)
		item.move_to(cell_to_center(machine.origin), cell_to_center(next_cell), belt_speed)
		machine.spawn_timer = machine.spawn_interval

func hand_off(next_machine: Machine, item: Item):
	next_machine.held_item = item
	if next_machine.machine_data.type == GlobalEnums.MachineType.BELT:
			next_machine.split_index = (next_machine.split_index + 1) % 4
			next_machine.merge_wait = 0


func _on_button_pressed() -> void: # open handbook
	handbook_open = true
	open_handbook()
