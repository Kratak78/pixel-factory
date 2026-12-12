extends Node2D

@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
var direction: GlobalEnums.Direction
var is_ready: bool = false

@onready var sound: AudioStreamPlayer2D = get_node_or_null("AudioStreamPlayer2D")

func play_sound():
	if sound == null:
		return
	if not sound.playing:
		sound.play()

func stop_sound():
	if sound == null:
		return
	sound.stop()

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
