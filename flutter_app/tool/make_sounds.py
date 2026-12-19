"""Makes the game's sound effects as small WAV files (no downloads, no licences).
Run: python3 tool/make_sounds.py   (writes assets/sounds/*.wav)"""
import math, struct, sys, wave, os

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sounds')

def notes(freqs, gap, length, vol=0.35, kind='tri'):
    total = int(RATE * (gap * (len(freqs) - 1) + length + 0.05))
    buf = [0.0] * total
    for i, f in enumerate(freqs):
        start = int(RATE * gap * i)
        n = int(RATE * length)
        for k in range(n):
            t = k / RATE
            ph = (f * t) % 1.0
            w = (4 * abs(ph - 0.5) - 1) if kind == 'tri' else math.sin(2 * math.pi * f * t)
            env = min(1.0, k / (RATE * 0.01)) * math.exp(-4.0 * k / n)
            if start + k < total:
                buf[start + k] += w * env * vol
    return buf

def save(name, buf):
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, s)) * 32000)) for s in buf))

save('good', notes([660, 880, 1175], 0.09, 0.18))
save('step', notes([880], 0.05, 0.1, 0.25, 'sine'))
save('oops', notes([300, 240], 0.12, 0.2, 0.3, 'sine'))
save('combo', notes([660, 830, 990, 1320], 0.07, 0.18))
save('win', notes([523, 659, 784, 1047, 784, 1047, 1319], 0.11, 0.25, 0.4))
save('sticker', notes([1047, 1319, 1568, 2093], 0.08, 0.3, 0.3, 'sine'))
