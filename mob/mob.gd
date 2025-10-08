extends RigidBody3D

signal died
signal update_score

var health = 3
var speed = randf_range(2.0, 4.0)

@onready var bat_model: Node3D = %bat_model
@onready var timer: Timer = %Timer

@onready var hurtsound: AudioStreamPlayer3D = %Hurtsound
@onready var k_osound: AudioStreamPlayer3D = %KOsound
@onready var attack_area: Area3D = %AttackArea

@onready var player: Node = null

@export var damage = 10
@export var attack_cooldown = 1.0  
var can_attack = true

func _ready():
	player = get_tree().get_root().get_node("Game/Player")
	attack_area.body_entered.connect(_on_attack_area_body_entered)

func _on_attack_area_body_entered(body):
	if can_attack and body and body.has_method("take_damage_from_mob"):
		body.take_damage_from_mob(damage)
		can_attack = false
		timer.start(attack_cooldown)

func _physics_process(delta):
	var direction = global_position.direction_to(player.global_position)
	direction.y = 0.0
	linear_velocity = direction * speed
	
	var target = player.global_position
	target.y = bat_model.global_position.y
	bat_model.look_at(target, Vector3.UP)
	bat_model.rotate_y(PI)

func take_damage():
	if health == 0:
		return
	
	bat_model.hurt()
	health -= 1
	hurtsound.play()
	
	if health == 0:
		set_physics_process(false)
		gravity_scale = 1.0
		var direction = -1.0 * global_position.direction_to(player.global_position)
		var random_upward_force = Vector3.UP * randf_range(1.0, 5.0)
		apply_central_impulse(direction * 10.0 + random_upward_force)
		timer.start()
		update_score.emit()
		k_osound.play()

func _on_timer_timeout() -> void:
	can_attack = true
	queue_free()
	died.emit()
