"""Generates every sound in Maple's Nook from scratch: no samples, no outside music.

    pip install numpy imageio-ffmpeg
    python tools/make_sounds.py ios/MaplesNook/Sounds

Writes:
  round-done.wav   happy chime when a focus round ends (also the notification sound)
  break-done.wav   softer chime when a break ends
  cozy-keys.m4a    focus music: soft piano over warm chords, 64 s seamless loop
  rainy-window.m4a focus music: gentle rain with a quiet pad, 60 s seamless loop
  fireplace.m4a    focus music (Nook Plus): crackling fire with a warm hum, 60 s seamless loop
  ocean-waves.m4a  focus music (Nook Plus): slow waves on a quiet beach, 64 s seamless loop
"""

import os
import subprocess
import sys
import wave

import numpy as np

SR = 44100
rng = np.random.default_rng(7)


def hz(note):
    """MIDI note number to frequency."""
    return 440.0 * 2 ** ((note - 69) / 12)


def env_ad(n, attack, decay_time):
    t = np.arange(n) / SR
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    return a * np.exp(-t / decay_time)


def lowpass(x, cutoff):
    """Simple FFT low-pass with a smooth roll-off."""
    spec = np.fft.rfft(x, axis=0)
    freqs = np.fft.rfftfreq(x.shape[0], 1 / SR)
    curve = 1 / (1 + (freqs / cutoff) ** 4)
    if x.ndim == 2:
        curve = curve[:, None]
    return np.fft.irfft(spec * curve, n=x.shape[0], axis=0)


def reverb(stereo, seconds=2.6, mix=0.28, circular=False):
    """Convolution reverb with a synthetic decaying-noise impulse response."""
    n = int(seconds * SR)
    t = np.arange(n) / SR
    out = np.zeros_like(stereo)
    for ch in range(2):
        ir = rng.standard_normal(n) * np.exp(-t * 6.9 / seconds)
        ir = lowpass(ir, 5000)
        ir /= np.sqrt(np.sum(ir ** 2))
        if circular:
            # Wraps the tail onto the start, so a loop stays seamless.
            size = stereo.shape[0]
            pad = np.zeros(size)
            pad[: min(n, size)] = ir[:size]
            wet = np.fft.irfft(np.fft.rfft(stereo[:, ch]) * np.fft.rfft(pad), n=size)
        else:
            size = stereo.shape[0] + n
            wet = np.fft.irfft(np.fft.rfft(stereo[:, ch], size) * np.fft.rfft(ir, size), n=size)[: stereo.shape[0]]
        out[:, ch] = wet
    return (1 - mix) * stereo + mix * out


def normalize(x, peak_db=-3.0):
    peak = np.max(np.abs(x)) or 1.0
    return x / peak * 10 ** (peak_db / 20)


def write_wav(path, x):
    data = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    channels = 1 if data.ndim == 1 else data.shape[1]
    with wave.open(path, "wb") as w:
        w.setnchannels(channels)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def write_m4a(path, x):
    import imageio_ffmpeg

    tmp = path + ".tmp.wav"
    write_wav(tmp, x)
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(), "-y", "-loglevel", "error", "-i", tmp,
                    "-c:a", "aac", "-b:a", "128k", path], check=True)
    os.remove(tmp)


# ---------------------------------------------------------------- chimes

def bell(freq, length, decay):
    n = int(length * SR)
    t = np.arange(n) / SR
    tone = (np.sin(2 * np.pi * freq * t) * np.exp(-t / decay)
            + 0.45 * np.sin(2 * np.pi * freq * 2.0 * t) * np.exp(-t / (decay * 0.5))
            + 0.18 * np.sin(2 * np.pi * freq * 3.01 * t) * np.exp(-t / (decay * 0.3))
            + 0.08 * np.sin(2 * np.pi * freq * 4.2 * t) * np.exp(-t / (decay * 0.15)))
    return tone * np.clip(t / 0.004, 0, 1)


def place(buf, start, sound, gain=1.0):
    i = int(start * SR)
    end = min(len(buf), i + len(sound))
    buf[i:end] += gain * sound[: end - i]


def round_done():
    """Bright rising arpeggio in C major ending on a sparkly chord: a little 'you did it'."""
    length = 2.4
    buf = np.zeros(int(length * SR))
    notes = [(0.00, 72), (0.09, 76), (0.18, 79), (0.30, 84)]
    for start, note in notes:
        place(buf, start, bell(hz(note), length - start, 0.9), 0.55)
    for note in (84, 88, 91):  # final chord
        place(buf, 0.30, bell(hz(note), length - 0.30, 1.1), 0.25)
    place(buf, 0.42, bell(hz(96), 1.2, 0.35), 0.12)  # sparkle
    fade = np.ones_like(buf)
    fade[-int(0.3 * SR):] = np.linspace(1, 0, int(0.3 * SR))
    stereo = np.stack([buf, buf], axis=1)
    return normalize(reverb(stereo, 1.4, 0.22)[:, 0] * fade, -2.0)


