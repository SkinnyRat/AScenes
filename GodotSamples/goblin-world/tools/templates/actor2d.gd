## Template: top-down CharacterBody2D + Sprite2D (icon) + CollisionShape2D (64x64).
extends RefCounted

static func build(node_name: String, _type: String) -> Node:
	var root := CharacterBody2D.new()
	root.name = node_name
	root.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = load("res://icon.svg")
	sprite.scale = Vector2(0.5, 0.5)
	root.add_child(sprite)
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(64, 64)
	col.shape = shape
	root.add_child(col)
	return root
