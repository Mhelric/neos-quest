"""Neo's Quest - "Dawn of Philadeia" : original procedural chiptune theme.
Everything here is composed from scratch (no samples). Writes a WAV; convert with ffmpeg."""
import numpy as np, wave, sys
SR = 44100; BPM = 132; BEAT = 60 / BPM; BAR = BEAT * 4
rng = np.random.default_rng(7)

def hz(n): return 440 * 2 ** ((n - 69) / 12)
def env(n, a=0.005, d=0.08, s=0.6, r=0.05):
    t = np.arange(n) / SR; L = n / SR
    e = np.where(t < a, t / a, 1.0)
    e = np.where(t >= a, s + (1 - s) * np.exp(-(t - a) / max(d, 1e-4)), e)
    rel = np.clip((L - t) / r, 0, 1); return e * rel
def square(f, n, duty=0.5, vib=0.0):
    t = np.arange(n) / SR
    ph = np.cumsum(f * (1 + vib * np.sin(2*np.pi*5.5*t) * np.clip(t*3-0.3, 0, 1)) / SR)
    return np.where((ph % 1) < duty, 1.0, -1.0)
def tri(f, n):
    ph = np.cumsum(np.full(n, f) / SR) % 1; return 4 * np.abs(ph - 0.5) - 1
def noise(n, hp=False):
    x = rng.uniform(-1, 1, n)
    return np.diff(np.concatenate([[0], x])) if hp else x

# D major. Chords per bar (root midi, quality)
CH = {'D': (50,[0,4,7]), 'A': (45,[0,4,7]), 'Bm': (47,[0,3,7]), 'G': (43,[0,4,7]),
      'Em': (52,[0,3,7]), 'F#m': (54,[0,3,7]), 'C': (48,[0,4,7]), 'Bb': (46,[0,4,7])}
# melody tokens: (midi or None, beats)
def M(s):
    out = []
    for tok in s.split():
        n, b = tok.split(':'); out.append((None if n == 'r' else int(n), float(b)))
    return out
A1 = M("74:1.5 76:0.5 78:1 81:1 | 79:1 78:0.5 76:0.5 74:2 | 71:1 74:1 76:1.5 78:0.5 | 76:3 r:1 |"
       .replace('|', '') +
       " 74:1.5 76:0.5 78:1 81:1 83:1.5 81:0.5 79:1 78:1 76:1 78:0.5 79:0.5 81:1 76:1 74:4")
A2 = M("81:1.5 83:0.5 85:1 86:1 85:1 83:0.5 81:0.5 78:2 79:1 81:1 83:1.5 81:0.5 78:3 r:1 "
       "74:1 76:1 78:1 81:1 83:1 81:1 79:1 76:1 78:1.5 76:0.5 73:1 76:1 74:4")
B = M("71:2 74:1 76:1 78:3 76:1 74:2 71:1 69:1 71:4 70:2 74:1 77:1 76:2 74:2 73:2 76:2 81:4")
INTRO = M("r:8 69:1 71:1 73:1 76:1 78:2 76:1 73:1")
OUT = M("74:2 78:2 81:4 86:8")

PROG_A = ['D','A','Bm','G','D','A','G','A']
PROG_A2 = ['G','A','F#m','Bm','G','A','Em','D']   # resolves
PROG_B = ['Bm','G','Bm','A','Bb','C','A','A']
song = ([('intro', ['D','D','G','A'])] + [('A', PROG_A), ('A2', PROG_A2), ('B', PROG_B),
        ('A', PROG_A), ('A2', PROG_A2), ('out', ['D','G','A','D','D','D'])])
MEL = {'intro': INTRO, 'A': A1, 'A2': A2, 'B': B, 'out': OUT}

