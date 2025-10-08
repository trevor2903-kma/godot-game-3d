extends Node3D

var player_score = 0

@onready var label: Label = %Label
@onready var game_timer: Timer = %GameTimer
@onready var time_label: Label = %TimeLabel
@onready var restart_button: Button = %RestartButton
@onready var health_bar: ProgressBar = %HealthBar
@onready var player: CharacterBody3D = %Player

func _ready():
	player.health_changed.connect(_on_player_health_changed)
	health_bar.max_value = player.max_health
	health_bar.value = player.health

func _on_player_health_changed(value):
	health_bar.value = value

func increase_score():
	player_score += 1
	label.text = "Score: " + str(player_score)

func do_poof(mob_global_position):
	const SMOKE_PUFF = preload("res://mob/smoke_puff/smoke_puff.tscn")
	var poof = SMOKE_PUFF.instantiate()
	add_child(poof)
	poof.global_position = mob_global_position

func _on_mob_spawner_3d_mob_spawned(mob):
	mob.update_score.connect(increase_score)
	mob.died.connect(func on_mob_died():
		do_poof(mob.global_position)
	)
	do_poof(mob.global_position)

func _on_killplane_body_entered(body: Node3D) -> void:
	get_tree().reload_current_scene.call_deferred()


func _on_game_timer_timeout() -> void:
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	time_label.text = "You won! Final Score: " + str(player_score)
	restart_button.visible = true  

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene.call_deferred()

func _process(delta):
	var remaining = game_timer.time_left
	time_label.text = "Time left: " + str(round(remaining))
