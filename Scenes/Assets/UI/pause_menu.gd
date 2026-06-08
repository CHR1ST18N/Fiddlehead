extends CanvasLayer


@onready var dim: ColorRect = $Dim
@onready var main_panel: Control = $MainPanel
@onready var settings_panel: Control = $SettingsPanel

@onready var fullscreen_cb: CheckBox = $SettingsPanel/VBox/Label2/Fullscreen
@onready var volume_slider: HSlider = $SettingsPanel/VBox/Label/Volume

const SETTINGS_PATH := "user://settings.cfg"
var master_volume_linear: float = 1.0
var is_fullscreen: bool = true

func _ready() -> void:
	
	_hide_all()

	fullscreen_cb.toggled.connect(_on_fullscreen_toggled)
	volume_slider.value_changed.connect(_on_volume_value_changed)

	$MainPanel/VBox/Row/ContinueButton.pressed.connect(_on_continue_pressed)
	$MainPanel/VBox/Row2/SettingsButton.pressed.connect(_on_settings_pressed)
	$MainPanel/VBox/Row3/BackButton.pressed.connect(_on_back_to_menu_pressed)
	$SettingsPanel/VBox/BackFromSettings.pressed.connect(_on_back_from_settings_pressed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("quit"):
		if settings_panel.visible:
			_show_main()
		else:
			_toggle_pause()

func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused

	if paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		_show_main()
	else:
		_hide_all()
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _hide_all() -> void:
	dim.visible = false
	main_panel.visible = false
	settings_panel.visible = false

func _show_main() -> void:
	dim.visible = true
	main_panel.visible = true
	settings_panel.visible = false
	$MainPanel/VBox/Row/ContinueButton.grab_focus()

func _show_settings() -> void:
	dim.visible = true
	main_panel.visible = false
	settings_panel.visible = true
	$SettingsPanel/VBox/BackFromSettings.grab_focus()

func _on_continue_pressed() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	get_tree().paused = false
	_hide_all()

func _on_settings_pressed() -> void:
	_show_settings()

func _on_back_to_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/Levels/Start_menu.tscn")

func _on_back_from_settings_pressed() -> void:
	_show_main()


func _on_fullscreen_toggled(checked: bool) -> void:
	is_fullscreen = checked
	_apply_fullscreen(is_fullscreen)
	_save_settings()

func _on_volume_value_changed(value: float) -> void:
	master_volume_linear = value
	_apply_volume(master_volume_linear)
	_save_settings()

func _apply_fullscreen(on: bool) -> void:
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _apply_volume(linear: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(clamp(linear, 0.0, 1.0)))

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		master_volume_linear = 1.0
		is_fullscreen = true
		_apply_fullscreen(is_fullscreen)
		_apply_volume(master_volume_linear)
		return

	master_volume_linear = float(cfg.get_value("audio", "master", 1.0))
	is_fullscreen = bool(cfg.get_value("video", "fullscreen", true))

	_apply_fullscreen(is_fullscreen)
	_apply_volume(master_volume_linear)

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume_linear)
	cfg.set_value("video", "fullscreen", is_fullscreen)
	cfg.save(SETTINGS_PATH)
