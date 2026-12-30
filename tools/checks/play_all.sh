#!/bin/bash
# Plays the whole game without a window, in parts that run side by side. Any script error counts as a failure.
cd "$(dirname "$0")/../.."
L=${*:-"m1_s1,m1_s2 m1_s3,m1_s4 m1_s5,m1_s6,m1_s7 open,m2_s1,m2_s2 m2_s3,m2_s4,m2_s5 m2_s6,m2_s7,m2_s8"}
for s in $L; do timeout 110 bash tools/checks/godot.sh --headless --fixed-fps 60 --script res://scripts/tests/play_all.gd -- scenes=$s > builds/p_$s.txt 2>&1 & done
wait
bad=0
for s in $L; do
  r=$(grep "RESULTS PLAYED" builds/p_$s.txt || echo "DID NOT FINISH"); e=$(grep -cE "ERROR|WARNING" builds/p_$s.txt)
  echo "$s: $r   errors and warnings: $e"
  grep -E "LENGTH|LONG|FAIL|BAD" builds/p_$s.txt
  [ "$e" -gt 0 ] && { bad=1; grep -E "ERROR|WARNING" builds/p_$s.txt | sort | uniq -c | sort -rn | head -4; }
  [[ "$r" == *"PROBLEMS: 0"* ]] || bad=1
done
[ $bad = 0 ] && echo "PLAY ALL: PASS" || echo "PLAY ALL: PROBLEMS"
