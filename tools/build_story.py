"""Turn data/story_source.txt into data/missions.json and data/voice_lines.csv, and check the counts."""
import csv, json, sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
missions, lines = [], []
mission = scene = target = None
used = set()

def unique(i, n):
    if i in used: sys.exit(f"line {n}: duplicate id {i}")
    used.add(i); return i

for n, raw in enumerate((ROOT/"data/story_source.txt").read_text("utf-8").splitlines(), 1):
    s = raw.strip()
    if not s or s.startswith("#"): continue
    if s.startswith("@"):
        kind, rest = s[1:].split(" ", 1)
        f = [x.strip() for x in rest.split("|")]
        if kind == "mission":
            mission = dict(id=f[0], title=f[1], blurb=f[2], openings=[], scenes=[]); missions.append(mission)
        elif kind == "opening":
            target = dict(id=unique(f[0], n), after=f[1], staging="", lines=[]); mission["openings"].append(target)
        elif kind == "scene":
            scene = dict(id=unique(f[0], n), title=f[1], timer=int(f[2]), next="", intro=dict(staging="", lines=[]), options=[], too_slow=None)
            mission["scenes"].append(scene); target = scene["intro"]
        elif kind == "opt":
            if len(f) != 7: sys.exit(f"line {n}: expected 7 fields, got {len(f)}")
            target = dict(id=unique(f"{scene['id']}_{f[0]}", n), name=f[1], icon=f[2], result=f[3], next="",
                          title=f[4], joke=f[5], hint=f[6], staging="", lines=[])
            if f[3] == "slow": scene["too_slow"] = target
            else: scene["options"].append(target)
        else: sys.exit(f"line {n}: unknown tag {kind}")
    elif s.startswith("~"): target["staging"] = s[1:].strip()
    else:
        who, text = s.split(":", 1); char, emotion = who.split("/")
        owner = target.get("id") or scene["id"] + "_intro"
        lid = f"{owner}_{len(target['lines'])+1:02d}"
        target["lines"].append(lid)
        lines.append(dict(line_id=lid, character=char, text=text.strip().replace(" | ", " "), emotion=emotion,
                          audio_file=f"res://audio/voice/{lid}.ogg"))

count = Counter()
for mi, m in enumerate(missions):
    for si, sc in enumerate(m["scenes"]):
        sc["next"] = m["scenes"][si+1]["id"] if si+1 < len(m["scenes"]) else ""
        for o in sc["options"] + ([sc["too_slow"]] if sc["too_slow"] else []):
            count[o["result"]] += 1
            o["next"] = {"works": sc["next"], "ending": "end"}.get(o["result"], sc["id"])
            if o["result"] != "works" and not (o["title"] and o["joke"] and o["hint"]): sys.exit(f"{o['id']}: missing title, joke or hint")
            if not o["lines"] or not o["staging"]: sys.exit(f"{o['id']}: missing lines or staging")
        if bool(sc["timer"]) != bool(sc["too_slow"]): sys.exit(f"{sc['id']}: timer and too-slow result do not match")
        count["scenes"] += 1
want = dict(scenes=15, works=13, fail=30, slow=5, ending=6)
if dict(count) != want: sys.exit(f"counts {dict(count)} do not match the plan {want}")

(ROOT/"data/missions.json").write_text(json.dumps(dict(missions=missions), indent=2, ensure_ascii=False)+"\n", "utf-8", newline="\n")
with open(ROOT/"data/voice_lines.csv", "w", encoding="utf-8", newline="") as fh:
    w = csv.DictWriter(fh, ["line_id", "character", "text", "emotion", "audio_file"], lineterminator="\n"); w.writeheader(); w.writerows(lines)
print("OK", dict(count), "| spoken lines:", len(lines), "| words:", sum(len(l["text"].split()) for l in lines))
print("longest:", max(lines, key=lambda l: len(l["text"]))["text"])
print("characters:", dict(Counter(l["character"] for l in lines)))
