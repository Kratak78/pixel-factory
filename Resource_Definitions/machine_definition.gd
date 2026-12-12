class_name MachineStats
extends Resource

@export var display_name: String
@export var size: int = 1
@export var outputs: Array[Vector2i]
@export var visual: PackedScene
@export var type: GlobalEnums.MachineType
@export var recipes: Array[RecipeData]
