## Template: Node2D level with an "Actors" container for instanced scenes.
extends RefCounted

static func build(node_name: String, _type: String) -> Node:
	var root := Node2D.new()
	root.name = node_name
	var actors := Node2D.new()
	actors.name = "Actors"
	root.add_child(actors)
	return root
