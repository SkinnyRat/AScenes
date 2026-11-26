# Goblin World (Godot 4.7, GDScript, 3D)

## Rules
- NEVER write or edit `.tscn`/`.tres` by hand. Generate them with `tools/gen_scene.gd` / `tools/gen_resource.gd`. To change one, re-run the generator with the same `out=`.
- Write only `.gd` files. Static typing everywhere. Tabs for indent. snake_case files/vars, PascalCase nodes.
- After every change run `make check`. Fix the FIRST error shown, rerun. Do not guess at fixes for errors you can't see.

## Layout
- `scripts/` gameplay `.gd` (one script per scene, same base name)
- `scenes/` generated `.tscn` (`main.tscn` is the main scene)
- `resources/` generated `.tres`
- `tools/` generators, `templates/` (actor3d, level3d, actor2d, level2d, ui, empty), `smoke.gd`

## Commands
- `make check` = import + script check-only + runtime smoke test
- `make examples` rebuilds player/main scenes
- Scene (args are KEY=VALUE; quote any arg with `|` or `()`):
  `godot --headless --path . --script res://tools/gen_scene.gd -- template=actor3d name=Player out=res://scenes/player.tscn script=res://scripts/player.gd`
  - extra keys: `'add=Class|Name|Parent'` `'inst=res://scenes/x.tscn|Name|Parent'` `'set=NodePath|prop|Vector3(1,2,3)'` (`.` = root)
- Resource:
  `godot --headless --path . --script res://tools/gen_resource.gd -- class=BoxShape3D out=res://resources/box.tres 'set=size|Vector3(2,2,2)'`
- Generators print `GEN OK <path>` or `ERROR: ...`. Use your Godot path (see `local.mk`).

## Example 1: scripts/player.gd (attached to Player scene)
```gdscript
extends CharacterBody3D

@export var speed: float = 5.0

func _physics_process(_delta: float) -> void:
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = Vector3(input.x, 0.0, input.y) * speed
	move_and_slide()
```

## Example 2: scripts/coin.gd (generate: template=empty type=Area3D, then `'add=CollisionShape3D|Shape'`)
```gdscript
extends Area3D

signal collected(value: int)
@export var value: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		collected.emit(value)
		queue_free()
```
Smoke test (`tools/smoke.gd`) loads the main scene and, if a node named `Player` exists, requires it to move right on `ui_right`.
