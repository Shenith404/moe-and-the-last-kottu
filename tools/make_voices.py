"""Makes the first version of every voice line in data/voice_lines.csv with the Kokoro voice model.
Usage: tools/venv/Scripts/python.exe tools/make_voices.py [--redo] [who=moe,clang] [part=0/2] [line id or start of line id ...]
Files that already exist are kept, so your own recordings are safe unless you use --redo."""
import csv, os, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
os.environ["HF_HOME"] = str(ROOT/"tools/models/hf"); os.environ["HF_HUB_OFFLINE"] = "1"
sys.path.insert(0, str(ROOT/"tools"))
import numpy as np, soundfile as sf
from make_audio import honk, swish, filt, noise, T, sweep, SR as FX
SR = 24000
# character: (voice, pitch, speed). Pitch above 1 is higher.
CAST = dict(moe=("am_puck", 1.13, .93), narrator=("bm_george", .86, .93), clang=("am_fenrir", .87, .95), amma=("bf_emma", 1.16, .92),
    mild=("bm_lewis", .93, .82), spoonbot=("am_echo", 1.05, 1.0), bland=("bm_daniel", .84, .8), cat=("am_onyx", 1.02, 1.0), crowd=("af_sarah", 1.0, 1.0),
    passenger=("bf_isabella", .96, .95), grandmother=("bf_alice", 1.1, .82), door=("am_adam", .7, .82), stranger=("bm_fable", 1.0, .9), smallchef=("am_fenrir", 1.5, .95),
    announcer=("af_bella", 1.0, 1.0), driver=("am_eric", .95, .95), largeman=("am_adam", .78, .9), giant=("am_onyx", .68, .85), waiter=("bm_fable", 1.06, 1.05),
    diner=("bf_isabella", 1.04, .98), postal=("am_michael", .9, .85), parrot=("am_liam", 1.55, 1.15), bridge=("am_santa", .74, .85))
SPEED = dict(panic=1.18, excited=1.12, shout=1.06, whisper=.92, tired=.86, squashed=.86, faint=.82, slow=.8, dizzy=.9, sleeping=.8, small=.95, joyful=1.12, triumph=1.05, flat=.95)
PITCH = dict(panic=1.07, excited=1.04, squeaky=1.35, tiny=1.45, squashed=.95, whisper=.98, joyful=1.12, awakening=1.06, squash=.95)
GAIN = dict(whisper=.55, muffled=.7, tiny=.55, distant=.5, fardistant=.42, small=.7, faint=.7, sleeping=.8)

def special(c, text, emotion):
    """Animals and snores are made from scratch, not spoken."""
    if c == "honk":
        n = max(1, len(re.findall("honk", text.split("(")[0], re.I)))
        f = dict(loud=245, stern=285, tired=235, quiet=300, love=330, soft=320).get(emotion, 305); d = dict(loud=.7, tired=.75, love=.6).get(emotion, .42)
        x = np.concatenate([np.concatenate([honk(d, f*(1+.05*(i % 2))), np.zeros(int(FX*.1))]) for i in range(n)])
        return np.concatenate([x, np.zeros(int(FX*.9))]) if "(" in text else x      # time to read the subtitle
    if c == "penguin":
        t = T(.22); m = np.sin(2*np.pi*np.cumsum(820+260*np.sin(np.pi*t/.22))/FX)*np.sin(np.pi*t/.22)
        return np.concatenate([m, np.zeros(int(FX*.1)), m, np.zeros(int(FX*1.0))])
    if "nk..." in text:                                                               # snoring
        k = 1.5 if c == "moe" else .85; t = T(1.1)
        a = (filt(noise(1.1), 80*k, 480*k)*(.5+.5*np.sin(2*np.pi*24*k*t))*2.2+.5*np.sin(2*np.pi*98*k*t))*np.sin(np.pi*t/1.1)**.7
        b = swish(.9, 700*k, 380*k)*.7
        if emotion in ("happy",) or (c == "moe"): u = T(.9); b = b*.5+.35*sum(np.sin(2*np.pi*f*k*u) for f in (196, 247))*np.sin(np.pi*u/.9)
        return np.concatenate([a, np.zeros(int(FX*.1)), b])
