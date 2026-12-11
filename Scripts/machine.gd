extends RefCounted
class_name Machine

@export var machine_data: MachineStats
var rotation: GlobalEnums.Direction
var origin: Vector2i
var held_item: Item = null

func _init(_machine_data: MachineStats, _origin: Vector2i, _rotation: GlobalEnums.Direction) -> void:
	machine_data = _machine_data
	origin = _origin
	rotation = _rotation
