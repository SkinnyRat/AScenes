## Runtime smoke test: load main scene, run ~10 physics ticks, press ui_right,
## and if a node named "Player" exists, require that it moved.
extends SceneTree

var _ticks := 0
var _frames := 0
var _player: Node  # Node2D or Node3D
var _start := 0.0

func _x() -> float:
	return _player.get("position").x

func _initialize() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var packed := load(path) as PackedScene
	if packed == null:
		_fail("cannot load main scene '%s' (set application/run/main_scene)" % path)
		return
	var main := packed.instantiate()
	root.add_child(main)
	_player = main.find_child("Player", true, false)
	if _player != null:
		_start = _x()
		Input.action_press("ui_right")
	physics_frame.connect(func() -> void: _ticks += 1)

func _process(_delta: float) -> bool:
	_frames += 1
	if _ticks < 10 and _frames < 600:
		return false
	if _player != null and _x() <= _start:
		_fail("Player did not move right (x %s -> %s)" % [_start, _x()])
		return true
	print("SMOKE OK ticks=%d" % _ticks)
	quit(0)
	return true

func _fail(msg: String) -> void:
	printerr("ERROR: smoke: ", msg)
	quit(1)