def break_done():
    """Two soft, friendly notes: break's over, back to it when you're ready."""
    length = 1.8
    buf = np.zeros(int(length * SR))
    place(buf, 0.00, bell(hz(67), length, 0.7), 0.5)
    place(buf, 0.16, bell(hz(72), length - 0.16, 0.9), 0.55)
    buf = lowpass(buf, 4000)
    fade = np.ones_like(buf)
    fade[-int(0.25 * SR):] = np.linspace(1, 0, int(0.25 * SR))
    stereo = np.stack([buf, buf], axis=1)
    return normalize(reverb(stereo, 1.2, 0.2)[:, 0] * fade, -3.0)


# ---------------------------------------------------------------- focus music

def pad_note(freq, length, attack=1.2, release=1.5):
    n = int(length * SR)
    t = np.arange(n) / SR
    wave_ = (np.sin(2 * np.pi * freq * t) + 0.3 * np.sin(2 * np.pi * freq * 2 * t)
             + 0.12 * np.sin(2 * np.pi * freq * 3 * t))
    # slow vibrato-free chorus: a second voice detuned by a few cents
    wave_ += 0.6 * np.sin(2 * np.pi * freq * 1.004 * t + 1.3)
    env = np.clip(t / attack, 0, 1) * np.clip((length - t) / release, 0, 1)
    return wave_ * env


def keys_note(freq, length=2.6):
    """Felt-piano-like note: soft attack, warm harmonics, gentle decay."""
    n = int(length * SR)
    t = np.arange(n) / SR
    tone = (np.sin(2 * np.pi * freq * t)
            + 0.35 * np.sin(2 * np.pi * freq * 2 * t) * np.exp(-t / 0.5)
            + 0.12 * np.sin(2 * np.pi * freq * 3 * t) * np.exp(-t / 0.3))
    return tone * env_ad(n, 0.012, 1.1)


def place_looped(buf, start, sound, gain=1.0, pan=0.0):
    """Adds a sound to a stereo loop buffer, wrapping past the end to the start."""
    i = int(start * SR) % len(buf)
    left, right = gain * (1 - pan) / 2 ** 0.5, gain * (1 + pan) / 2 ** 0.5
    idx = (np.arange(len(sound)) + i) % len(buf)
    np.add.at(buf[:, 0], idx, left * sound)
    np.add.at(buf[:, 1], idx, right * sound)


def cozy_keys():
    bpm = 60
    beat = 60 / bpm
    bar = 4 * beat
    # Fmaj7 - Em7 - Dm9 - Cmaj7, two bars each feel: one chord per bar, 16 bars = 64 s
    chords = [
        [41, 57, 60, 64, 69], [40, 55, 59, 62, 67], [38, 53, 57, 60, 64], [36, 55, 59, 64, 67],
    ]
    bars = 16
    length = bars * bar
    buf = np.zeros((int(length * SR), 2))
    for b in range(bars):
        chord = chords[b % 4]
        start = b * bar
        # bass
        place_looped(buf, start, pad_note(hz(chord[0]), bar + 1.0, 0.4, 1.0), 0.20)
        # pad
        for note in chord[1:]:
            place_looped(buf, start, pad_note(hz(note), bar + 1.2), 0.07, pan=rng.uniform(-0.4, 0.4))
        # sparse arpeggio, an octave up, with rests so it breathes
        tones = [n + 12 for n in chord[1:]]
        for step in range(8):
            if rng.random() < 0.42:
                continue
            note = tones[(step + b) % len(tones)] + (12 if rng.random() < 0.15 else 0)
            t = start + step * beat / 2 + rng.uniform(0, 0.02)
            place_looped(buf, t, keys_note(hz(note)), 0.16 * rng.uniform(0.7, 1.0), pan=rng.uniform(-0.5, 0.5))
    # a whisper of warm noise, like a quiet room
    noise = lowpass(rng.standard_normal((len(buf), 2)), 900) * 0.01
    buf = lowpass(buf, 3800) + noise
    buf = reverb(buf, 3.0, 0.32, circular=True)
    return normalize(buf, -6.0)


def rainy_window():
    length = 60.0
    n = int(length * SR)
    # Rain: pink-ish noise, gently swelling, low-passed so it's soft rather than hissy.
    white = rng.standard_normal((n, 2))
    spec = np.fft.rfft(white, axis=0)
    freqs = np.fft.rfftfreq(n, 1 / SR)
    freqs[0] = 1
    spec *= (1 / np.sqrt(freqs))[:, None]
    rain = np.fft.irfft(spec, n=n, axis=0)  # circular, so it loops seamlessly
    rain = lowpass(rain, 2600)
    rain /= np.max(np.abs(rain))
    t = np.arange(n) / SR
    swell = 0.8 + 0.2 * np.sin(2 * np.pi * t / length * 3)  # whole cycles over the loop
    rain *= swell[:, None] * 0.35
    # Drops on the window: tiny filtered ticks.
    drops = np.zeros((n, 2))
    for _ in range(int(length * 7)):
        start = rng.uniform(0, length)
        dn = int(0.02 * SR)
        dt = np.arange(dn) / SR
        drop = np.sin(2 * np.pi * rng.uniform(1800, 3600) * dt) * np.exp(-dt / 0.004)
        place_looped(drops, start, drop, rng.uniform(0.03, 0.09), pan=rng.uniform(-0.8, 0.8))
    # A quiet pad underneath: Cmaj9, then Am9, slow and far away.
    pad = np.zeros((n, 2))
    for i, chord in enumerate([[48, 55, 59, 62, 64], [45, 52, 55, 59, 60]] * 2):
        for note in chord:
            place_looped(pad, i * 15, pad_note(hz(note), 17, 4, 4), 0.05, pan=rng.uniform(-0.3, 0.3))
    pad = lowpass(pad, 1500)
    mix = rain + drops + reverb(pad, 3.5, 0.45, circular=True)
    return normalize(mix, -7.0)


