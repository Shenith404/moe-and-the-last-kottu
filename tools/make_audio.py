"""Creates every sound effect and all music from scratch with numpy. No outside samples are used.
Usage: python tools/make_audio.py effects | music"""
import sys, wave
from pathlib import Path
import numpy as np
SR = 44100
OUT = Path(__file__).resolve().parent.parent / "audio"
rng = np.random.default_rng(4)
T = lambda d: np.arange(int(SR*d))/SR
def env(n, a=.004, r=None, p=3.0):
    x = np.linspace(0, 1, n); e = (1-x)**p; k = max(1, int(a*SR)); e[:k] *= np.linspace(0, 1, k); return e
def sweep(f, shape=np.sin): return shape(2*np.pi*np.cumsum(f)/SR)
saw = lambda ph: 2*((ph/(2*np.pi)) % 1)-1
sq = lambda ph: np.tanh(4*np.sin(ph))
def filt(x, lo=None, hi=None):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR)
    if hi: X /= np.sqrt(1+(f/hi)**6)
    if lo: X *= np.sqrt((f/lo)**6/(1+(f/lo)**6))
    return np.fft.irfft(X, len(x))
noise = lambda d: rng.uniform(-1, 1, int(SR*d))
def mix(*parts):
    n = max(int(o*SR)+len(x) for o, x in parts); y = np.zeros(n)
    for o, x in parts: i = int(o*SR); y[i:i+len(x)] += x
    return y
def tone(f, d, shape=np.sin, p=3.0, a=.004): t = T(d); return shape(2*np.pi*f*t)*env(len(t), a, p=p)
def chop(k=0, d=.11):
    """The kottu blade: a bright metal clank with a wooden knock underneath."""
    base = [2350, 2790, 1980][k % 3]; t = T(d)
    m = sum(np.sin(2*np.pi*base*r*t+i)*np.exp(-t*(38+i*14))/(i+1) for i, r in enumerate([1, 1.51, 2.27, 2.93]))
    return .42*m + .5*filt(noise(d), 1800)*np.exp(-t*75) + .6*np.sin(2*np.pi*190*t)*np.exp(-t*46)
def bell(f, d=.9): t = T(d); return sum(np.sin(2*np.pi*f*r*t)*np.exp(-t*(4+i*4))/(i+1.2) for i, r in enumerate([1, 2.01, 2.99, 4.2]))
def swish(d, f0, f1, p=1.2):
    n = noise(d); t = np.linspace(0, 1, len(n)); a = filt(n, f0*.6, f0*1.6); b = filt(n, f1*.6, f1*1.6)
    return (a*(1-t)+b*t)*np.sin(np.pi*t)**p
def honk(d=.38, f=310):
    t = T(d); fr = f*(1+.16*np.exp(-t*20)-.12*t/d); x = sweep(fr, saw)+.5*sweep(fr*2.02, sq)
    return filt(x, 330, 1500)*np.sin(np.pi*np.linspace(0, 1, len(t)))**.35

