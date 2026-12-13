extends Node

@export var orders: Array[OrderData]
var order: OrderData

var score: int = 0
var timer: float
var items: Dictionary[ItemData, int]

@export var completion_messages: Array[Control]

@export var lives: int = 1
@export var timeout_screen: Control
@export var loose_screen: Control
@export var win_screen: Control

@export var timer_label: Label
@export var score_label: Label
@export var order_label: Label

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
	timer_label.text = str(max(ceili(timer), 0)) + "s"

func update_hud() -> void:
	score_label.text = "score: " + str(score)
	var text: String = "Order:\n"
	for item: ItemData in items:
		text += item.display_name + ": " + str(items[item]) + "\n"
	order_label.text = text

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
	next_order()
	update_hud()
	return true


func next_order() -> void:
	if not orders:
		order = null
		shift_finished()
		return
	order = orders.pop_back()
	timer = order.time
	items = order.items.duplicate()
	update_hud()

func order_completed(_order: OrderData):
	if (_order.completion_message_id):
		print(_order.completion_message_id-1)
		completion_messages[_order.completion_message_id-1].show()
		await get_tree().create_timer(5, true, false, false).timeout
		completion_messages[_order.completion_message_id-1].hide()

func check_completion():
	for i in items:
		if items[i] > 0:
			return false
	match timer / order.time:
		var x when x > 0.6:
			score += 3
		var x when x > 0.3:
			score += 2
		var x when x > 0:
			score += 1
	return true

func shift_finished():
	win_screen.show()
	Engine.time_scale = 0.1

func _on_main_item_delivered(item_data: ItemData) -> void:
	if order == null:
		return
	if items.has(item_data) and items[item_data] > 0:
		items[item_data] -= 1
	if check_completion():
		order_completed(order)
		next_order()
	update_hud()


func _on_button_pressed() -> void:
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()
