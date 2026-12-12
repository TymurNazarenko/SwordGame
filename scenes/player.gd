extends RigidBody2D

@onready var hand: PinJoint2D = $Hand

@export var walk_speed := 100.0
@export var ground_acceleration := 9000.0
@export var air_acceleration := 1100.0
@export var ground_friction := 1100.0

var weapons = [
	preload("res://scenes/sword.tscn"),
]

var current_weapon: RigidBody2D

func _ready() -> void:
	equip_weapon.call_deferred(0)

func equip_weapon(index: int) -> void:
	if index < 0 or index >= weapons.size():
		return
	
	if is_instance_valid(current_weapon):
		current_weapon.queue_free()
	
	current_weapon = weapons[index].instantiate() as RigidBody2D
	get_tree().current_scene.add_child(current_weapon)
	
	current_weapon.global_position = hand.global_position
	hand.node_a = NodePath("..")
	hand.node_b = hand.get_path_to(current_weapon)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("weapon_1"):
		equip_weapon(0)

var on_ground := false
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	on_ground = false
	for i in state.get_contact_count():
		if state.get_contact_local_normal(i).dot(Vector2.UP) > 0.7:
			on_ground = true

func player_move_physics_process(delta: float) -> void:
	var move_direction := Input.get_axis("move_left", "move_right")
	
	if not move_direction:
		if on_ground:
			linear_velocity.x = move_toward(linear_velocity.x, 0.0, ground_friction * delta)
		return
	
	if on_ground:
		linear_velocity.x = move_toward(linear_velocity.x, move_direction * walk_speed, ground_acceleration * delta)
	else:
		linear_velocity.x = move_toward(linear_velocity.x, move_direction * walk_speed, air_acceleration * delta)

func player_swing_weapon_physics_process(delta: float) -> void:
	if not is_instance_valid(current_weapon):
		return
	var swing_direction := Input.get_axis("swing_left", "swing_right")
	current_weapon.swing(swing_direction, delta)
	var dash_swing_direction := Input.get_axis("dash_swing_left", "dash_swing_right")
	current_weapon.dash_swing_with_cooldown(dash_swing_direction)

func _physics_process(delta: float) -> void:
	player_swing_weapon_physics_process(delta)
	player_move_physics_process(delta)
