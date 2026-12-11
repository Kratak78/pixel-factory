extends Node2D

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
var logic_belt: Machine

func set_logic_rep(logic: Machine) -> void:
	logic_belt = logic

func update_visual():
	if logic_belt.rotation == GlobalEnums.Direction.NORTH:
		animation.play("straight_up")
	elif logic_belt.rotation == GlobalEnums.Direction.EAST:
		animation.play("straight_right")
	elif logic_belt.rotation == GlobalEnums.Direction.SOUTH:
		animation.play("straight_down")
	elif logic_belt.rotation == GlobalEnums.Direction.WEST:
		animation.play("straight_left")
