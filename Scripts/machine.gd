extends RefCounted
class_name Machine

@export var machine_data: MachineStats
var rotation: GlobalEnums.Direction
var origin: Vector2i
var held_item: Item = null
var input_buffer: Dictionary[ItemData, int] = {}
@export var active_recipe: RecipeData = null
var craft_timer: float = 0.0
var output_queue: Array[ItemData] = []
var split_index: int = 0
var merge_wait: int = 0
@export var is_locked: bool = false
@export var spawn_data: ItemData = null
@export var spawn_interval: float = 1.0
var spawn_timer: float = 0.0
var is_junction: bool = false
var jump: int = 0

func _init(_machine_data: MachineStats, _origin: Vector2i, _rotation: GlobalEnums.Direction) -> void:
	machine_data = _machine_data
	origin = _origin
	rotation = _rotation

func update_jump(_j: int):
	jump = _j

func try_accept_item(item_data: ItemData) -> bool:
	for recipe: RecipeData in machine_data.recipes:
		if recipe.inputs.has(item_data):
			input_buffer[item_data] = input_buffer.get(item_data, 0) + 1
			return true
	return false

func can_craft(recipe: RecipeData) -> bool:
	for item: ItemData in recipe.inputs:
		if input_buffer.get(item, 0) < recipe.inputs[item]:
			return false
	return true

func tick_crafting(delta: float) -> void:
	if active_recipe == null:
		for recipe: RecipeData in machine_data.recipes:
			if can_craft(recipe):
				for input: ItemData in recipe.inputs:
					input_buffer[input] -= recipe.inputs[input]
				active_recipe = recipe
				craft_timer = recipe.craft_time
				break
	if active_recipe != null:
		craft_timer -= delta
		if craft_timer <= 0.0:
			for out_item: ItemData in active_recipe.outputs:
				for i in range(active_recipe.outputs[out_item]):
					output_queue.append(out_item)
			active_recipe = null

func can_accept_from(push_dir: GlobalEnums.Direction) -> bool:
	if machine_data.type == GlobalEnums.MachineType.BELT:
		if not is_junction:
			return true
		return split_index == push_dir
	elif machine_data.type == GlobalEnums.MachineType.OUTPUT_WINDOW:
		return false
	return rotation == push_dir
