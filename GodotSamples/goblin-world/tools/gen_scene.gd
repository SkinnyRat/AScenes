## Scene generator. Never hand-write .tscn; use this.
## godot --headless --path . --script res://tools/gen_scene.gd -- KEY=VALUE ...
## Keys: out=res://scenes/x.tscn (required)  name=Root  template=actor2d|level2d|actor3d|level3d|ui|empty
##       type=Node2D (root class when template=empty)  script=res://scripts/x.gd
##       add=Class|Name|ParentPath   inst=res://scenes/y.tscn|Name|ParentPath
##       set=NodePath|property|value   (NodePath "." = root; Godot syntax: Vector2(1,2), true, 3.5, "text")
extends SceneTree

const Args := preload("res://tools/args.gd")
const TEMPLATES := {
	"actor2d": preload("res://tools/templates/actor2d.gd"),
	"level2d": preload("res://tools/templates/level2d.gd"),
	"actor3d": preload("res://tools/templates/actor3d.gd"),
	"level3d": preload("res://tools/templates/level3d.gd"),
	"ui": preload("res://tools/templates/ui.gd"),
	"empty": preload("res://tools/templates/empty.gd"),
}

var _root: Node

func _init() -> void:
	var err := _build(Args.parse(OS.get_cmdline_user_args()))
	if _root != null:
		_root.free()
	if err != "":
		printerr("ERROR: gen_scene: ", err)
		quit(1)
	else:
		quit(0)

func _build(a: Dictionary) -> String:
	var out: String = Args.one(a, "out")
	if not out.begins_with("res://") or not out.ends_with(".tscn"):
		return "out=res://....tscn is required"
	var tname := Args.one(a, "template", "empty")
	if not TEMPLATES.has(tname):
		return "unknown template '%s'. options: %s" % [tname, ", ".join(TEMPLATES.keys())]
	var root: Node = TEMPLATES[tname].build(Args.one(a, "name", out.get_file().get_basename().to_pascal_case()), Args.one(a, "type", "Node"))
	if root == null:
		return "template failed (bad type=?)"
	_root = root
	var sp := Args.one(a, "script")
	if sp != "":
		var s := load(sp) as Script
		if s == null:
			return "cannot load script " + sp
		root.set_script(s)
	for spec: String in Args.all(a, "add"):
		var p := spec.split("|")
		if p.size() < 2 or not ClassDB.can_instantiate(p[0]) or not ClassDB.is_parent_class(p[0], "Node"):
			return "add needs Class|Name[|Parent] with a Node class: " + spec
		var n: Node = ClassDB.instantiate(p[0])
		n.name = p[1]
		var par := _parent(root, p[2] if p.size() > 2 else ".")
		if par == null:
			return "no parent node in: " + spec
		par.add_child(n)
	for spec: String in Args.all(a, "inst"):
		var p := spec.split("|")
		var ps := load(p[0]) as PackedScene
		if ps == null:
			return "inst: cannot load " + p[0]
		var n := ps.instantiate()
		if p.size() > 1 and p[1] != "":
			n.name = p[1]
		var par := _parent(root, p[2] if p.size() > 2 else ".")
		if par == null:
			return "no parent node in: " + spec
		par.add_child(n)
	_set_owners(root, root)
	for spec: String in Args.all(a, "set"):
		var p := spec.split("|", true, 2)
		if p.size() < 3:
			return "set needs NodePath|property|value: " + spec
		var target := _parent(root, p[0])
		if target == null:
			return "set: no node '%s'" % p[0]
		var e := Args.set_prop(target, p[1], p[2])
		if e != "":
			return e
	var packed := PackedScene.new()
	if packed.pack(root) != OK:
		return "pack failed"
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	var serr := ResourceSaver.save(packed, out)
	if serr != OK:
		return "save failed: " + error_string(serr)
	print("GEN OK ", out)
	return ""

func _parent(root: Node, path: String) -> Node:
	return root if path == "." else root.get_node_or_null(path)

func _set_owners(n: Node, root: Node) -> void:
	for c in n.get_children():
		c.owner = root
		if c.scene_file_path == "":
			_set_owners(c, root)
