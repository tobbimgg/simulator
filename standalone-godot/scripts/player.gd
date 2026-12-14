extends CharacterBody3D
class_name Survivor

signal health_changed(value: float)
signal ammo_changed(current: int, reserve: int)
signal zombie_killed

@export var move_speed := 5.2
@export var mouse_sensitivity := 0.0025
@export var max_health := 100.0
@export var weapon_damage := 34.0
@export var fire_interval := 0.22
@export var magazine_size := 30
@export var reload_seconds := 1.6

var health := 100.0
var ammo := 30
var reserve_ammo := 120
var gravity := 18.0
var fire_timer := 0.0
var is_reloading := false
var reload_timer := 0.0
var touch_move := Vector2.ZERO
var touch_look := Vector2.ZERO
var firing := false

@onready var pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

func _ready() -> void:
    health = max_health
    ammo = magazine_size
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _build_visuals()
    ammo_changed.emit(ammo, reserve_ammo)

func _build_visuals() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.9
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.22, 0.29, 0.24)
    body_mesh.material_override = material
    add_child(body_mesh)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        pivot.rotate_x(-event.relative.y * mouse_sensitivity)
        pivot.rotation.x = clamp(pivot.rotation.x, deg_to_rad(-45), deg_to_rad(35))
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func set_touch_move(value: Vector2) -> void:
    touch_move = value.limit_length(1.0)

func set_touch_look(value: Vector2) -> void:
    touch_look = value

func _physics_process(delta: float) -> void:
    if Input.is_action_just_pressed("reload"):
        reload()
    fire_timer = maxf(0.0, fire_timer - delta)
    if is_reloading:
        reload_timer -= delta
        if reload_timer <= 0.0:
            _finish_reload()
    if not is_on_floor():
        velocity.y -= gravity * delta
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if touch_move.length() > 0.08:
        input_dir = touch_move
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    move_and_slide()
    if touch_look.length() > 0.0:
        rotate_y(-touch_look.x * mouse_sensitivity * 7.0)
        pivot.rotate_x(-touch_look.y * mouse_sensitivity * 7.0)
        pivot.rotation.x = clamp(pivot.rotation.x, deg_to_rad(-45), deg_to_rad(35))
        touch_look = Vector2.ZERO
    if Input.is_action_pressed("fire") or firing:
        shoot()

func shoot() -> void:
    if fire_timer > 0.0 or is_reloading:
        return
    if ammo <= 0:
        reload()
        return
    fire_timer = fire_interval
    ammo -= 1
    ammo_changed.emit(ammo, reserve_ammo)
    var origin := camera.global_position
    var target := origin + (-camera.global_basis.z * 120.0)
    var query := PhysicsRayQueryParameters3D.create(origin, target)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit and hit.collider.has_method("take_damage"):
        hit.collider.take_damage(weapon_damage)
        if hit.collider.get("health") <= 0.0:
            zombie_killed.emit()

func reload() -> void:
    if is_reloading or ammo >= magazine_size or reserve_ammo <= 0:
        return
    is_reloading = true
    reload_timer = reload_seconds

func _finish_reload() -> void:
    var needed := magazine_size - ammo
    var loaded := mini(needed, reserve_ammo)
    ammo += loaded
    reserve_ammo -= loaded
    is_reloading = false
    ammo_changed.emit(ammo, reserve_ammo)

func take_damage(amount: float) -> void:
    health = maxf(0.0, health - amount)
    health_changed.emit(health)
    if health <= 0.0:
        get_tree().reload_current_scene()
