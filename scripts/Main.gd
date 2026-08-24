extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/PlayerController.gd")
const WORLD_SCRIPT = preload("res://scripts/WorldBuilder.gd")
const UI_SCRIPT = preload("res://scripts/GameUI.gd")
const ENEMY_SCRIPT = preload("res://scripts/EnemyController.gd")

var player
var camera: Camera3D
var world
var ui
var npcs: Dictionary = {}
var editor_mode: bool = false
var selected_preset: String = "桃花树"
var camera_mode: String = "third_person"
var camera_yaw: float = deg_to_rad(40.0)
var camera_pitch: float = deg_to_rad(23.0)
var camera_distance: float = 8.4
var orbit_dragging: bool = false


func _ready() -> void:
	_create_environment()
	world = WORLD_SCRIPT.new()
	add_child(world)
	world.build_world()
	_create_player()
	_create_camera()
	_create_npcs()
	_create_enemies()
	_create_interface()
	GameState.notice_requested.emit("清河镇外，风吹过旧桥。前往渔村寻找阿棠。")


func _create_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -34, 0)
	sun.light_color = Color("ffe9c6")
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)
	var ambient := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("91a8ac")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("b1c6c6")
	environment.ambient_light_energy = 0.58
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	ambient.environment = environment
	add_child(ambient)


func _create_player() -> void:
	player = PLAYER_SCRIPT.new()
	var spawn: Array = GameState.world_data.get("player_spawn", [-7.5, 0.15, -0.8])
	player.position = Vector3(float(spawn[0]), float(spawn[1]), float(spawn[2]))
	add_child(player)
	player.attack_requested.connect(_on_attack)


func _create_camera() -> void:
	var settings: Dictionary = GameState.world_data.get("camera", {})
	camera_mode = str(settings.get("default_mode", "third_person"))
	camera_yaw = deg_to_rad(float(settings.get("yaw_degrees", 40.0)))
	camera_pitch = deg_to_rad(float(settings.get("pitch_degrees", 23.0)))
	camera_distance = float(settings.get("distance", 8.4))
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = float(settings.get("fov", 58.0))
	camera.near = 0.12
	camera.far = 180.0
	camera.current = true
	add_child(camera)
	_update_camera(1.0, true)


func _create_npcs() -> void:
	for id in ["su_wange", "xie_yunzhao", "yan_wuxie", "jue_ming", "lu_zhiwei"]:
		if not GameState.character_data.has(id):
			continue
		var info: Dictionary = GameState.character_data[id]
		var coords: Array = info.get("position", [0, 0, 0])
		var npc := Node3D.new()
		npc.name = str(info.get("name", id))
		npc.position = Vector3(float(coords[0]), float(coords[1]), float(coords[2]))
		add_child(npc)
		var robe := MeshInstance3D.new()
		var robe_mesh := CylinderMesh.new()
		robe_mesh.top_radius = 0.24
		robe_mesh.bottom_radius = 0.43
		robe_mesh.height = 1.22
		robe.mesh = robe_mesh
		robe.position.y = 0.69
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(str(info.get("color", "#8192a2")))
		robe.material_override = material
		npc.add_child(robe)
		var face := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.26
		head_mesh.height = 0.52
		face.mesh = head_mesh
		face.position.y = 1.50
		var skin := StandardMaterial3D.new()
		skin.albedo_color = Color("e8c7af")
		face.material_override = skin
		npc.add_child(face)
		var hair := MeshInstance3D.new()
		var hair_mesh := SphereMesh.new()
		hair_mesh.radius = 0.27
		hair_mesh.height = 0.40
		hair.mesh = hair_mesh
		hair.position = Vector3(0, 1.64, -0.05)
		var hair_material := StandardMaterial3D.new()
		hair_material.albedo_color = Color("383038") if id != "jue_ming" else Color("a7a6a2")
		hair.material_override = hair_material
		npc.add_child(hair)
		var label := Label3D.new()
		label.text = str(info.get("name", id))
		label.position.y = 2.03
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.pixel_size = 0.009
		label.font_size = 49
		label.modulate = Color("f5e8c9")
		npc.add_child(label)
		npcs[id] = npc


func _create_enemies() -> void:
	for coords in GameState.world_data.get("enemy_spawns", []):
		var enemy := ENEMY_SCRIPT.new()
		enemy.position = Vector3(float(coords[0]), float(coords[1]), float(coords[2]))
		enemy.player = player
		add_child(enemy)


func _create_interface() -> void:
	ui = UI_SCRIPT.new()
	add_child(ui)
	player.joystick = ui.joystick
	ui.attack_pressed.connect(_request_attack)
	ui.special_pressed.connect(_request_special)
	ui.interact_pressed.connect(_interact)
	ui.editor_toggled.connect(_set_editor_mode)
	ui.preset_selected.connect(_set_preset)
	ui.map_save_pressed.connect(_save_map)
	ui.camera_toggle_pressed.connect(_toggle_camera_mode)


func _process(delta: float) -> void:
	if player and camera:
		_update_camera(delta)


