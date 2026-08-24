extends CanvasLayer

signal attack_pressed
signal special_pressed
signal interact_pressed
signal editor_toggled(active: bool)
signal preset_selected(kind: String)
signal map_save_pressed
signal camera_toggle_pressed

var root_control: Control
var joystick
var health_bar: ProgressBar
var soul_bar: ProgressBar
var corruption_bar: ProgressBar
var quest_label: Label
var notice_label: Label
var dialogue_panel: PanelContainer
var dialogue_name: Label
var dialogue_text: Label
var dialogue_portrait: TextureRect
var dialogue_queue: Array = []
var dialogue_callback: Callable
var editor_strip: HBoxContainer
var editor_active: bool = false


func _ready() -> void:
	root_control = Control.new()
	root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_control)
	_build_header()
	_build_quest()
	_build_controls()
	_build_dialogue()
	_build_editor()
	GameState.state_changed.connect(refresh)
	GameState.quest_changed.connect(refresh)
	GameState.notice_requested.connect(show_notice)
	refresh()


func _panel_style(background: Color, border: Color = Color("ac926480")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(11)
	style.set_content_margin_all(12)
	return style


func _build_header() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(17, 13)
	panel.custom_minimum_size = Vector2(303, 127)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.045, 0.075, 0.09, 0.82)))
	root_control.add_child(panel)
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	var title := Label.new()
	title.text = "沈惊鸿  ·  云梦剑宗"
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("eadfce"))
	rows.add_child(title)
	health_bar = _make_bar(rows, "气血", Color("d47876"))
	soul_bar = _make_bar(rows, "剑魂", Color("78b7cb"))
	corruption_bar = _make_bar(rows, "噬心", Color("a77ebd"))


func _make_bar(parent: VBoxContainer, caption: String, color: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := Label.new()
	label.text = caption
	label.custom_minimum_size.x = 45
	label.add_theme_font_size_override("font_size", 13)
	row.add_child(label)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(212, 15)
	bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(5)
	var back := StyleBoxFlat.new()
	back.bg_color = Color("202c34")
	back.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", back)
	row.add_child(bar)
	return bar


func _build_quest() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.position = Vector2(-326, 14)
	panel.custom_minimum_size = Vector2(300, 95)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.055, 0.084, 0.1, 0.83)))
	root_control.add_child(panel)
	quest_label = Label.new()
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_label.custom_minimum_size = Vector2(273, 60)
	quest_label.add_theme_color_override("font_color", Color("e5d0a0"))
	panel.add_child(quest_label)
	notice_label = Label.new()
	notice_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	notice_label.position = Vector2(-240, 25)
	notice_label.custom_minimum_size = Vector2(480, 48)
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label.add_theme_color_override("font_color", Color("f3d79e"))
	notice_label.add_theme_font_size_override("font_size", 17)
	notice_label.modulate.a = 0.0
	root_control.add_child(notice_label)


func _build_controls() -> void:
	joystick = preload("res://scripts/VirtualJoystick.gd").new()
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(22, -191)
	joystick.size = Vector2(170, 170)
	root_control.add_child(joystick)
	var cluster := HBoxContainer.new()
	cluster.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	cluster.position = Vector2(-314, -106)
	cluster.add_theme_constant_override("separation", 10)
	root_control.add_child(cluster)
	_make_action(cluster, "交谈", Color("849f9a"), _on_interact)
	_make_action(cluster, "挥剑", Color("c48a70"), _on_attack)
	_make_action(cluster, "共鸣", Color("719fc0"), _on_special)
	var editor_button := Button.new()
	editor_button.text = "地图布景"
	editor_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	editor_button.position = Vector2(-151, 125)
	editor_button.custom_minimum_size = Vector2(122, 39)
	editor_button.pressed.connect(_toggle_editor)
	root_control.add_child(editor_button)
	var camera_button := Button.new()
	camera_button.text = "切换 3D 视角"
	camera_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	camera_button.position = Vector2(-151, 171)
	camera_button.custom_minimum_size = Vector2(122, 39)
	camera_button.pressed.connect(_toggle_camera)
	root_control.add_child(camera_button)


func _toggle_camera() -> void:
	camera_toggle_pressed.emit()


func _make_action(parent: HBoxContainer, text_value: String, color: Color, callback: Callable) -> void:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(86, 70)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(color.r * 0.48, color.g * 0.48, color.b * 0.48, 0.92)
	normal.border_color = color
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(18)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_font_size_override("font_size", 17)
	button.pressed.connect(callback)
	parent.add_child(button)


