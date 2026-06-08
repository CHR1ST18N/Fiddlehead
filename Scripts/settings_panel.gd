extends Control

@onready var fullscreen_cb: CheckBox = $VBox/Label2/Fullscreen
@onready var volume_slider: HSlider = $VBox/Label/Volume
@onready var back_btn: Button = $VBox/BackFromSettings
@onready var volume_title: Button = $VBox/Label
@onready var fullscreen_title: Button = $VBox/Label2

const ACT_UP := "move_up"
const ACT_DOWN := "move_down"
const ACT_ACCEPT := "jump"
const ACT_BACK := "quit"

var items: Array[Control] = []
var selected := 0

var _orig_btn_text := {}
var _orig_cb_text := ""
var _orig_volume_title := ""

func _ready() -> void:
	items = [fullscreen_cb, volume_slider, back_btn]
	for c in items:
		c.focus_mode = Control.FOCUS_ALL

	_orig_cb_text = fullscreen_title.text
	_orig_volume_title = volume_title.text

	_orig_btn_text[back_btn] = back_btn.text

	fullscreen_title.mouse_entered.connect(func(): _set_selected(0))
	volume_title.mouse_entered.connect(func(): _set_selected(1))
	back_btn.mouse_entered.connect(func(): _set_selected(2))

	fullscreen_title.focus_entered.connect(func(): _set_selected(0))
	volume_title.focus_entered.connect(func(): _set_selected(1))
	back_btn.focus_entered.connect(func(): _set_selected(2))
	
	fullscreen_cb.toggled.connect(_on_fullscreen_toggled)
	volume_slider.value_changed.connect(_on_volume_changed)

	_set_selected(0)
	fullscreen_cb.grab_focus()
	fullscreen_cb.button_pressed = true
	volume_slider.value = 50
	

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if Input.is_action_just_pressed(ACT_BACK):
		back_btn.emit_signal("pressed")
		get_viewport().set_input_as_handled()
		return
	if Input.is_action_just_pressed(ACT_UP):
		_set_selected((selected - 1 + items.size()) % items.size())
		items[selected].grab_focus()
		get_viewport().set_input_as_handled()
		return
	if Input.is_action_just_pressed(ACT_DOWN):
		_set_selected((selected + 1) % items.size())
		items[selected].grab_focus()
		get_viewport().set_input_as_handled()
		return
	if Input.is_action_just_pressed(ACT_ACCEPT):
		_activate_selected()
		get_viewport().set_input_as_handled()
		return

func _activate_selected() -> void:
	var c := items[selected]
	if c == fullscreen_cb:
		fullscreen_cb.button_pressed = not fullscreen_cb.button_pressed
	elif c == volume_slider:
		pass
	elif c == back_btn:
		back_btn.emit_signal("pressed")

func _set_selected(i: int) -> void:
	selected = clamp(i, 0, items.size() - 1)
	fullscreen_title.text = _orig_cb_text
	volume_title.text = _orig_volume_title

	back_btn.text = _orig_btn_text[back_btn]
	if selected != 0:
		fullscreen_cb.position.x = 250
	if selected == 0:
		fullscreen_title.text = "> %s" % _orig_cb_text
		fullscreen_cb.position.x = 280
	elif selected == 1:
		volume_title.text = "> %s" % _orig_volume_title
	elif selected == 2:
		back_btn.text = "> %s <" % _orig_btn_text[back_btn]

func _on_fullscreen_toggled(on: bool) -> void:
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_volume_changed(v: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(clamp(v, 0, 2)))
