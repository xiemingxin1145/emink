extends CharacterBody3D

signal defeated(enemy: Node3D)

var health: int = 45
var home_position := Vector3.ZERO
var player: CharacterBody3D
var hit_cooldown: float = 0.0
var wander_time: float = 0.0
var core_mesh: MeshInstance3D


func _ready() -> void:
	add_to_group("enemies")
	home_position = global_position
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.43
	collision.position.y = 0.52
	collision.shape = shape
	add_child(collision)
	core_mesh = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.40
	sphere.height = 0.80
	core_mesh.mesh = sphere
	core_mesh.position.y = 0.62
	var shadow_material := StandardMaterial3D.new()
	shadow_material.albedo_color = Color("34263f")
	shadow_material.emission_enabled = true
	shadow_material.emission = Color("803866")
	shadow_material.emission_energy_multiplier = 0.40
	core_mesh.material_override = shadow_material
	add_child(core_mesh)
	for side in [-1.0, 1.0]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.055
		eye_mesh.height = 0.11
		eye.mesh = eye_mesh
		eye.position = Vector3(side * 0.14, 0.71, 0.34)
		var glow := StandardMaterial3D.new()
		glow.albedo_color = Color("f17d8a")
		glow.emission_enabled = true
		glow.emission = Color("ff536d")
		glow.emission_energy_multiplier = 1.4
		eye.material_override = glow
		add_child(eye)
	var title := Label3D.new()
	title.text = "噬渊邪影"
	title.font_size = 34
	title.pixel_size = 0.012
	title.modulate = Color("eea6af")
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title.position.y = 1.32
	add_child(title)


func _physics_process(delta: float) -> void:
	wander_time += delta
	hit_cooldown = max(0.0, hit_cooldown - delta)
	if core_mesh:
		core_mesh.position.y = 0.64 + sin(wander_time * 3.5) * 0.09
	if not player or not is_instance_valid(player):
		return
	var distance := global_position.distance_to(player.global_position)
	if distance < 6.3 and distance > 1.2:
		var direction := (player.global_position - global_position).normalized()
		velocity.x = direction.x * 2.05
		velocity.z = direction.z * 2.05
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 8.0)
	elif distance <= 1.2:
		velocity.x = 0.0
		velocity.z = 0.0
		if hit_cooldown <= 0.0:
			GameState.take_damage(7)
			hit_cooldown = 1.25
	else:
		velocity.x = sin(wander_time * 0.7) * 0.22
		velocity.z = cos(wander_time * 0.8) * 0.22
	if not is_on_floor():
		velocity.y -= 16.0 * delta
	move_and_slide()


func receive_damage(amount: int) -> void:
	health -= amount
	if core_mesh:
		var material := core_mesh.material_override as StandardMaterial3D
		material.emission_energy_multiplier = 2.0
		var tween := create_tween()
		tween.tween_property(material, "emission_energy_multiplier", 0.4, 0.26)
	if health <= 0:
		GameState.enemy_defeated()
		defeated.emit(self)
		queue_free()
