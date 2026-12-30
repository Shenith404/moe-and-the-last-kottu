"""Checks every voice file: present, not silent, not clipped, sensible length for its text."""
import csv, re, sys
from pathlib import Path
import numpy as np, soundfile as sf
R = Path(__file__).resolve().parents[2]; bad = 0; tot = 0; secs = 0
for r in csv.DictReader(open(R/"data/voice_lines.csv", encoding="utf-8")):
    p = R/r["audio_file"].replace("res://", ""); tot += 1; why = []
    if not p.exists(): print("MISSING", r["line_id"]); bad += 1; continue
    x, sr = sf.read(p); x = x if x.ndim == 1 else x.mean(1); d = len(x)/sr; secs += d
    words = len(re.sub(r"\(.*?\)", "", r["text"]).split()); rate = words/d
    if np.abs(x).max() > .999: why.append("clipped")
    if np.sqrt((x**2).mean()) < .01: why.append("very quiet")
    if r["character"] not in ("honk", "penguin") and (rate > 5.2 or rate < .75): why.append(f"{words} words in {d:.1f} s")
    quiet = np.convolve(np.abs(x), np.ones(sr//10)/(sr//10), "same") < .002
    run = best = 0
    for q in quiet[::sr//100]: run = run+1 if q else 0; best = max(best, run)
    if best > 90 and "(" not in r["text"]: why.append(f"silent gap {best/100:.1f} s")
    if why: bad += 1; print(r["line_id"], r["character"], repr(r["text"][:60]), "; ".join(why))
print(f"VOICE FILES {tot}, total {secs/60:.1f} minutes, TO LOOK AT {bad}")
