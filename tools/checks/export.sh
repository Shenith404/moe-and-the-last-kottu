#!/bin/bash
# Makes the Windows game in builds/release.
cd "$(dirname "$0")/../.."
mkdir -p builds/release
bash tools/checks/godot.sh --headless --import > builds/import.txt 2>&1
bash tools/checks/godot.sh --headless --script res://scripts/tests/licences.gd > /dev/null 2>&1
bash tools/checks/godot.sh --headless --export-release Windows builds/release/MoeAndTheLastKottu.exe 2>&1 | tee builds/export.txt | grep -E "ERROR|WARNING|error" | head -20
ls -la builds/release
