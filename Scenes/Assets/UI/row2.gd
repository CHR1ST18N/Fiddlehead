extends HBoxContainer

@onready var left_mark: Label = $L
@onready var btn: Button = $SettingsButton
@onready var right_mark: Label = $R

func _ready() -> void:
	left_mark.visible = false
	right_mark.visible = false
	btn.focus_mode = Control.FOCUS_ALL
	btn.mouse_entered.connect(_on_on)
	btn.mouse_exited.connect(_on_off)
	btn.focus_entered.connect(_on_on)
	btn.focus_exited.connect(_on_off)

func _on_on() -> void:
	left_mark.visible = true
	right_mark.visible = true

func _on_off() -> void:
	left_mark.visible = false
	right_mark.visible = false
