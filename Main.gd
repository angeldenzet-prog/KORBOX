extends Node3D

var player: CharacterBody3D
var camera: Camera3D

var speed = 7.0
var jump_force = 7.0
var gravity = 18.0

var forward = false
var back = false
var left = false
var right = false
var jump = false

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

    var material = StandardMaterial3D.new()
    material.albedo_color = Color(0.2, 0.7, 0.3)
    mesh.material_override = material

    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = Vector3(100, 1, 100)
    collision.shape = shape
    ground.add_child(collision)

    ground.position.y = -0.5

func create_player():
    player = CharacterBody3D.new()
    player.name = "Player"
    add_child(player)
    player.position = Vector3(0, 3, 0)

    var body = MeshInstance3D.new()
    var box = BoxMesh.new()
    box.size = Vector3(1, 2, 1)
    body.mesh = box
    player.add_child(body)

    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = Vector3(1, 2, 1)
    collision.shape = shape
    player.add_child(collision)

    camera = Camera3D.new()
    camera.position = Vector3(0, 4, 8)
    camera.rotation_degrees = Vector3(-20, 0, 0)
    player.add_child(camera)
    camera.current = true

func _physics_process(delta):
    var direction = Vector3.ZERO

    if forward or Input.is_key_pressed(KEY_W):
        direction.z -= 1
    if back or Input.is_key_pressed(KEY_S):
        direction.z += 1
    if left or Input.is_key_pressed(KEY_A):
        direction.x -= 1
    if right or Input.is_key_pressed(KEY_D):
        direction.x += 1

    direction = direction.normalized()

    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed

    if not player.is_on_floor():
        player.velocity.y -= gravity * delta
    elif jump or Input.is_key_pressed(KEY_SPACE):
        player.velocity.y = jump_force

    player.move_and_slide()

func set_control(action, value):
    match action:
        "forward": forward = value
        "back": back = value
        "left": left = value
        "right": right = value
        "jump": jump = value

func add_control(ui, text_value, position_value, action):
    var button = Button.new()
    button.text = text_value
    button.position = position_value
    button.size = Vector2(75, 65)
    button.add_theme_font_size_override("font_size", 24)
    ui.add_child(button)

    button.button_down.connect(func(): set_control(action, true))
    button.button_up.connect(func(): set_control(action, false))

func create_ui():
    var ui = CanvasLayer.new()
    add_child(ui)

    var label = Label.new()
    label.text = "KORBOX  •  100 KRB"
    label.position = Vector2(20, 20)
    label.add_theme_font_size_override("font_size", 26)
    ui.add_child(label)

    add_control(ui, "↑", Vector2(100, 430), "forward")
    add_control(ui, "↓", Vector2(100, 560), "back")
    add_control(ui, "←", Vector2(20, 495), "left")
    add_control(ui, "→", Vector2(180, 495), "right")
    add_control(ui, "JUMP", Vector2(300, 495), "jump")