def render(song, loop=False):
    nbars = sum(len(p) for _, p in song)
    N = int(nbars * BAR * SR) + SR * (0 if loop else 2)
    lead = np.zeros(N); harm = np.zeros(N); bass = np.zeros(N); arp = np.zeros(N); drm = np.zeros(N)
    bar = 0; rep = 0
    for sec, prog in song:
        t0 = bar * BAR
        intensity = 0.4 if sec in ('intro','out') else 1.0
        # melody
        t = t0
        for n, b in MEL[sec]:
            L = b * BEAT; i = int(t * SR); k = int(L * SR * 0.95)
            if n:
                v = square(hz(n), k, 0.25 if sec != 'B' else 0.125, vib=0.006) * env(k, d=0.25, s=0.55, r=0.04)
                lead[i:i+k] += v * 0.20
                # echo / harmony a 3rd-ish below (diatonic-ish: -3/-4 semis by chord)
                if sec in ('A2',) or rep >= 3:
                    harm[i:i+k] += square(hz(n - 5 if (n % 12) in (2, 9) else n - 3), k, 0.5) * env(k, d=0.2, s=0.4) * 0.07
            t += L
        for j, c in enumerate(prog):
            root, q = CH[c]; tb = t0 + j * BAR
            # bass: driving 8ths w/ octave bounce
            pat = [0, 12, 0, 12, 0, 12, 7, 12] if sec not in ('intro','out') else [0, None, None, None, 7, None, None, None]
            for s_, iv in enumerate(pat):
                if iv is None: continue
                i = int((tb + s_ * BEAT / 2) * SR); k = int(BEAT / 2 * SR * (0.9 if sec not in ('intro','out') else 3.6))
                bass[i:i+k] += tri(hz(root - 12 + iv), k) * env(k, d=0.15, s=0.7) * 0.32
            # arpeggio 16ths
            notes = [root + 12 + x for x in q] + [root + 24]
            seq = notes + notes[::-1][1:3] if True else notes
            for s_ in range(16):
                i = int((tb + s_ * BEAT / 4) * SR); k = int(BEAT / 4 * SR * 0.8)
                n = seq[s_ % len(seq)] + 12
                arp[i:i+k] += square(hz(n), k, 0.125) * env(k, d=0.04, s=0.2) * 0.055 * (0.6 + 0.4 * intensity)
            # drums
            if sec not in ('intro',) and not (sec == 'out' and j > 1):
                for s_ in range(8):
                    i = int((tb + s_ * BEAT / 2) * SR)
                    if s_ in (0, 3, 4) and not (s_ == 3 and sec == 'B'):
                        k = int(0.18 * SR); tt = np.arange(k) / SR
                        kick = np.sin(2*np.pi*np.cumsum(55 + 120*np.exp(-tt*35))/SR) * np.exp(-tt*16)
                        drm[i:i+k] += kick * 0.45
                    if s_ in (2, 6):
                        k = int(0.16 * SR); drm[i:i+k] += noise(k) * np.exp(-np.arange(k)/SR*22) * 0.22
                    k = int(0.04 * SR); drm[i:i+k] += noise(k, True) * np.exp(-np.arange(k)/SR*80) * 0.09
                if j == len(prog) - 1:  # fill
                    for s_ in range(4):
                        i = int((tb + 3*BEAT + s_ * BEAT/4) * SR); k = int(0.1*SR)
                        drm[i:i+k] += noise(k) * np.exp(-np.arange(k)/SR*30) * 0.18
        bar += len(prog); rep += 1
    mix = lead + harm + bass + arp + drm
    # simple stereo: arp/harm panned, plus a short echo on lead
    d = int(BEAT * 0.75 * SR)
    echo = np.zeros(N); echo[d:] = lead[:-d] * 0.28
    Lc = mix + echo * 0.8 + arp * 0.3 - harm * 0.2
    Rc = mix + echo * 1.1 - arp * 0.3 + harm * 0.2
    st = np.stack([Lc, Rc], 1)
    # lowpass-ish smoothing to tame aliasing
    k = np.array([0.25, 0.5, 0.25]); st = np.stack([np.convolve(st[:, c], k, 'same') for c in range(2)], 1)
    st /= np.max(np.abs(st)) * 1.12
    if not loop:
        fade = int(3 * SR); st[-fade:] *= np.linspace(1, 0, fade)[:, None]
    return st

def write(path, st):
    with wave.open(path, 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((st * 32767).astype('<i2').tobytes())

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else 'theme'
    write(out + '_trailer.wav', render(song))
    loop_song = [('A', PROG_A), ('A2', PROG_A2), ('B', PROG_B)]
    write(out + '_loop.wav', render(loop_song, loop=True))
    print(sum(len(p) for _, p in song) * BAR, 's')
