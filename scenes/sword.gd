extends RigidBody2D

@export var swing_rpm := 75.0
@export var swing_max_torque := 1000000.0

@export var dash_swing_rpm := 240.0
@export var dash_swing_max_torque := 5000000.0
@export var dash_swing_cooldown_ms := 1500

var last_dash_swing_time: int

func _is_physics_ready() -> bool:
	var state := PhysicsServer2D.body_get_direct_state(get_rid())
	return state != null and state.inverse_inertia > 0.0

func _can_swing() -> bool:
	return _is_physics_ready()

func _swing(dir, target_rpm, max_torque):
	if not _can_swing():
		return
	
	var state := PhysicsServer2D.body_get_direct_state(get_rid())
	# How much speed we can still gain in the direction of the swing
	var target_angular_velocity = target_rpm * TAU / 60.0
	var velocity_left := maxf(target_angular_velocity - angular_velocity*dir, 0.0)
	# Torque that would add exactly that much velocity in one tick
	var delta := get_physics_process_delta_time()
	var torque_needed := velocity_left / (state.inverse_inertia * delta)
	apply_torque(dir * minf(torque_needed, max_torque))

func swing(dir: float) -> void:
	if not _can_swing():
		return
	
	if dir == 0.0:
		gravity_scale = 1.0
		return
	else:
		gravity_scale = 0.0 # Gravity makes swinging worse so we disable it while swinging
	
	_swing(dir, swing_rpm, swing_max_torque)

func can_dash_swing(dir: float) -> bool:
	return dir != 0.0

func dash_swing(dir: float) -> void:
	if not can_dash_swing(dir):
		return
	
	_swing(dir, dash_swing_rpm, dash_swing_max_torque)
	# TODO visual effect
	print("Dash swing!")

func dash_swing_with_cooldown(dir: float) -> void:
	if not can_dash_swing(dir):
		return
	
	var now := Time.get_ticks_msec()
	if last_dash_swing_time and now - last_dash_swing_time < dash_swing_cooldown_ms:
		return
	dash_swing(dir)
	last_dash_swing_time = now
