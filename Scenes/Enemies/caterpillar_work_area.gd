extends Node2D
class_name AttackArea_caterpillar



func get_world_rect() -> Rect2:
	var cs2 : CollisionShape2D =  $CollisionShape2D
	var shape = cs2.shape
	if not (shape is RectangleShape2D):
		return Rect2(global_position, Vector2.ZERO)

	var size = shape.size
	var hx = size.x * 0.5
	var hy = size.y * 0.5

	var local_corners := [
		Vector2(-hx, -hy),
		Vector2(hx, -hy),
		Vector2(hx, hy),
		Vector2(-hx, hy),
	]

	var xf := cs2.global_transform
	var p0 = xf * local_corners[0]
	var min_v = p0
	var max_v = p0

	for i in range(1, local_corners.size()):
		var p = xf * local_corners[i]
		min_v.x = min(min_v.x, p.x)
		min_v.y = min(min_v.y, p.y)
		max_v.x = max(max_v.x, p.x)
		max_v.y = max(max_v.y, p.y)

	return Rect2(min_v, max_v - min_v)
