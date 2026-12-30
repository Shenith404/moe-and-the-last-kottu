"""Creates the game's music and the joke stingers from scratch with numpy.
Every tune here was written for this game. No outside samples or existing tunes are used.
Usage: python tools/make_music.py            (everything)
       python tools/make_music.py market     (one track)
       python tools/make_music.py stingers"""
import sys, wave
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from make_audio import SR, T, sweep, saw, sq, filt, chop, honk, kick

OUT = Path(__file__).resolve().parent.parent / "audio"
rng = np.random.default_rng(7)
MAJ = [0, 2, 4, 5, 7, 9, 11]; MIN = [0, 2, 3, 5, 7, 8, 10]; SPICY = [0, 1, 4, 5, 7, 8, 10]
note = lambda m: 440*2**((m-69)/12)
nz = lambda d: rng.uniform(-1, 1, int(SR*d))
def ar(n, a=.01, r=.05):
    e = np.ones(n); k = max(1, min(n//2, int(a*SR))); e[:k] = np.linspace(0, 1, k)
    k = max(1, min(n//2, int(r*SR))); e[n-k:] *= np.linspace(1, 0, k); return e

# ---------- silly instruments ----------
def kazoo(f, d):
    t = T(d); fr = f*(1-.06*np.exp(-t*30))*(1+.013*np.sin(2*np.pi*6.5*t)*np.minimum(1, t/.15)); ph = 2*np.pi*np.cumsum(fr)/SR
    x = saw(ph)+.6*sq(ph*1.003); x = filt(x, 500, 3200)+.5*filt(x, 1800, 2600)
    return np.tanh(2.2*x)*ar(len(t), .012, .04)*.42
def whistle(f, d):
    t = T(d); fr = f*(1-.05*np.exp(-t*28))*(1+.008*np.sin(2*np.pi*6*t))
    return (sweep(fr)+.1*sweep(2*fr))*ar(len(t), .02, .05)*.5
def slide(f0, f1, d, vib=.01):
    t = T(d); fr = np.geomspace(f0, f1, len(t))*(1+vib*np.sin(2*np.pi*7*t))
    return (sweep(fr)+.12*sweep(fr*2))*ar(len(t), .02, .05)*.5
def tuba(f, d):
    t = T(d); fr = f*(1+.05*np.exp(-t*40)); x = filt(saw(2*np.pi*np.cumsum(fr)/SR), None, max(f*3.2, 280))
    return np.tanh(1.7*x)*ar(len(t), .012, .06)*np.exp(-t*1.6)*.85
def xylo(f, d=.35):
    t = T(d); return (np.sin(2*np.pi*f*t)+.4*np.sin(8*np.pi*f*t)*np.exp(-t*30)+.2*np.sin(20.4*np.pi*f*t)*np.exp(-t*60))*np.exp(-t*11)*.7
def accordion(f, d):
    t = T(d); x = sq(2*np.pi*f*t)+sq(2*np.pi*f*1.008*t)+.5*sq(4*np.pi*f*t)
    return filt(x, 200, 2800)*ar(len(t), .02, .04)*(1+.15*np.sin(2*np.pi*5.5*t))*.2
def banjo(f, d=.3):
    t = T(d); return filt(saw(2*np.pi*f*t)*np.exp(-t*14)+np.sin(2*np.pi*f*t)*np.exp(-t*7), None, 4200)*ar(len(t), .002, .02)*.5
def trumpet(f, d):
    t = T(d); x = filt(saw(2*np.pi*f*t+.1*np.sin(2*np.pi*5.4*t)), None, f*5)
    return x*ar(len(t), .02, .05)*.42
def beep(f, d):
    t = T(d); return filt(sq(2*np.pi*f*t), None, 5000)*ar(len(t), .003, .02)*.2
def pizz(f, d=.22):
    t = T(d); return (np.sin(2*np.pi*f*t)+.3*np.sin(4*np.pi*f*t))*np.exp(-t*16)*.8
def honker(f, d): return honk(max(d, .14), f)*.75
def boing(f=170, d=.5):
    t = T(d); fr = f*(1+.5*np.sin(2*np.pi*13*t)*np.exp(-t*5))*(1+.6*t)
    return filt(sweep(fr, sq), None, 3000)*np.exp(-t*6)*.4
def quack(f=520, d=.16):
    t = T(d); fr = f*(1.25-.45*t/d); return filt(sweep(fr, saw), 700, 2600)*np.sin(np.pi*np.linspace(0, 1, len(t)))**.5*.7
def wah(f, d, droop=0.0):
    t = T(d); n = len(t); fr = f*(1-droop*(t/d)**2)*(1+.02*np.sin(2*np.pi*5.5*t)); x = sweep(fr, saw)
    k = np.sin(np.pi*np.linspace(0, 1, n))**1.2
    return (filt(x, None, 480)*(1-k)+filt(x, 300, 2400)*k)*ar(n, .03, .08)*.7
def snare(d=.16): t = T(d); return (filt(nz(d), 900, 7000)*np.exp(-t*24)+.5*np.sin(2*np.pi*190*t)*np.exp(-t*30))*.6
def hat(d=.05): t = T(d); return filt(nz(d), 6000)*np.exp(-t*70)*.3
def cowbell(d=.2): t = T(d); return filt(sq(2*np.pi*545*t)+sq(2*np.pi*815*t), 500, 4000)*np.exp(-t*16)*.3
def block(f=1100, d=.07): t = T(d); return np.sin(2*np.pi*f*t)*np.exp(-t*60)*.6
def clap(d=.12): t = T(d); return filt(nz(d), 1000, 3500)*np.exp(-t*28)*(1+np.sign(np.sin(2*np.pi*75*t)))*.3
def crash(d=.9): t = T(d); return filt(nz(d), 3500)*np.exp(-t*4.5)*.35

# ---------- sequencer ----------
def semi(scale, d): d -= 1; return scale[d % 7]+12*(d//7)
def tok(scale, t):
    acc = 0
    while t[0] in "#b": acc += 1 if t[0] == "#" else -1; t = t[1:]
    return semi(scale, int(t.strip("',")))+acc+12*(t.count("'")-t.count(","))

class Song:
    def __init__(s, spm, per, bars, key, scale):
        s.st = 60/spm; s.per = per; s.key = key; s.scale = scale
        s.n = int(round(bars*per*s.st*SR)); s.L = np.zeros(s.n+SR*4); s.R = s.L.copy()
    def put(s, x, step, g=1., pan=0.):
        i = int(round(step*s.st*SR)); x = x[:max(0, len(s.L)-i)]
        s.L[i:i+len(x)] += x*g*(1-pan)**.5; s.R[i:i+len(x)] += x*g*(1+pan)**.5
    def tune(s, bar, text, inst, g=.5, pan=0., up=0, gate=.92, only=None):
        """One token is one step. '-' holds the note, '.' is a rest, 'a/b' fits two notes into one step."""
        ev = []
        for b, part in enumerate(text.split("|")):
            if only is not None and b not in only: continue
            for i, t in enumerate(part.split()):
                pos = (bar+b)*s.per+i
                if t == "-" and ev: ev[-1][2] += 1
                elif t not in ".-":
                    bits = t.split("/")
                    for j, q in enumerate(bits): ev.append([pos+j/len(bits), tok(s.scale, q), 1/len(bits)])
        for pos, m, ln in ev: s.put(inst(note(s.key+up+m), max(.08, ln*s.st*gate)), pos, g, pan)
    def done(s):
        y = np.stack([s.L, s.R], 1); y[:SR*4] += y[s.n:s.n+SR*4]; y = y[:s.n]      # the tail wraps round, so the loop is seamless
        return (np.tanh(1.6*y/np.abs(y).max())*.8).astype("float32")

def band(s, bar, deg, style, up=0, hit=False, soft=1.0):
    """The backing for one bar: bass, chords and drums."""
    p = bar*s.per; k = s.key+up; tri = [semi(s.scale, deg+i) for i in (0, 2, 4)]
    low = k-24+tri[0] if k+tri[0] >= 62 else k-12+tri[0]; fifth = low+(tri[2]-tri[0])-12 if low > 40 else low+(tri[2]-tri[0])
    def ch(pos, inst, d, g):
        for j, m in enumerate(tri): s.put(inst(note(k+m), d), pos, g*soft, (-.3, .3, 0)[j])
    if hit:
        s.put(kick(), p, .6); s.put(tuba(note(low), .3), p, .5); ch(p, accordion, .2, .9); s.put(crash(.5), p, .5); return
    q = s.st
    if style == "polka":
        for i in range(0, 8, 2):
            s.put(tuba(note(low if i % 4 == 0 else fifth), q*1.5), p+i, .5); s.put(kick(), p+i, .5)
            ch(p+i+1, accordion, q*.55, .8); s.put(snare(.1), p+i+1, .32, .2); s.put(hat(), p+i+1, .5, -.4)
    elif style == "baila":
        for i, g in ((0, 1), (3, .9)): s.put(kick(), p+i, .55*g); s.put(tuba(note(low if i == 0 else fifth), q*2), p+i, .5)
        s.put(tuba(note(low+(tri[1]-tri[0])), q*.8), p+5, .32)
        for i in (2, 5): s.put(clap(), p+i, .5 if i == 5 else .3, .25)
        for i in range(6): s.put(chop(i % 3), p+i, .12 if i % 3 else .2, .4 if i % 2 else -.4)
        for i in (1, 2, 4, 5): ch(p+i, banjo, q*.9, .22)
        s.put(cowbell(.12), p+1.5, .25, -.5)
    elif style == "galop":
        for i in range(8): s.put(tuba(note(low+(12 if i % 2 else 0)), q*.8), p+i, .36); s.put(hat(), p+i, .45, .4); s.put(hat(.03), p+i+.5, .25, .4)
        for i in (0, 4): s.put(kick(), p+i, .55)
        for i in (2, 6): s.put(snare(.12), p+i, .42, -.2)
        for i in (1, 3, 5, 7): ch(p+i, banjo, q*.8, .26)
    elif style == "sneak":
        s.put(pizz(note(low+12), .3), p, .7); s.put(pizz(note(fifth+12), .3), p+4, .6)
        for i in (2, 6): s.put(block(1100 if i == 2 else 820), p+i, .45, .3)
        ch(p+3, pizz, .2, .28); ch(p+7, pizz, .2, .22)
    elif style == "march":
        for i in (0, 4): s.put(kick(), p+i, .55); s.put(tuba(note(low if i == 0 else fifth), q*1.6), p+i, .5)
        for i, g in ((0, .3), (2, .45), (3, .25), (3.5, .25), (4, .3), (6, .45), (7, .25), (7.33, .2), (7.66, .2)): s.put(snare(.09), p+i, g, .2)
        for i in (2, 6): ch(p+i, trumpet, q*.7, .2)
    elif style == "disco":
        for i in range(0, 8, 2): s.put(kick(), p+i, .6); s.put(hat(.09), p+i+1, .6, .3)
        for i in (2, 6): s.put(clap(), p+i, .5, -.2)
        for i in range(8): s.put(beep(note(low+12+(12 if i % 2 else 0)), q*.6), p+i, .9); s.put(tuba(note(low+(12 if i % 2 else 0)), q*.5), p+i, .22)
        for i in (3, 7): ch(p+i, accordion, q*.5, .6)
    elif style == "waltz":
        s.put(tuba(note(low), q*2.4), p, .55); s.put(kick(), p, .3)
        for i in (2, 4): ch(p+i, accordion, q*1.1, .8); s.put(hat(), p+i, .4, .3)
    elif style == "box":
        s.put(tuba(note(low+12), q*5), p, .25)
        for i, m in enumerate([tri[0], tri[2], tri[1]+12, tri[2], tri[0]+12, tri[2]]): s.put(xylo(note(k-12+m), .5), p+i, .16, .4 if i % 2 else -.4)

FILLS = ["honk", "boing", "quack", "up", "down", "run", "bell"]
def fill(s, pos, kind, up=0):
    k = s.key+up
    if kind == "honk": s.put(honker(note(k), .16), pos, .55); s.put(honker(note(k), .3), pos+1.2, .6)
    elif kind == "boing": s.put(boing(), pos, 1.0)
    elif kind == "quack":
        for i in range(3): s.put(quack(540+i*60), pos+i*.75, .6, (-.4, 0, .4)[i])
    elif kind == "up": s.put(slide(note(k), note(k+19), s.st*2.6), pos, .55)
    elif kind == "down": s.put(slide(note(k+19), note(k-5), s.st*2.6), pos, .55)
    elif kind == "run":
        for i in range(6): s.put(xylo(note(k+12+semi(s.scale, 1+i))), pos+i*.5, .5, -.4+i*.16)
    elif kind == "bell":
        for i in (0, .75, 1.5, 2): s.put(cowbell(.14), pos+i, .7)

# Each track: steps per minute, steps per bar, key, scale, style, lead instruments and its sections.
# A section is (chords, tune, kind); kind is "" (normal), "x" (second lead joins), "break" (stop-time with silly solos).
TRACKS = {
    "menu": dict(spm=372, per=6, key=62, scale=MAJ, style="baila", lead=whistle, second=xylo, lead_up=12, mod=[0, 0, 0, 0], parts="AaBa", tunes={
        "A": ("1 1 4 4 5 5 1 1", "5 - 3 5 - 3|1' - 5 3 - .|6 - 4 6 - 4|1' - 6 4 - .|7 - 5 7 - 2'|2' - 7 5 - 4|3 - 5 1' - 5|1 - . . . ."),
        "B": ("4 4 1 1 5 5 1 1", "4 4 6 1' - 6|4 4 6 1' - .|3 3 5 1' - 5|3 3 5 1' - .|2 2 5 7 - 5|4 - 2 7, - 2|1 - 3 5 - 3|1 - . 1' - .")}),
    "market": dict(spm=296, per=8, key=67, scale=MAJ, style="polka", lead=kazoo, second=xylo, lead_up=0, mod=[0, 0, 0, 2], parts="AaB!", tunes={
        "A": ("1 1 1 5 5 5 5 1", "1 . 1 3 5 . 5 .|6 5 3 5 1' . . .|1 . 1 3 5 . 5 .|6 5 4 3 2 . . .|7, . 7, 2 4 . 4 .|5 4 2 4 5 . . .|7, . 2 . 4 . 6 .|5 4 3 2 1 . 1' ."),
        "B": ("4 4 1 1 5 5 1 1", "6 - 4 6 1' - 6 .|1' 6 4 6 1' . . .|5 - 3 5 1' - 5 .|1' 5 3 5 1' . . .|2' 2' 7 7 5 5 4 4|2 4 5 7 2' . . .|3' 2' 1' 7 6 5 4 3|1 . 5, . 1 . . .")}),
    "goose": dict(spm=252, per=8, key=58, scale=MAJ, style="march", lead=honker, second=whistle, lead_up=12, mod=[0, 0, 5, 0], parts="AaA!", tunes={
        "A": ("1 1 4 1 1 1 5 1", "1 . 1 1 3 . 1 .|5 . 5 5 3 . . .|4 . 4 4 6 . 4 .|5 3 1 3 5 . . .|1 . 1 1 3 . 5 .|1' . 1' 1' 5 . . .|2' . 7 . 5 . 4 .|3 . 1 . 1 . . .")}),
    "sneak": dict(spm=232, per=8, key=57, scale=MIN, style="sneak", lead=pizz, second=xylo, lead_up=12, mod=[0, 0, 0, 0], parts="AaBa", tunes={
        "A": ("1 1 1 1 4 4 5 5", "1 . 3 . 5 . #4 .|5 . . . . . 5/#4 5|1 . 3 . 5 . 6 .|5 . . . 3/2 1 . .|4 . 6 . 1' . 7 .|1' . . . . . 1'/7 1'|5 . #7 . 2' . 4' .|3' 2' 1' #7 6 5 4 2"),
        "B": ("6 6 4 4 2 2 5 5", "6 . 1' . 3' . . .|3' 2' 1' . 6 . . .|4 . 6 . 1' . . .|1' 7 6 . 4 . . .|2 . 4 . 6 . . .|6 5 4 . 2 . . .|5 . . 5 #7 . . 2'|5' . . . 5 . 5 .")}),
    "kitchen": dict(spm=336, per=8, key=57, scale=SPICY, style="galop", lead=trumpet, second=xylo, lead_up=0, mod=[0, 0, 5, 0], parts="AaA!", tunes={
        "A": ("1 1 2 1 1 1 2 1", "1 2 3 2 1 . 5, .|1 2 3 4 5 . . .|6 4 2 4 6 . 4 .|5 4 3 2 1 . . .|1 1 3 3 5 5 3 3|1' . 7 . 5 . . .|2' 1' 6 4 2' 1' 6 4|3 2 1 . 1 . . .")}),
    "train": dict(spm=304, per=8, key=62, scale=MAJ, style="galop", lead=banjo, second=whistle, lead_up=12, mod=[0, 0, 0, 2], parts="AaB!", tunes={
        "A": ("1 1 4 1 1 1 5 1", "1 3 5 3 1 3 5 3|6 5 3 5 6 5 3 .|4 6 1' 6 4 6 1' 6|5 3 1 3 5 . . .|1 3 5 3 1 3 5 1'|3' 1' 5 1' 3' 1' 5 .|2' 7 5 7 4' 2' 7 5|1' . 5 . 1 . . ."),
        "B": ("6 6 4 4 2 2 5 5", "6 - 1' 3' - 1' 6 .|6 7 1' 3' 2' 1' 7 .|4 - 6 1' - 6 4 .|4 5 6 1' 7 6 5 .|2 - 4 6 - 4 2 .|2 4 6 2' 1' 6 4 .|5 5 7 7 2' 2' 4' 4'|5' . . . 5 5 5 .")}),
    "chase": dict(spm=384, per=8, key=60, scale=MAJ, style="polka", lead=kazoo, second=xylo, lead_up=0, mod=[0, 1, 2, 3], parts="AaB!", tunes={
        "A": ("1 1 5 5 5 5 1 1", "5 5 3 5 1' 5 3 5|5 5 3 5 1' . 3' .|4 4 2 4 7 4 2 4|5 5 2 5 7 . 2' .|2' 7 5 7 2' 7 5 7|4' 2' 7 5 4 . 2 .|1 3 5 1' 3' 1' 5 3|1 . 1 . 1' . . ."),
        "B": ("4 1 5 1 4 1 5 1", "1' 6 4 6 1' 6 4 6|1' 5 3 5 1' . . .|7 5 2 5 7 5 2 5|1' . 3' . 1' . . .|4 6 1' 4' 1' 6 4 6|3 5 1' 3' 1' 5 3 5|2 4 5 7 2' 4' 2' 7|1' 1' 1' . 1 . . .")}),
    "warm": dict(spm=268, per=6, key=65, scale=MAJ, style="waltz", lead=whistle, second=kazoo, lead_up=12, mod=[0, 0, 0, 0], parts="AaBa", tunes={
        "A": ("1 1 4 4 5 5 1 1", "3 - 5 - 1' -|1' - - - 5 -|4 - 6 - 1' -|6 - - - . .|5 - 7 - 2' -|4' - 2' - 7 -|1' - - - 3 -|1 - - - . ."),
        "B": ("6 6 2 2 5 5 1 1", "6 - 1' - 3' -|2' - 1' - 6 -|4 - 6 - 2' -|1' - 6 - 4 -|5 - 7 - 2' -|4' - - 2' 7 -|3' - 1' - 5 -|1' - - - . .")}),
    "lullaby": dict(spm=204, per=6, key=67, scale=MAJ, style="box", lead=xylo, second=whistle, lead_up=12, mod=[0, 0, 0, 0], parts="AaAa", tunes={
        "A": ("1 5 2 1 1 4 5 1", "3 - 5 - 1' -|7 - 5 - - -|2 - 4 - 6 -|5 - 3 - - -|3 - 5 - 1' -|2' - 1' - 6 -|5 - 4 - 2 -|1 - - - - -")}),
    "robot": dict(spm=256, per=8, key=64, scale=MIN, style="disco", lead=beep, second=kazoo, lead_up=12, mod=[0, 0, 0, 0], parts="AaA!", tunes={
        "A": ("1 1 6 7 1 1 6 7", "1 1' 1 1' 5 1' 1 1'|3 3' . 3 5 . 1' .|6, 6 6, 6 1 6 3 6|7, 7 2 7 4 . 2 .|1 1' 1 1' 5 1' 3' 1'|5' . 3' . 1' . 5 .|6 1' 3' 1' 6 1' 3' 6'|7 2' 4' 2' 7 . 5 .")}),
    "baron": dict(spm=204, per=8, key=50, scale=MIN, style="sneak", lead=tuba, second=wah, lead_up=0, mod=[0, 0, 0, 0], parts="AaA!", tunes={
        "A": ("1 1 4 1 6 5 1 1", "1 . . 2 3 . . .|1 . . 2 3 . 5 .|4 . . 5 6 . . .|5 . 3 . 1 . . .|6 . 6 . 5 . 5 .|4 . 4 . 3 . 2 .|1 . 2 . 3 . 2 .|1 . . . . . . .")}),
}

def build(name):
    global rng
    rng = np.random.default_rng(sum(map(ord, name)))
    c = TRACKS[name]; parts = c["parts"]; s = Song(c["spm"], c["per"], 8*len(parts), c["key"], c["scale"]); per = c["per"]
    lead_g = {kazoo: .5, whistle: .5, honker: .5, pizz: .75, trumpet: .55, banjo: .7, xylo: .6, beep: 1.1, tuba: .7}[c["lead"]]
    for n, kind in enumerate(parts):
        up = c["mod"][n]; bar = n*8; letter = kind.upper() if kind != "!" else "A"; chords, tune = c["tunes"][letter]
        chords = chords.split()
        for b in range(8):
            stop = kind == "!" and b < 4
            band(s, bar+b, int(chords[b]), c["style"], up, hit=stop, soft=.8 if kind == "a" else 1.0)
            if stop: fill(s, (bar+b)*per+per*.4, FILLS[(b*3+len(name)) % len(FILLS)], up)
        if kind == "!":
            s.tune(bar, tune, c["lead"], lead_g, -.15, up+c["lead_up"], only=range(4, 8))
            s.tune(bar, tune, c["second"], .3, .25, up+12, only=range(4, 8)); s.put(crash(), (bar+4)*per, .7)
        else:
            s.tune(bar, tune, c["lead"], lead_g, -.15, up+c["lead_up"])
            if kind == "a": s.tune(bar, tune, c["second"], .28, .3, up+(12 if c["second"] is not kazoo else 0), gate=.6)
            if kind == "A" and n: s.put(crash(), bar*per, .5)
        # a joke at the end of each section, in the gap the tune leaves
        s_kind = FILLS[(n*2+len(name)*3) % len(FILLS)]
        if c["style"] not in ("box",): fill(s, (bar+7)*per+per*.5, s_kind, c["mod"][(n+1) % len(parts)])
    y = s.done()
    import soundfile as sf
    d = OUT/"music"; d.mkdir(parents=True, exist_ok=True)
    with sf.SoundFile(str(d/f"{name}.ogg"), "w", SR, 2, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(y), 8192): f.write(y[i:i+8192])
    return f"{name} {len(y)/SR:.1f} s"

def mixdown(parts):
    n = max(int(o*SR)+len(x) for o, x in parts); y = np.zeros(n)
    for o, x in parts: i = int(o*SR); y[i:i+len(x)] += x
    return y
def stingers():
    """Short jokes for the end of a result."""
    out = {
        "fail_a": mixdown([(0, wah(note(58), .36)), (.38, wah(note(57), .36)), (.76, wah(note(56), .36)), (1.14, wah(note(55), 1.25, .1)), (2.2, boing(120, .5))]),
        "fail_b": mixdown([(0, slide(1500, 160, 1.0, .02)), (1.0, boing(150, .6)), (1.35, cowbell(.3))]),
        "fail_c": mixdown([(0, kazoo(note(67), .22)), (.26, kazoo(note(64), .22)), (.52, kazoo(note(67), .22)), (.78, kazoo(note(61), .9)*np.linspace(1, .5, int(SR*.9))), (1.75, quack(430, .2))]),
        "fail_d": mixdown([(0, tuba(note(46), .3)), (.3, tuba(note(41), .3)), (.6, slide(note(53), note(29), .8)*1.2), (1.45, honk(.3, 250)*.7), (1.8, xylo(note(75))), (1.95, xylo(note(72)))]),
        "judge": mixdown([(0, block(1500, .06)), (.05, xylo(note(84), .3)*.6)]),
        "fanfare": mixdown([(0, kazoo(note(67), .14)), (.16, kazoo(note(67), .14)), (.32, kazoo(note(67), .14)), (.48, kazoo(note(72), .8)), (.48, trumpet(note(64), .8)*.6), (.48, crash(.9))]
                           + [(.48+i*.05, xylo(note(72+semi(MAJ, 1+i)))*.5) for i in range(8)]),
        "bawk": mixdown([(0, quack(700, .09)), (.11, quack(720, .09)), (.22, quack(760, .09)), (.34, quack(980, .3))]),
        "tape": mixdown([(0, slide(520, 60, .55, 0)*np.linspace(1, .2, int(SR*.55))), (0, filt(nz(.55), 300, 2500)*np.linspace(.25, 0, int(SR*.55)))]),
    }
    d = OUT/"effects"
    for k, y in out.items():
        y = np.tanh(1.4*y/np.abs(y).max())*.8
        with wave.open(str(d/f"{k}.wav"), "wb") as f:
            f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((y*32767).astype("<i2").tobytes())
        print(k, round(len(y)/SR, 2), "s")

if __name__ == "__main__":
    want = sys.argv[1:] or list(TRACKS)+["stingers"]
    if "stingers" in want: stingers()
    names = [n for n in want if n in TRACKS]
    if names:
        with ProcessPoolExecutor(max_workers=min(4, len(names))) as ex:
            for r in ex.map(build, names): print(r)