func _build_dialogue() -> void:
	dialogue_panel = PanelContainer.new()
	dialogue_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	dialogue_panel.position = Vector2(-350, -215)
	dialogue_panel.custom_minimum_size = Vector2(700, 177)
	dialogue_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.055, 0.073, 0.09, 0.96), Color("bda271")))
	dialogue_panel.visible = false
	root_control.add_child(dialogue_panel)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	dialogue_panel.add_child(layout)
	dialogue_portrait = TextureRect.new()
	dialogue_portrait.custom_minimum_size = Vector2(106, 150)
	dialogue_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dialogue_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	layout.add_child(dialogue_portrait)
	var text_column := VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(text_column)
	dialogue_name = Label.new()
	dialogue_name.add_theme_font_size_override("font_size", 20)
	dialogue_name.add_theme_color_override("font_color", Color("e6ca92"))
	text_column.add_child(dialogue_name)
	dialogue_text = Label.new()
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.custom_minimum_size = Vector2(430, 75)
	dialogue_text.add_theme_font_size_override("font_size", 16)
	text_column.add_child(dialogue_text)
	var next := Button.new()
	next.text = "继续  ›"
	next.pressed.connect(_next_dialogue)
	text_column.add_child(next)


func _build_editor() -> void:
	editor_strip = HBoxContainer.new()
	editor_strip.set_anchors_preset(Control.PRESET_CENTER_TOP)
	editor_strip.position = Vector2(-259, 88)
	editor_strip.add_theme_constant_override("separation", 8)
	editor_strip.visible = false
	root_control.add_child(editor_strip)
	for kind in ["桃花树", "竹林", "石灯", "民居", "剑碑"]:
		var button := Button.new()
		button.text = kind
		button.pressed.connect(_choose_preset.bind(kind))
		editor_strip.add_child(button)
	var save_button := Button.new()
	save_button.text = "保存地图"
	save_button.pressed.connect(_save_map)
	editor_strip.add_child(save_button)


func refresh() -> void:
	health_bar.max_value = GameState.max_health
	health_bar.value = GameState.health
	soul_bar.max_value = 100
	soul_bar.value = GameState.soul
	corruption_bar.max_value = 100
	corruption_bar.value = GameState.corruption
	var quest := GameState.current_quest()
	quest_label.text = "【主线】" + str(quest.get("title", "")) + "\n" + str(quest.get("description", ""))
	if GameState.active_quest == 1:
		quest_label.text += "\n噬渊邪影：" + str(min(GameState.defeated_shadows, 3)) + " / 3"


func show_notice(message: String) -> void:
	notice_label.text = message
	notice_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(2.6)
	tween.tween_property(notice_label, "modulate:a", 0.0, 0.7)


func open_dialogue(entries: Array, finished: Callable = Callable()) -> void:
	if entries.is_empty():
		if finished.is_valid():
			finished.call()
		return
	dialogue_queue = entries.duplicate(true)
	dialogue_callback = finished
	dialogue_panel.visible = true
	_next_dialogue()


func _next_dialogue() -> void:
	if dialogue_queue.is_empty():
		dialogue_panel.visible = false
		if dialogue_callback.is_valid():
			var callback := dialogue_callback
			dialogue_callback = Callable()
			callback.call()
		return
	var entry: Dictionary = dialogue_queue.pop_front()
	dialogue_name.text = str(entry.get("speaker", ""))
	dialogue_text.text = str(entry.get("text", ""))
	var portrait_key := str(entry.get("portrait", ""))
	if not portrait_key.is_empty() and GameState.character_data.has(portrait_key):
		dialogue_portrait.texture = load(GameState.character_data[portrait_key]["portrait"])
		dialogue_portrait.visible = true
	else:
		dialogue_portrait.visible = false


func _on_attack() -> void:
	attack_pressed.emit()


func _on_special() -> void:
	special_pressed.emit()


func _on_interact() -> void:
	interact_pressed.emit()


func _toggle_editor() -> void:
	editor_active = not editor_active
	editor_strip.visible = editor_active
	editor_toggled.emit(editor_active)
	show_notice("已进入地图布景：先选择物件，再点击地面。" if editor_active else "已返回游玩模式。")


func _choose_preset(kind: String) -> void:
	preset_selected.emit(kind)
	show_notice("已选择“" + kind + "”，点击地图地面即可放置。")


func _save_map() -> void:
	map_save_pressed.emit()
	show_notice("地图布景已保存到本机存档。")
