## Template: Node3D level with Floor (20x20), Camera3D, DirectionalLight3D and an "Actors" container.
extends RefCounted

static func build(node_name: String, _type: String) -> Node:
	var root := Node3D.new()
	root.name = node_name
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.name = "Floor"
	var plane := PlaneMesh.new()
	plane.size = Vector2(20, 20)
	floor_mesh.mesh = plane
	floor_mesh.position = Vector3(0, -0.5, 0)
	root.add_child(floor_mesh)
	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.position = Vector3(0, 8, 8)
	cam.rotation_degrees = Vector3(-45, 0, 0)
	root.add_child(cam)
	var light := DirectionalLight3D.new()
	light.name = "DirectionalLight3D"
	light.rotation_degrees = Vector3(-50, -30, 0)
	root.add_child(light)
	var actors := Node3D.new()
	actors.name = "Actors"
	root.add_child(actors)
	return root
