extends Node2D

@onready var hand: PinJoint2D = $Hand
@onready var knight: RigidBody2D = $Knight

@export var swing_speed := 6.0   # radians per second
@export var move_speed := 100.0
@export var move_force := 2500.0

var weapons = [
	preload("res://scenes/sword.tscn"),
]

var current_weapon: Node2D

func equip_weapon(index: int):
	if index < 0 or index >= weapons.size():
		return
	
	# Remove the currently equipped weapon
	if current_weapon:
		current_weapon.queue_free()
	
	# Instance the new weapon
	current_weapon = weapons[index].instantiate()
	add_child(current_weapon)
	
	# Attach it to the player's hand
	current_weapon.global_position = hand.global_position
	hand.node_b = hand.get_path_to(current_weapon)

func _ready():
	equip_weapon(0)
	hand.motor_enabled = true

func _input(event):
	if event.is_action_pressed("weapon_1"):
		equip_weapon(0)



func _physics_process(_delta):
	var swing := Input.get_axis("swing_left", "swing_right")
	hand.motor_target_velocity = swing * swing_speed

	var move := Input.get_axis("move_left", "move_right")
	if move != 0 and knight.linear_velocity.x * move < move_speed:
		knight.apply_central_force(Vector2(move * move_force, 0))
