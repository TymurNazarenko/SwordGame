@tool
extends Sprite2D

func _enter_tree():
	update_offset()

func _process(_delta):
	update_offset()

func update_offset():
	if texture:
		offset = Vector2(-texture.get_width() / 2.0, -texture.get_height())
