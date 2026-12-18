extends CharacterBody3D

@export var acceleration := 26.0
@export var reverse_acceleration := 12.0
@export var max_speed := 58.0
@export var brake_power := 40.0
@export var steering_rate := 1.7
@export var drag := 6.5

var current_speed := 0.0
var steer_input := 0.0
var throttle_input := false
var brake_input := false
var handbrake_input := false

func set_drive_input(gas: bool, brake: bool, steer: float, handbrake: bool) -> void:
	throttle_input = gas
	brake_input = brake
	steer_input = steer
	handbrake_input = handbrake

func _physics_process(delta: float) -> void:
	if throttle_input:
		current_speed = move_toward(current_speed, max_speed, acceleration * delta)
	elif brake_input:
		if current_speed > 1.0:
			current_speed = move_toward(current_speed, 0.0, brake_power * delta)
		else:
			current_speed = move_toward(current_speed, -max_speed * 0.25, reverse_acceleration * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, drag * delta)

	var speed_factor := clampf(absf(current_speed) / 14.0, 0.0, 1.0)
	var reverse_sign := 1.0 if current_speed >= 0.0 else -1.0
	var steering := steering_rate * (0.3 + speed_factor * 0.7)
	if handbrake_input:
		steering *= 1.45
		current_speed = move_toward(current_speed, 0.0, 8.0 * delta)
	rotation.y -= steer_input * steering * reverse_sign * delta

	var forward := -global_transform.basis.z
	velocity.x = forward.x * current_speed
	velocity.z = forward.z * current_speed
	velocity.y -= 24.0 * delta
	move_and_slide()
