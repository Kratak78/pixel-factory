class_name Item
extends Node2D

@export var data: ItemData
@onready var sprite: Sprite2D = $Sprite2D

var target_pos: Vector2
var move_speed: float
var is_moving: bool = false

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

func _process(delta: float) -> void:
	if is_moving == true:
		position = position.move_toward(target_pos, move_speed * delta)
	if position == target_pos:
		is_moving = false

func move_to(from: Vector2, to: Vector2, speed: float) -> void:
	target_pos = to
	position = from
	move_speed = speed
	is_moving = true
