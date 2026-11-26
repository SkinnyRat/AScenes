## Template: single root node of any Node class (type=).
extends RefCounted

static func build(node_name: String, type: String) -> Node:
	if not ClassDB.can_instantiate(type) or not ClassDB.is_parent_class(type, "Node"):
		return null
	var root: Node = ClassDB.instantiate(type)
	root.name = node_name
	return root
