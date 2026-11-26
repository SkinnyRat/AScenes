# Set the engine once in local.mk (git-ignored), e.g.:  GODOT = C:/Users/User/Documents/Godot/Godot_v4.7.2-stable_win64_console.exe
# or per run: make check GODOT=/path/to/godot
-include local.mk
GODOT ?= godot
G := "$(subst \,/,$(GODOT))" --headless --path .
SCRIPTS := $(wildcard scripts/*.gd scripts/*/*.gd tools/*.gd tools/templates/*.gd)

.PHONY: check import lint smoke examples

check: import lint smoke
	@echo "CHECK OK"

import:
	@sh tools/run.sh import $(G) --import

lint:
	@fail=0; for f in $(SCRIPTS); do QUIET=1 sh tools/run.sh "lint $$f" $(G) --check-only --script res://$$f || fail=1; done; [ $$fail -eq 0 ] && echo "ok   [lint $(words $(SCRIPTS)) scripts]"; exit $$fail

smoke:
	@sh tools/run.sh smoke $(G) --script res://tools/smoke.gd

# Regenerates the example scenes (player + main) from templates.
examples:
	@sh tools/run.sh gen-player $(G) --script res://tools/gen_scene.gd -- template=actor3d name=Player out=res://scenes/player.tscn script=res://scripts/player.gd
	@sh tools/run.sh gen-main $(G) --script res://tools/gen_scene.gd -- template=level3d name=Main out=res://scenes/main.tscn 'inst=res://scenes/player.tscn|Player|Actors'
