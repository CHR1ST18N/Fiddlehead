extends Area2D

@export var checkpoint_number: int
@export var respawn_position : Vector2
@onready var colorect = $ColorRect
@onready var shader : ShaderMaterial = $ColorRect.material
@onready var midsection : Sprite2D = $mid
@onready var cp : ColorRect = $Checkpoint
@onready var sound : AudioStreamPlayer2D = $Sound
var activated = false
@onready var Player : CharacterBody2D = $"../../Player"
# Called when the node enters the scene tree for the first time.

func _ready():
	cp.material.set("shader_parameter/spawn_enabled", true)
	colorect.visible = false
	shader.set("shader_parameter/radius", 0)
	respawn_position = global_position
	checkpoint_number = int(name)
	midsection.position.y = 600

		
func _on_body_entered(body: Node2D) -> void:
		if body.name == "Player" and activated == false:
			activated = true
			Player.can_respawn = true
			CheckpointManager.current_checkpoint_number = checkpoint_number
			CheckpointManager.current_respawn_position = Vector2(respawn_position.x,respawn_position.y+125)
			sound.play()
			var tween = create_tween()
			cp.material.set("shader_parameter/spawn_enabled", false)
			tween.tween_property(midsection, "position:y", 80, 1.5)
			tween.finished.connect(_on_tween_finished)
			if Player.checkpoint_tutorial_shown == false:
				$Sprite2D.visible = true
				Player.checkpoint_tutorial_shown = true
			
func _on_tween_finished():
	colorect.visible = true
	shader.set("shader_parameter/radius", 0.635)
	
