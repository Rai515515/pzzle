"""Synthesises the app sounds (original work, no samples)."""
import math, random, struct, wave, os
RATE = 22050
def save(name, data):
    os.makedirs('assets/sfx', exist_ok=True)
    with wave.open(f'assets/sfx/{name}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, v)) * 32000)) for v in data))
def tone(f, dur, decay, amp, noise=0.0, attack=0.003):
    r = random.Random(int(f))
    out, low = [], 0.0
    for i in range(int(RATE * dur)):
        t = i / RATE
        low += 0.35 * (r.uniform(-1, 1) - low)
        v = math.sin(2 * math.pi * f * t) + 0.3 * math.sin(2 * math.pi * f * 2.76 * t)
        out.append(amp * min(1, t / attack) * math.exp(-t * decay) * ((1 - noise) * v / 1.3 + noise * low * 2))
    return out
def mix(*parts):
    n = max(int(d * RATE) + len(p) for d, p in parts)
    out = [0.0] * n
    for d, p in parts:
        for i, v in enumerate(p):
            out[int(d * RATE) + i] += v
    return out
save('tap', tone(900, 0.07, 70, 0.35, noise=0.85))
save('place', tone(330, 0.14, 38, 0.6, noise=0.25))
save('invalid', mix((0, tone(150, 0.12, 30, 0.55, noise=0.3)), (0.09, tone(130, 0.14, 30, 0.5, noise=0.3))))
save('win', mix(*[(i * 0.11, tone(f, 0.9, 5, 0.28)) for i, f in enumerate((523.25, 659.25, 783.99, 1046.5))]))
save('button', tone(620, 0.06, 80, 0.4, noise=0.1))
save('complete', mix(*[(d, tone(f, 0.7, 6, 0.24)) for d, f in ((0, 392.0), (0.09, 523.25), (0.18, 783.99))]))
