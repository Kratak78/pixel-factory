extends Node2D

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
var direction: GlobalEnums.Direction
var is_ready: bool = false

func set_logic_rep(_direction: GlobalEnums.Direction) -> void:
	direction = _direction

func _ready() -> void:
	is_ready = true

func update_visual(other_belts: Array[Vector2i]) -> void:
	if !is_ready:
		return
	if direction == GlobalEnums.Direction.NORTH:
		animation.play("straight_up")
	elif direction == GlobalEnums.Direction.EAST:
		animation.play("straight_right")
	elif direction == GlobalEnums.Direction.SOUTH:
		animation.play("straight_down")
	elif direction == GlobalEnums.Direction.WEST:
		animation.play("straight_left")
