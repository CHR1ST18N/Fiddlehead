extends Control

var value: float = 0.0
var transitioning := false
var packed_scene: PackedScene = null

@onready var death: ColorRect = $Death
@onready var black_out: ShaderMaterial = $Death.material

@export var menu: bool = true
@onready var menu_song: AudioStreamPlayer = $Menu_song
@onready var button_sound: AudioStreamPlayer = $Button_sounds

var hover_sfx: AudioStream = preload("res://Music/Menu/menu_hover.wav")
var click_sfx: AudioStream = preload("res://Music/Menu/menu_click.wav")

const NEXT_SCENE_PATH := "res://Scenes/Levels/intro_cutscene.tscn"

@onready var vbox: VBoxContainer = $VBox
@onready var title: Sprite2D = $Sprite2D

@onready var start_btn: Button = $VBox/Row/StartButton
@onready var settings_btn: Button = $VBox/Row2/SettingsButton
@onready var back_btn: Button = $VBox/Row3/BackButton
@onready var back_to_menu: Button = $SettingsPanel/VBox/BackFromSettings

@onready var start_L: Label = $VBox/Row/L
@onready var start_R: Label = $VBox/Row/R
@onready var settings_L: Label = $VBox/Row2/L
@onready var settings_R: Label = $VBox/Row2/R
@onready var back_L: Label = $VBox/Row3/L
@onready var back_R: Label = $VBox/Row3/R

@onready var settings: PanelContainer = $SettingsPanel
@onready var settings_script: Node = $SettingsPanel

var buttons: Array[Button]
var left_marks: Array[Label]
var right_marks: Array[Label]

var selected_index := 0
var hover_lock := false

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	buttons = [start_btn, settings_btn, back_btn]
	left_marks = [start_L, settings_L, back_L]
	right_marks = [start_R, settings_R, back_R]

	for i in left_marks.size():
		left_marks[i].text = ">"
		right_marks[i].text = "<"
		left_marks[i].modulate.a = 0.0
		right_marks[i].modulate.a = 0.0

	for b in buttons:
		b.focus_mode = Control.FOCUS_ALL
		b.flat = true

	ResourceLoader.load_threaded_request(NEXT_SCENE_PATH)

	start_btn.pressed.connect(_on_start_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	back_btn.pressed.connect(_on_back_pressed)

	start_btn.mouse_entered.connect(func(): _on_hover(0))
	settings_btn.mouse_entered.connect(func(): _on_hover(1))
	back_btn.mouse_entered.connect(func(): _on_hover(2))

	start_btn.focus_entered.connect(func(): _set_selected(0))
	settings_btn.focus_entered.connect(func(): _set_selected(1))
	back_btn.focus_entered.connect(func(): _set_selected(2))

	_enable_menu_input(true)
	_enable_settings_input(false)

	settings.visible = false
	_set_selected(0)
	start_btn.grab_focus()

func _process(_delta: float) -> void:
	if not menu_song.is_playing():
		menu_song.play()

func _physics_process(delta: float) -> void:
	if not transitioning:
		return
	death.z_index = 12
	if value < 1.0:
		value += delta
		black_out.set("shader_parameter/fade", value)
	else:
		if packed_scene != null:
			get_tree().change_scene_to_packed(packed_scene)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("quit"):
		get_tree().quit()
		return
	if transitioning:
		return
	if Input.is_action_just_pressed("move_up"):
		_play_hover()
		_set_selected((selected_index - 1 + buttons.size()) % buttons.size())
		get_viewport().set_input_as_handled()

	if Input.is_action_just_pressed("move_down"):
		_play_hover()
		_set_selected((selected_index + 1) % buttons.size())
		get_viewport().set_input_as_handled()

	if Input.is_action_just_pressed("jump"):
		_play_click()
		buttons[selected_index].emit_signal("pressed")
		get_viewport().set_input_as_handled()


func _enable_menu_input(on: bool) -> void:
	set_process_unhandled_input(on)

func _enable_settings_input(on: bool) -> void:
	settings_script.set_process_unhandled_input(on)

func _set_selected(i: int) -> void:
	selected_index = clamp(i, 0, buttons.size() - 1)
	for idx in buttons.size():
		var a := 1.0 if idx == selected_index else 0.0
		left_marks[idx].modulate.a = a
		right_marks[idx].modulate.a = a
	if grab_focus:
		await get_tree().create_timer(3).timeout
		buttons[selected_index].grab_focus()

func _on_hover(i: int) -> void:
	if i != selected_index:
		_play_hover()
	_set_selected(i)

func _on_start_pressed() -> void:
	_play_click()
	await button_sound.finished
	packed_scene = ResourceLoader.load_threaded_get(NEXT_SCENE_PATH)
	transitioning = true
	value = 0.0
	black_out.set("shader_parameter/fade", 0.0)

func _on_settings_pressed() -> void:
	_play_click()
	vbox.visible = false
	title.visible = false
	settings.visible = true
	_enable_menu_input(false)
	_enable_settings_input(true)
	await button_sound.finished
	var cb: Control = $SettingsPanel/VBox/Label2/Fullscreen
	cb.grab_focus()

func _on_back_pressed() -> void:
	_play_click()
	await button_sound.finished
	get_tree().quit()

func _play_hover() -> void:
	if hover_lock:
		return
	hover_lock = true
	button_sound.stream = hover_sfx
	button_sound.play()
	await get_tree().create_timer(0.06).timeout
	hover_lock = false

func _play_click() -> void:
	button_sound.stream = click_sfx
	button_sound.play()

func _on_back_from_settings_pressed() -> void:
	_play_click()
	vbox.visible = true
	title.visible = true
	settings.visible = false
	_enable_settings_input(false)
	_enable_menu_input(true)
	await button_sound.finished
	buttons[selected_index].grab_focus()
