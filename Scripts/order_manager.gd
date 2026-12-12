extends Node

@export var orders: Array[OrderData]
var order: OrderData

var score: int = 0
var timer: float
var items: Dictionary[ItemData, int]

@export var lives: int = 1
@export var timeout_screen: Control
@export var loose_screen: Control

func _ready() -> void:
	orders.reverse()
	next_order()

func _process(delta: float) -> void:
	if order == null:
		return
	if not timer:
		return
	if timer < 0:
		order = null
		order_timeout()
	timer -= delta

func order_timeout() -> bool:
	Engine.time_scale = .1
	lives -= 1
	if lives > 0:
		timeout_screen.show()
		await get_tree().create_timer(2, true, false, true).timeout
		timeout_screen.hide()
	else:
		loose_screen.show()
		return false
	Engine.time_scale = 1.0
	return true


func next_order() -> void:
	if not orders:
		shift_finished()
		return
	order = orders.pop_back()
	timer = order.time
	items = order.items.duplicate()

func order_completed(_order: OrderData):
	pass

func check_completion():
	for i in items:
		if items[i] > 0:
			return false
	match timer / order.time:
		var x when x > 0.9:
			score += 1
		var x when x > 0.8:
			score += 2
		var x when x > 0.7:
			score += 3
	return true

func shift_finished():
	pass

func _on_main_item_delivered(item_data: ItemData) -> void:
	if order == null:
		return
	if items.has(item_data):
		items[item_data] -= 1
	if check_completion():
		order_completed(order)
		next_order()
