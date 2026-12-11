extends Node2D

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
var direction: GlobalEnums.Direction
var is_ready: bool = false

func set_logic_rep(_direction: GlobalEnums.Direction) -> void:
	direction = _direction

func _ready() -> void:
	is_ready = true

# _other_belts UNUSED - FOR COMPATIBILITY WITH BELT UPDATES
func update_visual(_other_belts: Array[Vector2i]) -> void:
	if !is_ready:
		return
	animation.play(GlobalEnums.direction[direction])
	assert(GlobalEnums.direction[direction])
