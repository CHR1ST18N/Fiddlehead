extends Area2D
class_name AttackArea

@onready var cs: CollisionShape2D = $CollisionShape2D

var rhinos := {}    # Rhino -> true
var players := {}   # Player -> true

func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("Rhino"):
		rhinos[body] = true
		if body.has_method("set_attack_area"):
			body.set_attack_area(self)

	if body.is_in_group("Player"):
		players[body] = true
		# giving information for all rhinos
		for r in rhinos.keys():
			if r.has_method("on_player_entered_attack_area"):
				r.on_player_entered_attack_area(body)

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("Rhino"):
		rhinos.erase(body)
		if body.has_method("clear_attack_area"):
			body.clear_attack_area(self)

	if body.is_in_group("Player"):
		players.erase(body)
		for r in rhinos.keys():
			if r.has_method("on_player_left_attack_area"):
				r.on_player_left_attack_area(body)

func is_player_inside(p: Node) -> bool:
	return players.has(p)

#  КЛЮЧЕВОЙ МЕТОД — корректные границы с учётом SCALE
func get_world_rect() -> Rect2:
	var shape := cs.shape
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

	var xf := cs.global_transform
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
