extends CharacterBody3D

signal attack_requested(origin: Vector3, empowered: bool)

const WALK_SPEED := 5.2
const GRAVITY := 18.0

var joystick
var animator: AnimationPlayer
var attack_cooldown: float = 0.0
var model: Node3D
var camera_yaw: float = deg_to_rad(40.0)


func _ready() -> void:
	name = "沈惊鸿"
	add_to_group("player")
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.80
	shape.shape = capsule
	shape.position.y = 0.92
	add_child(shape)
	var packed = load("res://assets/models/shen_jinghong.glb")
	if packed is PackedScene:
		model = packed.instantiate()
		model.scale = Vector3.ONE * 0.77
		model.position.y = 0.065
		add_child(model)
		animator = model.find_child("AnimationPlayer", true, false)
	else:
		var fallback := MeshInstance3D.new()
		fallback.mesh = CapsuleMesh.new()
		fallback.position.y = 1.0
		add_child(fallback)
	_play_animation("Idle")


func _physics_process(delta: float) -> void:
	attack_cooldown = max(0.0, attack_cooldown - delta)
	var raw := Vector2.ZERO
	if joystick:
		raw = joystick.direction
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		raw.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		raw.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		raw.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		raw.y += 1.0
	var camera_forward := Vector3(-sin(camera_yaw), 0.0, -cos(camera_yaw))
	var camera_right := Vector3(cos(camera_yaw), 0.0, -sin(camera_yaw))
	var camera_relative := (camera_right * raw.x + camera_forward * -raw.y).normalized()
	velocity.x = camera_relative.x * WALK_SPEED * min(raw.length(), 1.0)
	velocity.z = camera_relative.z * WALK_SPEED * min(raw.length(), 1.0)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	move_and_slide()
	global_position.x = clamp(global_position.x, -22.0, 22.0)
	global_position.z = clamp(global_position.z, -17.0, 17.0)
	if raw.length() > 0.08:
		rotation.y = lerp_angle(rotation.y, atan2(camera_relative.x, camera_relative.z), delta * 11.0)
		if attack_cooldown < 0.18:
			_play_animation("Walk")
	elif attack_cooldown <= 0.0:
		_play_animation("Idle")


func perform_attack(empowered: bool = false) -> void:
	if attack_cooldown > 0.0:
		return
	if empowered and not GameState.use_resonance():
		return
	attack_cooldown = 0.55 if not empowered else 0.85
	_play_animation("Sword Slash")
	attack_requested.emit(global_position, empowered)


func _play_animation(keyword: String) -> void:
	if animator == null:
		return
	for clip in animator.get_animation_list():
		if keyword in clip:
			if animator.current_animation != clip:
				animator.play(clip, 0.12)
			return
