class_name MachineStats
extends Resource

@export var display_name: String
@export var size: int = 1
@export var outputs: Array[Vector2i]
@export var cost: int = 0
@export var visual: PackedScene
@export_range(1, 2) var scrap_tier: int = 1 # ONLY 1 OR 2 ARE ALLOWED
