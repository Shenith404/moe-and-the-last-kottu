#!/bin/bash
# Films results quickly: tools/checks/film.sh "id,id" "id,id" ...  (one Godot per group)
cd "$(dirname "$0")/../.."
n=0
for g in "$@"; do n=$((n+1)); timeout 100 bash tools/checks/godot.sh --fixed-fps 30 --disable-vsync --script res://scripts/tests/film.gd -- id=$g every=${EVERY:-1.0} > builds/film_$n.txt 2>&1 & done
wait
cat builds/film_[1-$n].txt | grep -vE "^Godot|^OpenGL|^$|GDScript backtrace|^ +\[[0-9]" | head -40
