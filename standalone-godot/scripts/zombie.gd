extends CharacterBody3D
class_name BasicZombie

signal died

@export var max_health := 90.0
@export var move_speed := 2.8
@export var attack_damage := 8.0
@export var attack_range := 1.55
@export var attack_cooldown := 1.2

var health := 90.0
var target: Node3D
var attack_timer := 0.0
var gravity := 18.0
var dead := false

func _ready() -> void:
    health = max_health
    _build_visuals()

func _build_visuals() -> void:
    var body := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.43
    mesh.height = 1.75
    body.mesh = mesh
    body.position.y = 0.88
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.31, 0.39, 0.27)
    body.material_override = mat
    add_child(body)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.4
    shape.height = 1.7
    collision.shape = shape
    add_child(collision)

func _physics_process(delta: float) -> void:
    if dead or not is_instance_valid(target):
        return
    attack_timer = maxf(0.0, attack_timer - delta)
    var to_target := target.global_position - global_position
    to_target.y = 0.0
    var distance := to_target.length()
    if distance > attack_range:
        var direction := to_target.normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 4.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 4.0 * delta)
        if attack_timer <= 0.0 and target.has_method("take_damage"):
            target.take_damage(attack_damage)
            attack_timer = attack_cooldown
    if not is_on_floor():
        velocity.y -= gravity * delta
    move_and_slide()

func take_damage(amount: float) -> void:
    if dead:
        return
    health -= amount
    if health <= 0.0:
        dead = true
        died.emit()
        queue_free()
