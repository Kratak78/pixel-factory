class_name GlobalEnums

enum MachineType{
	BELT,
	PRESS,
	EXTRUDER,
	SHAPER,
	SPLITTER,
	SMELTER,
	ASSEMBLER,
	OUTPUT_WINDOW,
	INPUT_WINDOW,
	INPUT_TUNNEL,
	OUTPUT_TUNNEL,
}

enum Direction{
	NORTH = 0,
	EAST = 1,
	SOUTH = 2,
	WEST = 3
}

static var direction: Dictionary[Direction, String] = {
	Direction.NORTH : "up",
	Direction.EAST : "right",
	Direction.SOUTH : "down",
	Direction.WEST : "left"
}

static var vec_direction: Dictionary[Vector2i, String] = {
	Vector2i.UP: "up",
	Vector2i.RIGHT: "right",
	Vector2i.DOWN: "down",
	Vector2i.LEFT: "left"
}

static func rotate(vec: Vector2i, dir: Direction) -> Vector2i:
	var new_vec = vec
	for i in dir:
		new_vec = Vector2i(-new_vec.y, new_vec.x)
	return new_vec

static func direction_to_vec(dir: Direction) -> Vector2i:
	return rotate(Vector2i.UP, dir)