func _update_camera(delta: float, immediate: bool = false) -> void:
	var focus := player.global_position + Vector3(0, 1.15, 0)
	var distance := camera_distance
	var elevation := camera_pitch
	if camera_mode == "isometric":
		distance = 23.0
		elevation = deg_to_rad(43.0)
	var offset := Vector3(
		sin(camera_yaw) * cos(elevation),
		sin(elevation),
		cos(camera_yaw) * cos(elevation)
	) * distance
	var desired := focus + offset
	if immediate:
		camera.global_position = desired
	else:
		camera.global_position = camera.global_position.lerp(desired, min(delta * 7.0, 1.0))
	camera.look_at(focus, Vector3.UP)
	player.camera_yaw = camera_yaw


func _toggle_camera_mode() -> void:
	if camera_mode == "third_person":
		camera_mode = "isometric"
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = 19.5
		GameState.notice_requested.emit("已切换至经典仙侠斜俯视镜头。")
	else:
		camera_mode = "third_person"
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera.fov = 58.0
		GameState.notice_requested.emit("已切换至真三维第三人称镜头；拖动右侧画面旋转。")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_J or event.keycode == KEY_SPACE:
			_request_attack()
		elif event.keycode == KEY_K:
			_request_special()
		elif event.keycode == KEY_E:
			_interact()
		elif event.keycode == KEY_V:
			_toggle_camera_mode()
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			orbit_dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera_distance = max(4.0, camera_distance - 0.65)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera_distance = min(15.0, camera_distance + 0.65)
	if event is InputEventMouseMotion and orbit_dragging:
		_rotate_camera(event.relative)
	if event is InputEventScreenDrag:
		var viewport_width := get_viewport().get_visible_rect().size.x
		if event.position.x > viewport_width * 0.42:
			_rotate_camera(event.relative)
	if editor_mode and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var origin := camera.project_ray_origin(event.position)
		var direction := camera.project_ray_normal(event.position)
		if abs(direction.y) > 0.001:
			var distance := -origin.y / direction.y
			if distance > 0.0:
				world.place_editor_item(selected_preset, origin + direction * distance)


func _rotate_camera(movement: Vector2) -> void:
	camera_yaw -= movement.x * 0.007
	camera_pitch = clamp(camera_pitch + movement.y * 0.005, deg_to_rad(10.0), deg_to_rad(64.0))


func _request_attack() -> void:
	player.perform_attack(false)


func _request_special() -> void:
	player.perform_attack(true)


func _on_attack(origin: Vector3, empowered: bool) -> void:
	var reach := 4.5 if empowered else 2.2
	var damage := 52 if empowered else 22
	var hits := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.global_position.distance_to(origin) <= reach:
			enemy.receive_damage(damage)
			hits += 1
	_make_attack_effect(origin, empowered)
	if hits == 0 and not empowered:
		GameState.notice_requested.emit("剑风掠过草叶。靠近邪影后再挥剑。")


func _make_attack_effect(origin: Vector3, empowered: bool) -> void:
	var effect := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.80 if not empowered else 1.25
	ring.outer_radius = 0.92 if not empowered else 1.50
	effect.mesh = ring
	effect.position = origin + Vector3(0, 0.38, 0)
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.38, 0.88, 0.91, 0.74) if empowered else Color(0.87, 0.89, 0.79, 0.68)
	material.emission_enabled = true
	material.emission = material.albedo_color
	material.emission_energy_multiplier = 1.3
	effect.material_override = material
	add_child(effect)
	var tween := create_tween()
	tween.tween_property(effect, "scale", Vector3.ONE * (3.1 if empowered else 1.8), 0.35)
	tween.parallel().tween_property(material, "albedo_color:a", 0.0, 0.35)
	tween.tween_callback(effect.queue_free)


func _interact() -> void:
	var nearest := ""
	var shortest := 2.7
	for id in npcs:
		var distance := player.global_position.distance_to(npcs[id].global_position)
		if distance < shortest:
			shortest = distance
			nearest = id
	if nearest.is_empty():
		GameState.notice_requested.emit("附近没有可以交谈的人。")
		return
	_start_npc_dialogue(nearest)


func _start_npc_dialogue(id: String) -> void:
	var key := ""
	var completion := Callable()
	match id:
		"su_wange":
			if GameState.active_quest == 0:
				key = "su_wange_intro"
				completion = Callable(self, "_complete_atang")
			else:
				key = "su_wange_repeat"
		"xie_yunzhao":
			if GameState.active_quest == 2:
				key = "xie_report"
				completion = Callable(GameState, "advance_quest")
			else:
				key = "xie_intro"
		"jue_ming":
			key = "master_intro"
			if GameState.active_quest == 3:
				completion = Callable(GameState, "advance_quest")
		"yan_wuxie": key = "yan_intro"
		"lu_zhiwei": key = "lu_intro"
	var entries: Array = GameState.chapter_data.get("dialogues", {}).get(key, [])
	ui.open_dialogue(entries, completion)


func _complete_atang() -> void:
	GameState.story_flags["met_atang"] = true
	GameState.defeated_shadows = 0
	GameState.advance_quest()
	GameState.notice_requested.emit("主线更新：击退靠近渔村的三只噬渊邪影。")


func _set_editor_mode(value: bool) -> void:
	editor_mode = value


func _set_preset(kind: String) -> void:
	selected_preset = kind


func _save_map() -> void:
	world.save_edits()
