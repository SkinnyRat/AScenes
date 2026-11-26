## Template: CharacterBody3D + MeshInstance3D (1m box) + CollisionShape3D (1m box).
extends RefCounted

static func build(node_name: String, _type: String) -> Node:
	var root := CharacterBody3D.new()
	root.name = node_name
	root.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var mesh := MeshInstance3D.new()
	mesh.name = "MeshInstance3D"
	mesh.mesh = BoxMesh.new()
	root.add_child(mesh)
	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	col.shape = BoxShape3D.new()
	root.add_child(col)
	return root