def resample(x, k): n = int(len(x)/k); return np.interp(np.arange(n)*k, np.arange(len(x)), x)
def robot(x): t = np.arange(len(x))/SR; return .55*x+.6*x*np.sign(np.sin(2*np.pi*70*t))*.8
def clean(t):
    t = re.sub(r"\(.*?\)", "", t); t = re.sub(r"([a-z])\1{2,}", r"\1\1", t)
    t = t.replace("ZZZ.", "").strip()
    return t.capitalize() if t.isupper() and len(t.split()) < 2 else (re.sub(r"[^.!?]+[.!?]*\s*", lambda m: m[0][:1].upper()+m[0][1:].lower(), t) if t.upper() == t else re.sub(r"\b[A-Z]{3,}\b", lambda m: m[0].lower(), t))

def main():
    args = [a for a in sys.argv[1:] if a != "--redo"]; redo = "--redo" in sys.argv; pipes = {}
    part = next((a for a in args if a.startswith("part=")), None); args = [a for a in args if a != part and not a.startswith("who=")]
    rows = list(csv.DictReader(open(ROOT/"data/voice_lines.csv", encoding="utf-8")))
    rows = [r for r in rows if not args or any(r["line_id"].startswith(a) for a in args)]
    who = [a[4:].split(",") for a in sys.argv if a.startswith("who=")]
    if who: rows = [r for r in rows if r["character"] in who[0]]
    if part: i, n = map(int, part[5:].split("/")); rows = rows[i::n]
    made = 0
    for r in rows:
        out = ROOT/r["audio_file"].replace("res://", "")
        if out.exists() and not redo: continue
        c, e = r["character"], r["emotion"]; x = special(c, r["text"], e); rate = SR
        if x is not None: rate = FX
        else:
            import torch
            if not hasattr(torch.jit, "script"): torch.jit.script = lambda f=None, *a, **k: f      # newer torch dropped it; a helper library still asks for it
            torch.set_num_threads(2)
            from kokoro import KPipeline
            v, p, s = CAST[c]; lang = v[0]
            if lang not in pipes: pipes[lang] = KPipeline(lang_code=lang, repo_id="hexgrad/Kokoro-82M", device="cpu")
            p *= PITCH.get(e, 1); s *= SPEED.get(e, 1)
            x = np.concatenate([np.asarray(a[2]) for a in pipes[lang](clean(r["text"]), voice=v, speed=s/p)])
            x = resample(x, p)
            if c == "spoonbot": x = robot(x)
            if c == "parrot": x = np.tanh(2.2*x)
            if e in ("muffled", "squash"): x = np.interp(np.arange(len(x)), np.arange(len(x)), filt_at(x, 700))
        loud = np.where(np.abs(x) > .012*np.abs(x).max())[0]; x = x[max(0, loud[0]-int(.03*rate)):loud[-1]+int(.09*rate)] if c not in ("honk", "penguin") else x
        rms = np.sqrt(np.mean(x[np.abs(x) > .02*np.abs(x).max()]**2)); x = np.tanh(x/rms*.16*(1.35 if e == "shout" else 1))*GAIN.get(e, 1)*.93
        f = min(240, len(x)//4); x[:f] *= np.linspace(0, 1, f); x[-f:] *= np.linspace(1, 0, f)
        x *= min(1, .88/np.abs(x).max())
        out.parent.mkdir(parents=True, exist_ok=True); sf.write(out, x.astype("float32"), rate, format="OGG", subtype="VORBIS"); made += 1
        print(r["line_id"], round(len(x)/rate, 2), flush=True)
    print("VOICES_DONE made", made, "of", len(rows))
def filt_at(x, hi): X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR); return np.fft.irfft(X/np.sqrt(1+(f/hi)**4), len(x))
if __name__ == "__main__": main()
