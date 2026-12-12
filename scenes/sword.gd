extends RigidBody2D

@export var swing_rpm := 75.0
@export var swing_max_torque := 1000000.0

@export var dash_swing_rpm := 180.0
@export var dash_swing_max_torque := 2500000.0
@export var dash_swing_cooldown_ms := 1500

var lastDashSwing: int

func _swing(dir, target_rpm, max_torque):
	var state := PhysicsServer2D.body_get_direct_state(get_rid())
	# How much speed we can still gain in the direction of the swing
	var target_angular_velocity = target_rpm * TAU / 60.0
	var velocity_left := maxf(target_angular_velocity - angular_velocity*dir, 0.0)
	# Torque that would add exactly that much velocity in one tick
	var torque_needed := velocity_left / (state.inverse_inertia * get_physics_process_delta_time())
	apply_torque(dir * minf(torque_needed, max_torque))

func swing(direction: float, delta: float) -> void:
	var dir := signf(direction)
	
	if dir == 0.0:
		gravity_scale = 1.0
		return
	else:
		gravity_scale = 0.0 # Gravity makes swinging worse so we disable it while swinging
	
	_swing(dir, swing_rpm, swing_max_torque)

func dash_swing(dir: float) -> void:
	_swing(dir, dash_swing_rpm, dash_swing_max_torque)
	# TODO visual effect

func dash_swing_with_cooldown(direction: float) -> void:
	var dir := signf(direction)
	if dir == 0.0:
		return
	
	var now := Time.get_ticks_msec()
	
	# Cooldown
	if lastDashSwing and now - lastDashSwing < dash_swing_cooldown_ms:
		return
	
	dash_swing(dir)
	
	lastDashSwing = now
