@tool
extends EditorPlugin

var dock: VBoxContainer
var status_label: Label


func _enter_tree() -> void:
	dock = VBoxContainer.new()
	dock.name = "仙侠制作器"
	dock.custom_minimum_size = Vector2(235, 0)
	var title := Label.new()
	title.text = "剑仙传 · 2.5D 工具箱"
	title.add_theme_font_size_override("font_size", 17)
	dock.add_child(title)
	var hint := Label.new()
	hint.text = "打开主场景后，可添加可编辑标记。\n运行游戏后，右上角可进入地图布景模式。"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dock.add_child(hint)
	_add_button("添加角色出生点", "player_spawn")
	_add_button("添加剧情交互点", "story_trigger")
	_add_button("添加 NPC 站位", "npc_spawn")
	_add_button("添加怪物刷新点", "enemy_spawn")
	_add_button("添加地图传送点", "portal")
	_add_button("添加任务目标点", "quest_target")
	status_label = Label.new()
	status_label.text = "修改剧情：data/story_chapter_01.json"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dock.add_child(status_label)
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)


func _exit_tree() -> void:
	if dock:
		remove_control_from_docks(dock)
		dock.queue_free()


func _add_button(caption: String, kind: String) -> void:
	var button := Button.new()
	button.text = caption
	button.pressed.connect(_create_marker.bind(kind))
	dock.add_child(button)


func _create_marker(kind: String) -> void:
	var scene_root := EditorInterface.get_edited_scene_root()
	if scene_root == null:
		status_label.text = "请先打开 scenes/Main.tscn。"
		return
	var marker := Marker3D.new()
	marker.name = "仙侠标记_" + kind
	marker.set_meta("xianxia_kind", kind)
	marker.set_meta("description", "在检查器中设置位置和附加信息")
	scene_root.add_child(marker)
	marker.owner = scene_root
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(marker)
	status_label.text = "已添加：" + kind + "。请在三维视图移动到目标位置。"