def effects():
    S = {}
    S["click"] = mix((0, tone(720, .06)), (.03, tone(1080, .08)))
    S["hover"] = tone(520, .05)*.5
    S["whoosh"] = swish(.45, 500, 2600)
    S["bonk"] = mix((0, sweep(np.linspace(520, 160, int(SR*.24)))*env(int(SR*.24))), (0, tone(1240, .1)*.5))
    t = T(.6); S["boing"] = sweep(260+190*t+70*np.sin(2*np.pi*(19-12*t)*t), sq)*env(len(t), p=1.6)
    S["honk"] = honk(); S["honk_big"] = honk(.75, 235)
    S["chop"] = mix((0, chop()), (.11, chop(1)), (.165, chop(2)), (.27, chop()))
    S["boom"] = mix((0, filt(noise(1.4), None, 420)*env(int(SR*1.4), p=3)*2.4), (0, sweep(np.linspace(120, 32, int(SR*.9)))*env(int(SR*.9), p=2)*1.4))
    S["pop"] = sweep(np.geomspace(320, 1250, int(SR*.07)))*env(int(SR*.07), p=1.2)
    S["ding"] = bell(1320, 1.1)
    S["crash"] = mix(*[(rng.uniform(0, .45), bell(rng.uniform(900, 3600), .3)*.5) for _ in range(16)], (0, filt(noise(.9), 700)*env(int(SR*.9))))
    S["splat"] = mix((0, filt(noise(.22), 120, 900)*env(int(SR*.22))*2), (.03, sweep(np.linspace(300, 90, int(SR*.2)))*env(int(SR*.2))))
    S["crunch"] = mix(*[(i*.035+rng.uniform(0, .02), filt(noise(.09), 900, 6000)*env(int(SR*.09))*rng.uniform(.5, 1.2)) for i in range(15)], (0, filt(noise(.8), None, 260)*env(int(SR*.8))*1.8))
    S["thud"] = mix((0, sweep(np.linspace(150, 46, int(SR*.28)))*env(int(SR*.28))), (0, filt(noise(.12), None, 700)*env(int(SR*.12))))
    S["step"] = filt(noise(.07), 150, 900)*env(int(SR*.07))
    S["squeak"] = sweep(1150+420*np.sin(np.linspace(0, np.pi, int(SR*.17))))*env(int(SR*.17), p=1)*.6
    S["zip"] = filt(noise(.35), 1800, 7000)*(.55+.45*np.sign(np.sin(2*np.pi*85*T(.35))))*np.linspace(.4, 1, int(SR*.35))
    S["stamp"] = mix((0, filt(noise(.07), None, 1200)*env(int(SR*.07))*2), (0, tone(120, .16)))
    S["thunder"] = filt(noise(2.4), None, 230)*env(int(SR*2.4), .02, p=2)*(1+.6*np.sin(2*np.pi*6*T(2.4)))*3
    S["slide_down"] = sweep(np.geomspace(1300, 210, int(SR*.8)))*env(int(SR*.8), p=.6)*.6
    S["slide_up"] = sweep(np.geomspace(260, 1500, int(SR*.6)))*env(int(SR*.6), p=.6)*.6
    t = T(.5); S["meow"] = filt(sweep(520+330*np.sin(np.pi*t/.5)-90*t, saw), 500, 2300)*np.sin(np.pi*t/.5)**.6
    S["bark"] = filt(sweep(np.linspace(430, 190, int(SR*.17)), saw), 250, 1500)*env(int(SR*.17), p=1.3)
    S["toot"] = filt(tone(880, .3, sq, p=.4)+tone(1108, .3, sq, p=.4), None, 2600)*.5
    S["train_horn"] = filt(sum(tone(f, 1.3, saw, p=.5, a=.06) for f in [311, 370, 466]), None, 1800)*.5
    S["snore"] = mix((0, filt(noise(.9), 90, 520)*(.5+.5*np.sin(2*np.pi*27*T(.9)))*np.sin(np.pi*T(.9)/.9)*2.4), (1.0, swish(.7, 700, 420)*.6))
    S["tick"] = tone(1850, .035)*.8; S["tick_low"] = tone(1300, .045)
    S["win"] = mix(*[(i*.09, bell(f, .6)*.7) for i, f in enumerate([523, 659, 784, 1047])], (.27, chop()), (.36, chop(1)))
    S["fail"] = mix(*[(i*.23, filt(tone(f, .5 if i == 3 else .24, saw, p=1), None, 1300)) for i, f in enumerate([392, 370, 349, 262])])
    S["tada"] = mix(*[(o, filt(sum(tone(f, d, saw, p=.8, a=.01) for f in [392, 494, 587, 784]), None, 3000)*.35) for o, d in [(0, .16), (.2, .95)]], (.2, filt(noise(.9), 4000)*env(int(SR*.9))*.5))
    S["engine"] = filt(sweep(70+45*T(1.6)+9*np.sin(2*np.pi*11*T(1.6)), saw), None, 750)*np.sin(np.pi*T(1.6)/1.6)**.4
    S["rattle"] = mix(*[(i*.045, chop(i, .08)*rng.uniform(.4, 1)) for i in range(26)])
    S["sparkle"] = mix(*[(i*.055, bell(f, .4)*.4) for i, f in enumerate([1568, 1976, 2349, 2637, 3136, 3951])])
    S["ring"] = mix(*[(i*.05, bell(1700 if i % 2 else 2100, .1)*.7) for i in range(14)])
    S["flap"] = mix(*[(i*.1, swish(.1, 320, 900)) for i in range(5)])
    S["page"] = swish(.2, 2600, 4200)
    S["steam"] = filt(noise(1.1), 2400)*np.sin(np.pi*T(1.1)/1.1)**.5*.7
    S["sneeze"] = mix((0, swish(.3, 900, 2600)), (.3, filt(noise(.55), 300, 4000)*env(int(SR*.55))*2.2))
    S["crickets"] = mix(*[(i*.33+j*.045, tone(4300, .03)*.35) for i in range(5) for j in range(4)])
    S["creak"] = filt(sweep(150+60*np.sin(2*np.pi*1.3*T(.9))+rng.normal(0, 16, int(SR*.9)), saw), 260, 1900)*np.sin(np.pi*T(.9)/.9)**.5
    S["lock"] = mix((0, chop(2, .05)*.7), (.06, tone(420, .07)))
    S["gulp"] = sweep(np.geomspace(420, 130, int(SR*.16)))*env(int(SR*.16), p=1)
    S["heart"] = mix((0, tone(66, .16)), (.2, tone(58, .2)))*1.4
    S["robot"] = mix(*[(i*.07, tone(f, .06, sq, p=.5)*.4) for i, f in enumerate([660, 880, 550, 990])])
    S["wind"] = filt(noise(2.0), 220, 820)*(.6+.4*np.sin(2*np.pi*.9*T(2)))*np.sin(np.pi*T(2)/2)**.5
    d = OUT/"effects"; d.mkdir(parents=True, exist_ok=True)
    for k, x in S.items():
        x = np.asarray(x, float); x = np.tanh(1.2*x/np.abs(x).max())*.72; f = min(300, len(x)//4); x[-f:] *= np.linspace(1, 0, f)
        with wave.open(str(d/f"{k}.wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype("<i2").tobytes())
    print("effects:", len(S))

# ---------- music: every track is built on the same chopping pattern ----------
KOTTU = [(0, 1.), (3, .7), (4, .9), (6, .8), (7, .5), (8, 1.), (10, .7), (11, .5), (12, .95), (14, .8), (15, .55)]
note = lambda m: 440*2**((m-69)/12)
def pluck(f, d): t = T(d); return (np.sin(2*np.pi*f*t)+.5*np.sin(4*np.pi*f*t)*np.exp(-t*7)+.25*np.sin(6.02*np.pi*f*t)*np.exp(-t*12))*np.exp(-t*5.5)
def brass(f, d): t = T(d); return filt(saw(2*np.pi*f*t+.12*np.sin(2*np.pi*5.4*t)), None, f*4.5)*np.minimum(1, t/.03)*env(len(t), p=.7)*.6
def bass(f, d): t = T(d); return np.tanh(2*np.sin(2*np.pi*f*t))*np.exp(-t*4.2)
def kick(): t = T(.22); return np.sin(2*np.pi*(52*t+26*(1-np.exp(-t*34))/3.4))*np.exp(-t*15)
def track(bpm, bars, roots, scale, seed, lead=pluck, dense=.55, chug=False, soft=False):
    r = np.random.default_rng(seed); st = 60/bpm/4; n = int(bars*16*st*SR); L = np.zeros(n+SR*2); R = L.copy()
    def put(x, pos, g, pan=0.):
        i = int(pos*st*SR); L[i:i+len(x)] += x*g*(1-pan)**.5; R[i:i+len(x)] += x*g*(1+pan)**.5
    motif = [(s, int(r.integers(0, 5))) for s in range(0, 32) if r.random() < (dense if s % 2 == 0 else dense*.35)]
    for b in range(bars):
        root = roots[b % len(roots)]; p = b*16; fill = b % 4 == 3
        for s, v in KOTTU: put(chop(s % 3), p+s, (.10 if soft else .19)*v, .35 if s % 2 else -.35)
        if fill:
            for s in range(12, 16): put(chop(s), p+s+.5, .13, .1)
        for s in ([0, 8] if soft else [0, 6, 8, 14] if not chug else [0, 4, 8, 12]): put(kick(), p+s, .55)
        for s, k in ([(0, 0), (8, 7)] if soft else [(0, 0), (3, 0), (6, 7), (8, 0), (11, 12), (14, 7)]): put(bass(note(root-24+k), .32), p+s, .26)
        if chug:
            for s in range(0, 16, 2): put(filt(noise(.09), 1200, 5200)*env(int(SR*.09)), p+s, .10 if s % 4 else .2, .5)
        for s in ([4, 12] if soft else [2, 6, 10, 14]):
            for k in (0, scale[2], 7): put(pluck(note(root+k), .3), p+s, .07, .3)
    for rep in range(bars//2):
        up = 12 if rep % 4 == 3 else 0
        for s, k in motif:
            if rep % 4 == 2 and s % 3 == 0: continue
            root = roots[(rep*2+s//16) % len(roots)]
            f = note(roots[0]+12+scale[(k+rep % 3) % len(scale)]+up); put(lead(f, .42), rep*32+s, .17 if lead is pluck else .12, -.15)
    y = np.stack([L, R], 1); y[:SR*2] += y[n:n+SR*2]; y = y[:n]                       # tail wraps round, so the loop is seamless
    return np.tanh(1.5*y/np.abs(y).max())*.8
def music():
    import soundfile as sf
    H = [0, 1, 4, 5, 7, 8, 10]; M = [0, 2, 3, 5, 7, 9, 10]; J = [0, 2, 4, 7, 9, 12, 14]
    tracks = dict(menu=(104, 16, [57, 57, 62, 64], M, 11, pluck, .5, False, True), market=(122, 16, [57, 57, 58, 57, 62, 62, 58, 57], H, 3),
        kitchen=(138, 16, [57, 62, 64, 57], M, 8, brass, .7), train=(128, 16, [50, 50, 53, 55, 50, 50, 58, 57], M, 21, pluck, .5, True),
        chase=(152, 16, [57, 60, 62, 64], M, 14, brass, .75, True), warm=(96, 16, [60, 65, 57, 67], J, 5, pluck, .6, False, True), baron=(84, 8, [50, 50, 49, 50], H, 2, brass, .3, False, True))
    d = OUT/"music"; d.mkdir(parents=True, exist_ok=True)
    for k, a in tracks.items():
        y = track(*a).astype("float32")
        with sf.SoundFile(str(d/f"{k}.ogg"), "w", SR, 2, format="OGG", subtype="VORBIS") as f:
            for i in range(0, len(y), 8192): f.write(y[i:i+8192])
        print(k, round(len(y)/SR, 1), "s")
if __name__ == "__main__": {"effects": effects, "music": music}[sys.argv[1]]()
