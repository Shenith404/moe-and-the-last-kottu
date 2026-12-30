#!/bin/bash
# Runs the project's own Godot with temp files on drive D. Usage: tools/checks/godot.sh <godot arguments>
cd "$(dirname "$0")/../.."
export TMP="$PWD/tools/downloads/tmp" TEMP="$PWD/tools/downloads/tmp"; mkdir -p "$TMP"
exec tools/godot/Godot_v4.8-stable_win64_console.exe --path . "$@"