def fireplace():
    length = 60.0
    n = int(length * SR)
    t = np.arange(n) / SR
    # Low, warm rumble of the fire: brown-ish noise, circular so the loop is seamless.
    white = rng.standard_normal((n, 2))
    spec = np.fft.rfft(white, axis=0)
    freqs = np.fft.rfftfreq(n, 1 / SR)
    freqs[0] = 1
    spec *= (1 / freqs)[:, None]
    rumble = lowpass(np.fft.irfft(spec, n=n, axis=0), 400)
    rumble /= np.max(np.abs(rumble))
    breathe = 0.85 + 0.15 * np.sin(2 * np.pi * t / length * 4)
    rumble *= breathe[:, None] * 0.45
    # Crackles: short bright pops, sometimes in little bursts.
    crackle = np.zeros((n, 2))
    for _ in range(int(length * 9)):
        start = rng.uniform(0, length)
        for burst in range(1 if rng.random() < 0.7 else int(rng.integers(2, 5))):
            dn = int(rng.uniform(0.002, 0.012) * SR)
            dt = np.arange(dn) / SR
            pop = rng.standard_normal(dn) * np.exp(-dt / rng.uniform(0.0008, 0.003))
            place_looped(crackle, start + burst * rng.uniform(0.01, 0.05), pop,
                         rng.uniform(0.05, 0.25), pan=rng.uniform(-0.6, 0.6))
    crackle = lowpass(crackle, 6000)
    # A soft, low drone so it feels warm rather than empty.
    pad = np.zeros((n, 2))
    for i, chord in enumerate([[43, 50, 55, 59], [40, 47, 52, 55]] * 2):
        for note in chord:
            place_looped(pad, i * 15, pad_note(hz(note), 17, 4, 4), 0.035, pan=rng.uniform(-0.3, 0.3))
    pad = lowpass(pad, 900)
    mix = rumble + crackle + reverb(pad, 3.0, 0.4, circular=True)
    return normalize(mix, -7.0)


def ocean_waves():
    length = 64.0
    n = int(length * SR)
    t = np.arange(n) / SR
    white = rng.standard_normal((n, 2))
    spec = np.fft.rfft(white, axis=0)
    freqs = np.fft.rfftfreq(n, 1 / SR)
    freqs[0] = 1
    spec *= (1 / np.sqrt(freqs))[:, None]
    surf = np.fft.irfft(spec, n=n, axis=0)
    surf = lowpass(surf, 1800)
    surf /= np.max(np.abs(surf))
    # Eight waves per loop (8 s each): a slow swell, a soft crash, then a long hiss back out.
    phase = (t / 8.0) % 1.0
    wave_env = np.where(phase < 0.55, (phase / 0.55) ** 2, ((1 - phase) / 0.45) ** 1.5)
    # The two ears hear the waves slightly apart, like a real beach.
    left = 0.15 + 0.85 * wave_env
    right = 0.15 + 0.85 * np.roll(wave_env, int(0.35 * SR))
    surf[:, 0] *= left
    surf[:, 1] *= right
    surf *= 0.5
    # Gentle low pad underneath: Dmaj9 then Bm11.
    pad = np.zeros((n, 2))
    for i, chord in enumerate([[50, 57, 61, 64, 66], [47, 54, 57, 61, 64]] * 2):
        for note in chord:
            place_looped(pad, i * 16, pad_note(hz(note), 18, 5, 5), 0.03, pan=rng.uniform(-0.3, 0.3))
    pad = lowpass(pad, 1200)
    mix = surf + reverb(pad, 3.5, 0.45, circular=True)
    return normalize(mix, -7.0)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    os.makedirs(out, exist_ok=True)
    write_wav(os.path.join(out, "round-done.wav"), round_done())
    write_wav(os.path.join(out, "break-done.wav"), break_done())
    write_m4a(os.path.join(out, "cozy-keys.m4a"), cozy_keys())
    write_m4a(os.path.join(out, "rainy-window.m4a"), rainy_window())
    write_m4a(os.path.join(out, "fireplace.m4a"), fireplace())
    write_m4a(os.path.join(out, "ocean-waves.m4a"), ocean_waves())
    for name in sorted(os.listdir(out)):
        print(name, os.path.getsize(os.path.join(out, name)), "bytes")


if __name__ == "__main__":
    main()
