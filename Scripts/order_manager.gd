extends Node

@export var orders: Array[OrderData]
var order: OrderData

var timer: float
var items: Dictionary[ItemData, int]

func _process(delta: float) -> void:
	if not timer:
		return
	if timer < 0:
		order_timeout()
	timer -= delta

func order_timeout():
	pass

func next_order() -> void:
	if not orders:
		shift_finished()
		return
	order = orders.pop_back()
	timer = order.timer
	items = order.items.duplicate()

func order_completed(_order: OrderData):
	pass

func check_completion():
	for i in items:
		if items[i] > 0:
			return false
	return true

func shift_finished():
	pass

func _on_main_item_delivered(item_data: ItemData) -> void:
	if items.has(item_data):
		items[item_data] -= 1
	if check_completion():
		order_completed(order)
		next_order()
