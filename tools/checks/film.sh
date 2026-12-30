#!/bin/bash
# Films results quickly: tools/checks/film.sh "id,id" "id,id" ...  (one Godot per group)
cd "$(dirname "$0")/../.."
# Stop early if any script does not load.
if ! timeout 40 bash tools/checks/godot.sh --headless --script res://scripts/tests/compile.gd > builds/compile.txt 2>&1; then
  grep -E "Parse Error|Compile Error|BAD|GDScript::reload" builds/compile.txt | head -12; echo "NOT FILMED"; exit 1
fi
n=0
for g in "$@"; do n=$((n+1)); timeout 100 bash tools/checks/godot.sh --fixed-fps 30 --disable-vsync --script res://scripts/tests/film.gd -- id=$g every=${EVERY:-1.0} size=${SIZE:-1280x720} > builds/film_$n.txt 2>&1 & done
wait
cat builds/film_[1-$n].txt | grep -vE "^Godot|^OpenGL|^$|GDScript backtrace|^ +\[[0-9]" | head -40
