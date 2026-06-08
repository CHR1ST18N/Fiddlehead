extends CharacterBody2D

@export var speed: float = 90.0
@export var gravity: float = 1000.0

@onready var hitbox = $CollisionShape2D2
@onready var move_sound = $move
@onready var animation = $AnimatedSprite2D
var dir := 1  # 1 вправо, -1 влево
var level_map := {
	"Level_1": 1,
	"Level_2": 2,
	"Level_3": 3,
	"Level_4": 4,
	"LevelFuckAround": 4,
	"Falling_sequence": 0
}
var scene_number = 0
func _physics_process(delta: float) -> void:
	var scene_name = get_tree().current_scene.name
	scene_number = level_map.get(scene_name,-1)
	if scene_number == 1:
		if not animation.is_playing():
			animation.play("walk_level_1")
	elif scene_number == 2:
		if not animation.is_playing() :
			animation.play("walk_level_2")
	elif scene_number == 3:
		if not animation.is_playing() :
			animation.play("walk_level_3")
	elif  scene_number == 4:
		if not animation.is_playing() :
			animation.play("walk_level_4")
	if !move_sound.is_playing():
		move_sound.play()
	if not is_on_floor():
		velocity.y += gravity * delta

	velocity.x = dir * speed
	move_and_slide()

	if is_on_wall():
		dir *= -1
	if dir > 0:
		animation.flip_h = true
		hitbox.position.x = -16
	elif dir < 0:
		animation.flip_h = false
		hitbox.position.x = -16


func _on_area_2d_body_entered(body: Node2D) -> void:
	var scene_name = get_tree().current_scene.name
	scene_number = level_map.get(scene_name,-1)
	if body.name == "Player":
		if scene_number == 1:
			animation.play("bounce_level_1")
		elif scene_number == 2:
			animation.play("bounce_level_2")
		elif scene_number == 3:
			animation.play("bounce_level_3")
		elif  scene_number == 4:
			animation.play("bounce_level_4")
		
