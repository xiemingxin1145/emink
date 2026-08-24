extends Node3D

const GRASS := Color("607f65")
const GRASS_DARK := Color("4b6854")
const STONE := Color("c7bca7")
const WOOD := Color("725240")
const TILE := Color("394654")
const WALL := Color("ddd2bd")

var materials: Dictionary = {}
var editor_items: Array[Node3D] = []


func build_world() -> void:
	name = "大衍界_清河地图"
	_add_ground()
	_add_water()
	_add_roads()
	_add_villages()
	_add_vegetation()
	_add_landmarks()
	load_edits()


func _mat(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var key := color.to_html() + "_" + str(glow)
	if materials.has(key):
		return materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.84
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = glow
	materials[key] = material
	return material


func _box(parent: Node3D, pos: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _mat(color)
	parent.add_child(instance)
	return instance


func _sphere(parent: Node3D, pos: Vector3, radius: float, color: Color, vertical_scale: float = 1.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	instance.mesh = mesh
	instance.position = pos
	instance.scale.y = vertical_scale
	instance.material_override = _mat(color)
	parent.add_child(instance)
	return instance


func _cylinder(parent: Node3D, pos: Vector3, top: float, bottom: float, height: float, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = 10
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _mat(color)
	parent.add_child(instance)
	return instance


func _add_ground() -> void:
	var terrain := StaticBody3D.new()
	terrain.name = "地形与碰撞"
	add_child(terrain)
	_box(terrain, Vector3(0, -0.14, 0), Vector3(47, 0.28, 37), GRASS)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(47, 0.28, 37)
	collision.shape = shape
	collision.position.y = -0.14
	terrain.add_child(collision)
	for patch in [[-14.0, -8.0, 6.0], [12.0, 11.0, 7.0], [-7.0, 13.0, 5.0], [16.0, -9.0, 5.0]]:
		var tile := _cylinder(self, Vector3(patch[0], 0.015, patch[1]), patch[2], patch[2], 0.035, GRASS_DARK)
		tile.rotation.y = 0.2


func _add_water() -> void:
	_box(self, Vector3(15.0, 0.022, 9.0), Vector3(12.0, 0.05, 16.0), Color(0.30, 0.58, 0.68, 0.80))
	for i in range(8):
		_box(self, Vector3(11.0 + float(i % 3) * 2.4, 0.058, 3.0 + float(i) * 1.62), Vector3(1.1, 0.012, 0.08), Color("a8d5d5"))


func _add_roads() -> void:
	for i in range(15):
		_box(self, Vector3(-14.0 + i * 1.75, 0.042, -1.2 + sin(i * 0.35) * 0.3), Vector3(1.56, 0.07, 1.27), STONE)
	for i in range(11):
		_box(self, Vector3(3.5 + sin(i * 0.43) * 0.35, 0.044, -5.0 + i * 1.55), Vector3(1.30, 0.07, 1.38), Color("beb5a1"))
	for i in range(8):
		_box(self, Vector3(2.8 + i * 1.32, 0.044, -5.7 - i * 0.55), Vector3(1.12, 0.07, 1.07), Color("cbbfaa"))


func _add_villages() -> void:
	make_house(Vector3(-14, 0, -5), 1.0)
	make_house(Vector3(-10, 0, -6.2), 0.88)
	make_house(Vector3(-16, 0, 2.2), 0.82)
	make_house(Vector3(-11.5, 0, 3.3), 0.70)
	make_house(Vector3(8.7, 0, -11.5), 1.22, true)
	make_house(Vector3(14.0, 0, -9.6), 1.04, true)
	make_house(Vector3(6.0, 0, 12.8), 0.74)
	make_house(Vector3(10.2, 0, 13.6), 0.66)
	for i in range(6):
		_box(self, Vector3(11.5, 0.10, 5.6 + i * 0.78), Vector3(2.7, 0.16, 0.69), Color("977253"))
		_cylinder(self, Vector3(10.45, 0.26, 5.6 + i * 0.78), 0.055, 0.055, 0.53, WOOD)


func make_house(pos: Vector3, size_value: float = 1.0, sect: bool = false) -> Node3D:
	var house := Node3D.new()
	house.name = "仙门建筑" if sect else "江南民居"
	house.position = pos
	house.scale = Vector3.ONE * size_value
	add_child(house)
	_box(house, Vector3(0, 0.88, 0), Vector3(2.8, 1.75, 2.25), WALL if not sect else Color("d8dbd2"))
	_box(house, Vector3(0, 0.23, 1.15), Vector3(0.78, 1.32, 0.07), Color("715543"))
	for side in [-1.0, 1.0]:
		_box(house, Vector3(side * 0.88, 1.0, 1.15), Vector3(0.60, 0.53, 0.07), Color("827866"))
		_box(house, Vector3(side * 1.38, 0.98, 0), Vector3(0.12, 1.85, 2.34), WOOD)
	var left_roof := _box(house, Vector3(-0.75, 1.97, 0), Vector3(1.75, 0.14, 2.65), TILE if not sect else Color("40546b"))
	left_roof.rotation.z = 0.27
	var right_roof := _box(house, Vector3(0.75, 1.97, 0), Vector3(1.75, 0.14, 2.65), TILE if not sect else Color("40546b"))
	right_roof.rotation.z = -0.27
	_box(house, Vector3(0, 2.22, 0), Vector3(0.15, 0.15, 2.82), Color("70818e"))
	if sect:
		make_lantern(pos + Vector3(-1.55, 0, 1.5))
		make_lantern(pos + Vector3(1.55, 0, 1.5))
	return house


func make_tree(pos: Vector3, blossom: bool = true) -> Node3D:
	var tree := Node3D.new()
	tree.name = "桃花树" if blossom else "青松"
	tree.position = pos
	add_child(tree)
	_cylinder(tree, Vector3(0, 0.88, 0), 0.12, 0.19, 1.76, WOOD)
	var colors := [Color("e5a5ae"), Color("f1b5bc"), Color("c98598")] if blossom else [Color("476d5a"), Color("587c62"), Color("385a48")]
	_sphere(tree, Vector3(0, 1.95, 0), 0.85, colors[0], 0.72)
	_sphere(tree, Vector3(-0.48, 1.75, 0.18), 0.63, colors[1], 0.74)
	_sphere(tree, Vector3(0.48, 1.88, -0.12), 0.59, colors[2], 0.78)
	return tree


func make_bamboo(pos: Vector3) -> Node3D:
	var bamboo := Node3D.new()
	bamboo.name = "竹林"
	bamboo.position = pos
	add_child(bamboo)
	for i in range(5):
		var x := sin(float(i) * 2.4) * 0.40
		var z := cos(float(i) * 2.4) * 0.40
		var height := 1.65 + float(i % 3) * 0.31
		_cylinder(bamboo, Vector3(x, height / 2.0, z), 0.042, 0.058, height, Color("849569"))
		_sphere(bamboo, Vector3(x, height - 0.12, z), 0.34, Color("5f8060"), 0.58)
	return bamboo


func make_lantern(pos: Vector3) -> Node3D:
	var lantern := Node3D.new()
	lantern.name = "云梦石灯"
	lantern.position = pos
	add_child(lantern)
	_box(lantern, Vector3(0, 0.08, 0), Vector3(0.45, 0.16, 0.45), Color("a29b8a"))
	_cylinder(lantern, Vector3(0, 0.43, 0), 0.10, 0.13, 0.66, Color("aaa497"))
	_box(lantern, Vector3(0, 0.88, 0), Vector3(0.36, 0.34, 0.36), Color("e5cb8b"))
	_box(lantern, Vector3(0, 1.10, 0), Vector3(0.52, 0.12, 0.52), TILE)
	return lantern


func make_sword_stone(pos: Vector3) -> Node3D:
	var stone := Node3D.new()
	stone.name = "剑冢石碑"
	stone.position = pos
	add_child(stone)
	_box(stone, Vector3(0, 0.62, 0), Vector3(0.72, 1.24, 0.41), Color("59636c"))
	var mark := _box(stone, Vector3(0, 0.73, 0.22), Vector3(0.07, 0.58, 0.04), Color("67c4c9"))
	mark.material_override = _mat(Color("67c4c9"), 1.4)
	return stone


func _add_vegetation() -> void:
	for coord in [[-18, -8], [-14, -9], [-7, -8], [-5, -4], [0, -8], [5, -12], [16, -13], [-18, 6], [-14, 8], [-6, 5], [1, 11], [5, 15], [15, 15], [18, 1]]:
		make_tree(Vector3(coord[0], 0, coord[1]), int(coord[0] + coord[1]) % 3 != 0)
	for coord in [[-19, 10], [-16, 12], [-3, 12], [2, 13], [14, -4], [17, -5], [19, -9]]:
		make_bamboo(Vector3(coord[0], 0, coord[1]))


func _add_landmarks() -> void:
	for coord in [[-8, -1], [-3, -1], [1, -4], [5, -6], [9, -8], [3, 4], [6, 8]]:
		make_lantern(Vector3(coord[0], 0, coord[1]))
	for coord in [[-12, 11], [-10, 13], [-8, 11.5]]:
		make_sword_stone(Vector3(coord[0], 0, coord[1]))
	var gate := Node3D.new()
	gate.name = "云梦山门"
	gate.position = Vector3(6, 0, -5.8)
	add_child(gate)
	_box(gate, Vector3(-1.1, 1.0, 0), Vector3(0.20, 2.0, 0.22), WOOD)
	_box(gate, Vector3(1.1, 1.0, 0), Vector3(0.20, 2.0, 0.22), WOOD)
	_box(gate, Vector3(0, 1.95, 0), Vector3(2.7, 0.24, 0.40), TILE)


func place_editor_item(kind: String, position_value: Vector3) -> void:
	var instance: Node3D
	match kind:
		"桃花树": instance = make_tree(position_value)
		"竹林": instance = make_bamboo(position_value)
		"石灯": instance = make_lantern(position_value)
		"民居": instance = make_house(position_value, 0.75)
		"剑碑": instance = make_sword_stone(position_value)
		_: instance = make_tree(position_value, false)
	instance.set_meta("editor_kind", kind)
	editor_items.append(instance)


func save_edits() -> void:
	var saved: Array = []
	for item in editor_items:
		if is_instance_valid(item):
			saved.append({"kind": item.get_meta("editor_kind"), "position": [item.position.x, item.position.y, item.position.z]})
	var file := FileAccess.open("user://jianxian_map_edits.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(saved, "  "))


func load_edits() -> void:
	if not FileAccess.file_exists("user://jianxian_map_edits.json"):
		return
	var entries = JSON.parse_string(FileAccess.get_file_as_string("user://jianxian_map_edits.json"))
	if entries is not Array:
		return
	for entry in entries:
		var p: Array = entry.get("position", [0, 0, 0])
		place_editor_item(str(entry.get("kind", "桃花树")), Vector3(float(p[0]), float(p[1]), float(p[2])))
