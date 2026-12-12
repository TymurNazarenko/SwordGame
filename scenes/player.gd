extends RigidBody2D

@onready var hand: PinJoint2D = $Hand
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var walk_speed := 100.0
@export var ground_acceleration := 9000.0
@export var air_acceleration := 1100.0
@export var ground_friction := 1100.0

var weapons = [
	preload("res://scenes/sword.tscn"),
]

var current_weapon: RigidBody2D
@export var equip_weapon_cooldown_ms := 750
var last_weapon_equip_time: int

func can_equip_weapon(index: int) -> bool:
	return 0 <= index and index < weapons.size()

func equip_weapon(index: int) -> void:
	if not can_equip_weapon(index):
		return
	
	if is_instance_valid(current_weapon):
		current_weapon.queue_free()
	
	current_weapon = weapons[index].instantiate() as RigidBody2D
	get_tree().current_scene.add_child(current_weapon)
	
	current_weapon.global_position = hand.global_position
	hand.node_a = NodePath("..")
	hand.node_b = hand.get_path_to(current_weapon)

func equip_weapon_with_cooldown(index: int) -> void:
	if not can_equip_weapon(index):
		return
	
	var now := Time.get_ticks_msec()
	if last_weapon_equip_time and now - last_weapon_equip_time < equip_weapon_cooldown_ms:
		return
	equip_weapon(index)
	last_weapon_equip_time = now

func _ready() -> void:
	equip_weapon.call_deferred(0)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("weapon_1"):
		equip_weapon_with_cooldown(0)

var on_ground := false
func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	on_ground = false
	for i in state.get_contact_count():
		if state.get_contact_local_normal(i).dot(Vector2.UP) > 0.7:
			on_ground = true

func player_move_physics_process(delta: float) -> void:
	var move_direction := Input.get_axis("move_left", "move_right")
	
	if move_direction == 0.0:
		if on_ground:
			linear_velocity.x = move_toward(linear_velocity.x, 0.0, ground_friction * delta)
		return
	
	sprite.flip_h = move_direction != 1
	
	if on_ground:
		linear_velocity.x = move_toward(linear_velocity.x, move_direction * walk_speed, ground_acceleration * delta)
	else:
		linear_velocity.x = move_toward(linear_velocity.x, move_direction * walk_speed, air_acceleration * delta)

func player_swing_weapon_physics_process(delta: float) -> void:
	if not is_instance_valid(current_weapon):
		return
	var swing_direction := Input.get_axis("swing_left", "swing_right")
	current_weapon.swing(swing_direction)
	var dash_swing_direction := Input.get_axis("dash_swing_left", "dash_swing_right")
	current_weapon.dash_swing_with_cooldown(dash_swing_direction)

func _physics_process(delta: float) -> void:
	player_swing_weapon_physics_process(delta)
	player_move_physics_process(delta)
