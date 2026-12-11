extends Node2D

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
var direction: GlobalEnums.Direction
var is_ready: bool = false

func set_logic_rep(_direction: GlobalEnums.Direction) -> void:
	direction = _direction

func _ready() -> void:
	is_ready = true

func update_visual(_other_belts: Array[Vector2i]) -> void:
	if !is_ready:
		return
	var other_belts: Array[Vector2i] = _other_belts.duplicate()
	var to_remove: Array[int] = []
	for i in range(other_belts.size()):
		if other_belts[i] == GlobalEnums.direction_to_vec(direction):
			to_remove.append(i)
	for i in to_remove:
		other_belts.remove_at(i)

	var shape: String = "straight"
	var dir: String = GlobalEnums.direction[direction]
	var from: String = ""
	
	if len(other_belts) == 0:
		animation.play(shape + "_" + dir)
	if len(other_belts) == 1:
		if GlobalEnums.direction_to_vec(direction) + other_belts[0] == Vector2i.ZERO:
			animation.play(shape + "_" + dir)
		else:
			shape = "L"
			from = GlobalEnums.vec_direction[other_belts[0]]
			animation.play(shape + "_" + dir + "_" + from)
