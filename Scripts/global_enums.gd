class_name GlobalEnums

enum Direction{
	NORTH = 0,
	EAST = 1,
	SOUTH = 2,
	WEST = 3
}

func rotate(vec: Vector2i, dir: Direction) -> Vector2i:
	var new_vec = vec
	for i in dir:
		new_vec = Vector2i(new_vec.y, -new_vec.x)
	return new_vec
