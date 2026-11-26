## Resource generator. Never hand-write .tres; use this.
## godot --headless --path . --script res://tools/gen_resource.gd -- class=RectangleShape2D out=res://resources/box.tres set=size|Vector2(32,32)
## Keys: class=<Resource class> (required)  out=res://....tres (required)
##       script=res://scripts/my_resource.gd (custom Resource subclass; then class=Resource)
##       set=property|value (repeatable)
extends SceneTree

const Args := preload("res://tools/args.gd")

func _init() -> void:
	var err := _build(Args.parse(OS.get_cmdline_user_args()))
	if err != "":
		printerr("ERROR: gen_resource: ", err)
		quit(1)
	else:
		quit(0)

func _build(a: Dictionary) -> String:
	var cls := Args.one(a, "class")
	var out := Args.one(a, "out")
	if not out.begins_with("res://") or not out.ends_with(".tres"):
		return "out=res://....tres is required"
	if not ClassDB.can_instantiate(cls) or not ClassDB.is_parent_class(cls, "Resource"):
		return "class '%s' is not an instantiable Resource" % cls
	var r: Resource = ClassDB.instantiate(cls)
	var sp := Args.one(a, "script")
	if sp != "":
		var s := load(sp) as Script
		if s == null:
			return "cannot load script " + sp
		r.set_script(s)
	for spec: String in Args.all(a, "set"):
		var p := spec.split("|", true, 1)
		if p.size() < 2:
			return "set needs property|value: " + spec
		var e := Args.set_prop(r, p[0], p[1])
		if e != "":
			return e
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	var serr := ResourceSaver.save(r, out)
	if serr != OK:
		return "save failed: " + error_string(serr)
	print("GEN OK ", out)
	return ""
