## Template: full-rect Control with a centered "Label".
extends RefCounted

static func build(node_name: String, _type: String) -> Node:
	var root := Control.new()
	root.name = node_name
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var label := Label.new()
	label.name = "Label"
	label.text = node_name
	label.set_anchors_preset(Control.PRESET_CENTER)
	root.add_child(label)
	return root
