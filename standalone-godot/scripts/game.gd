extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ZOMBIE_SCRIPT = preload("res://scripts/zombie.gd")

var player: Survivor
var hud: CanvasLayer
var wave := 0
var zombies_to_spawn := 0
var alive_zombies := 0
var spawn_timer := 0.0
var match_active := false
var kills := 0

func _ready() -> void:
    _configure_input()
    _build_world()
    _spawn_player()
    _build_hud()
    _start_wave()

func _configure_input() -> void:
    var keys := {
        "move_left": KEY_A, "move_right": KEY_D,
        "move_forward": KEY_W, "move_back": KEY_S,
        "reload": KEY_R
    }
    for action in keys:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var event := InputEventKey.new()
        event.physical_keycode = keys[action]
        InputMap.action_add_event(action, event)
    if not InputMap.has_action("fire"):
        InputMap.add_action("fire")
    var fire_event := InputEventMouseButton.new()
    fire_event.button_index = MOUSE_BUTTON_LEFT
    InputMap.action_add_event("fire", fire_event)

func _build_world() -> void:
    var environment := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.59, 0.52)
    env.ambient_light_energy = 0.65
    environment.environment = env
    add_child(environment)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 1.15
    add_child(sun)
    _add_box("Ground", Vector3(0, -0.5, 0), Vector3(100, 1, 100), Color(0.22, 0.25, 0.21), true)
    _add_box("NorthWall", Vector3(0, 2, -48), Vector3(100, 4, 1), Color(0.28, 0.29, 0.26), true)
    _add_box("SouthWall", Vector3(0, 2, 48), Vector3(100, 4, 1), Color(0.28, 0.29, 0.26), true)
    _add_box("EastWall", Vector3(48, 2, 0), Vector3(1, 4, 100), Color(0.28, 0.29, 0.26), true)
    _add_box("WestWall", Vector3(-48, 2, 0), Vector3(1, 4, 100), Color(0.28, 0.29, 0.26), true)
    for i in range(12):
        var x := float((i % 4) * 18 - 27)
        var z := float((i / 4) * 20 - 20)
        if absf(x) < 8.0 and absf(z) < 8.0:
            continue
        _add_box("Ruin_%02d" % i, Vector3(x, 1.4, z), Vector3(5, 2.8, 5), Color(0.34, 0.34, 0.30), true)

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color, solid: bool) -> void:
    var root := StaticBody3D.new() if solid else Node3D.new()
    root.name = label
    root.position = pos
    add_child(root)
    var mesh_instance := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh_instance.mesh = box
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh_instance.material_override = material
    root.add_child(mesh_instance)
    if solid:
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        root.add_child(collision)

func _spawn_player() -> void:
    player = PLAYER_SCRIPT.new()
    player.name = "Survivor"
    player.position = Vector3(0, 1, 0)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.4
    shape.height = 1.8
    collision.shape = shape
    player.add_child(collision)
    var pivot := Node3D.new()
    pivot.name = "CameraPivot"
    pivot.position.y = 1.45
    player.add_child(pivot)
    var spring := SpringArm3D.new()
    spring.name = "SpringArm3D"
    spring.spring_length = 4.2
    pivot.add_child(spring)
    var camera := Camera3D.new()
    camera.name = "Camera3D"
    camera.current = true
    camera.position = Vector3(0, 0.2, 0)
    spring.add_child(camera)
    add_child(player)
    player.health_changed.connect(_on_health_changed)
    player.ammo_changed.connect(_on_ammo_changed)
    player.zombie_killed.connect(_on_player_kill)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(250, 110)
    hud.add_child(panel)
    var stack := VBoxContainer.new()
    panel.add_child(stack)
    for label_text in ["ZOMBIE SURVIVAL", "WAVE: 1", "HEALTH: 100", "AMMO: 30 / 120", "KILLS: 0"]:
        var label := Label.new()
        label.name = label_text.get_slice(":", 0).replace(" ", "")
        label.text = label_text
        stack.add_child(label)
    var reload_button := Button.new()
    reload_button.text = "RELOAD"
    reload_button.position = Vector2(18, 145)
    reload_button.pressed.connect(player.reload)
    hud.add_child(reload_button)
    var fire_button := Button.new()
    fire_button.text = "FIRE"
    fire_button.position = Vector2(1120, 570)
    fire_button.custom_minimum_size = Vector2(120, 80)
    fire_button.button_down.connect(func(): player.firing = true)
    fire_button.button_up.connect(func(): player.firing = false)
    hud.add_child(fire_button)
    var hint := Label.new()
    hint.name = "Hint"
    hint.text = "WASD move • Mouse look • Left click fire • R reload"
    hint.position = Vector2(18, 675)
    hud.add_child(hint)

func _process(delta: float) -> void:
    if not match_active:
        return
    spawn_timer -= delta
    if zombies_to_spawn > 0 and alive_zombies < 12 and spawn_timer <= 0.0:
        _spawn_zombie()
        zombies_to_spawn -= 1
        alive_zombies += 1
        spawn_timer = 0.65
    if zombies_to_spawn <= 0 and alive_zombies <= 0:
        match_active = false
        var hint := hud.get_node_or_null("Hint") as Label
        if hint:
            hint.text = "WAVE CLEARED — starting next wave..."
        await get_tree().create_timer(3.0).timeout
        _start_wave()

func _spawn_zombie() -> void:
    var zombie: BasicZombie = ZOMBIE_SCRIPT.new()
    var angle := randf() * TAU
    var distance := randf_range(22.0, 34.0)
    zombie.position = player.position + Vector3(cos(angle) * distance, 1.0, sin(angle) * distance)
    zombie.target = player
    zombie.max_health = 90.0 + float(wave - 1) * 12.0
    zombie.health = zombie.max_health
    zombie.move_speed = randf_range(2.4, 3.2) + float(wave - 1) * 0.08
    add_child(zombie)
    zombie.died.connect(_on_zombie_died)

func _on_zombie_died() -> void:
    alive_zombies = maxi(0, alive_zombies - 1)
    kills += 1
    _set_label("KILLS", "KILLS: %d" % kills)

func _on_player_kill() -> void:
    pass

func _on_health_changed(value: float) -> void:
    _set_label("HEALTH", "HEALTH: %d" % int(value))

func _on_ammo_changed(current: int, reserve: int) -> void:
    _set_label("AMMO", "AMMO: %d / %d" % [current, reserve])

func _set_label(node_name: String, value: String) -> void:
    var label := hud.find_child(node_name, true, false) as Label
    if label:
        label.text = value

func _start_wave() -> void:
    wave += 1
    zombies_to_spawn = mini(12 + wave * 4, 40)
    alive_zombies = 0
    spawn_timer = 1.0
    match_active = true
    _set_label("WAVE", "WAVE %d" % wave)
    var hint := hud.get_node_or_null("Hint") as Label
    if hint:
        hint.text = "Survive the horde. Zombies remaining: %d" % zombies_to_spawn
