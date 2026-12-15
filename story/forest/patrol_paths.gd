extends RefCounted

# Both forest levels use fixed, axis-aligned collision rectangles. A small
# visibility graph around their corners lets the figure cut across open ground.
const CLEARANCE := 9.0
var graph := AStar2D.new()
var walls: Array[Rect2] = []


func build(blocks: Array) -> void:
	graph.clear()
	walls.clear()
	for block: Rect2 in blocks:
		walls.append(block.grow(CLEARANCE))
	for wall in walls:
		var r := wall.grow(1.0)
		for point: Vector2 in [r.position, r.end, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y)]:
			if free_at(point):
				_connect_point(graph.get_point_count(), point)


# Use closed edges just like clear_segment, including the bottom/right edge
# where a stone can land on an exact pixel.
func _inside(wall: Rect2, point: Vector2) -> bool:
	return point.x >= wall.position.x and point.x <= wall.end.x and point.y >= wall.position.y and point.y <= wall.end.y


func free_at(point: Vector2) -> bool:
	for wall in walls:
		if _inside(wall, point):
			return false
	return true


func nearest_free(point: Vector2) -> Vector2:
	if free_at(point):
		return point
	var best := Vector2.INF
	for wall in walls:
		if not _inside(wall, point):
			continue
		for candidate: Vector2 in [Vector2(wall.position.x - 1, point.y), Vector2(wall.end.x + 1, point.y),
				Vector2(point.x, wall.position.y - 1), Vector2(point.x, wall.end.y + 1)]:
			if free_at(candidate) and point.distance_squared_to(candidate) < point.distance_squared_to(best):
				best = candidate
	if best.is_finite():
		return best
	return graph.get_point_position(graph.get_closest_point(point))


# Clip the segment against the x and y extents of each obstacle.
func clear_segment(a: Vector2, b: Vector2) -> bool:
	var d := b - a
	for wall in walls:
		var low := 0.0
		var high := 1.0
		for axis in 2:
			if absf(d[axis]) < 0.0001:
				if a[axis] < wall.position[axis] or a[axis] > wall.end[axis]:
					high = -1
					break
				continue
			var t1 := (wall.position[axis] - a[axis]) / d[axis]
			var t2 := (wall.end[axis] - a[axis]) / d[axis]
			low = maxf(low, minf(t1, t2))
			high = minf(high, maxf(t1, t2))
			if low > high:
				break
		if low <= high:
			return false
	return true


func _connect_point(id: int, point: Vector2) -> void:
	graph.add_point(id, point)
	for other in id:
		if clear_segment(point, graph.get_point_position(other)):
			graph.connect_points(id, other)


func path_to(origin: Vector2, destination: Vector2) -> PackedVector2Array:
	var goal := nearest_free(destination)
	if clear_segment(origin, goal):
		return PackedVector2Array([goal])
	var start := graph.get_point_count()
	_connect_point(start, origin)
	_connect_point(start + 1, goal)
	var path := graph.get_point_path(start, start + 1)
	graph.remove_point(start + 1)
	graph.remove_point(start)
	return path.slice(1)
