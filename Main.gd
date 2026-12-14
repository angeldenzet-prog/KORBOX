extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var speed = 7.0
var jump_force = 6.0
var gravity = 18.0

func _ready():
	create_world()
	create_player()
	create_ui()

func create_world():
	var ground = StaticBody3D.new()
	ground.name = "Ground"
	add_child(ground)

	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(100, 1, 100)
	mesh.mesh = box
	ground.add_child(mesh)

	var shape = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(100, 1, 100)
	shape.shape = box_shape
	ground.add_child(shape)

	ground.position.y = -0.5

func create_player():
	player = CharacterBody3D.new()
	player.name = "Player"
	add_child(player)
	player.position = Vector3(0, 3, 0)

	var body = MeshInstance3D.new()
	var capsule = CapsuleMesh.new()
	capsule.height = 2
	body.mesh = capsule
	player.add_child(body)

	var collision = CollisionShape3D.new()
	var capsule_shape = CapsuleShape3D.new()
	capsule_shape.height = 2
	collision.shape = capsule_shape
	player.add_child(collision)

	camera = Camera3D.new()
	camera.position = Vector3(0, 4, 8)
	camera.rotation_degrees = Vector3(-20, 0, 0)
	player.add_child(camera)
	camera.current = true

func _physics_process(delta):
	if player == null:
		return

	var direction = Vector3.ZERO

	if Input.is_key_pressed(KEY_W):
		direction.z -= 1
	if Input.is_key_pressed(KEY_S):
		direction.z += 1
	if Input.is_key_pressed(KEY_A):
		direction.x -= 1
	if Input.is_key_pressed(KEY_D):
		direction.x += 1

	direction = direction.normalized()
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed

	if not player.is_on_floor():
		player.velocity.y -= gravity * delta
	elif Input.is_key_pressed(KEY_SPACE):
		player.velocity.y = jump_force

	player.move_and_slide()

func create_ui():
	var ui = CanvasLayer.new()
	add_child(ui)

	var label = Label.new()
	label.text = "KORBOX  •  100 KRB"
	label.position = Vector2(20, 20)
	label.add_theme_font_size_override("font_size", 28)
	ui.add_child(label)
