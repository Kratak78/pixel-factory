class_name Item
extends Node2D

@export var data: ItemData
@onready var sprite: Sprite2D = $Sprite2D


var progress: float = 0.0

func _ready() -> void:
	if data != null:
		apply_data()


func setup(item_data: ItemData) -> void:
	data = item_data
	if is_node_ready():
		apply_data()

func apply_data() -> void:
	if data == null:
		return
	sprite.texture = data.texture
	sprite.modulate = data.tint

func move_to(from: Vector2, to: Vector2, speed: float) -> void:
	return
