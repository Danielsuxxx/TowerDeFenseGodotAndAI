"""Generate the project's deterministic, copyright-clear first-pass audio set.

The sounds are synthesized from mathematical waveforms.  No recording, sample,
or third-party musical work is embedded in the output.
"""

from __future__ import annotations

import hashlib
import json
import math
import random
import struct
import wave
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
SAMPLE_RATE = 22_050
TAU = math.tau
SEED = 20260823


def clamp_sample(value: float) -> int:
    return max(-32767, min(32767, int(value * 32767)))


def smoothstep(edge0: float, edge1: float, value: float) -> float:
    if edge0 == edge1:
        return float(value >= edge1)
    x = max(0.0, min(1.0, (value - edge0) / (edge1 - edge0)))
    return x * x * (3.0 - 2.0 * x)


def event_envelope(time_value: float, start: float, duration: float, attack: float = 0.02) -> float:
    age = time_value - start
    if age < 0.0 or age >= duration:
        return 0.0
    rise = min(1.0, age / max(0.001, attack))
    fall = 1.0 - smoothstep(duration * 0.28, duration, age)
    return rise * fall


def periodic_envelope(time_value: float, period: float, duration: float, offset: float = 0.0) -> tuple[float, float]:
    phase = (time_value - offset) % period
    return event_envelope(phase, 0.0, duration), phase


def write_wav(path: Path, duration: float, channels: int, sampler) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    frame_count = int(round(duration * SAMPLE_RATE))
    random_source = random.Random(SEED + sum(path.name.encode("utf-8")))
    with wave.open(str(path), "wb") as output:
        output.setnchannels(channels)
        output.setsampwidth(2)
        output.setframerate(SAMPLE_RATE)
        chunk = bytearray()
        for frame in range(frame_count):
            time_value = frame / SAMPLE_RATE
            values = sampler(time_value, duration, random_source)
            if channels == 1:
                values = (values,) if isinstance(values, (float, int)) else values
            for value in values:
                chunk.extend(struct.pack("<h", clamp_sample(float(value))))
            if len(chunk) >= 65_536:
                output.writeframesraw(chunk)
                chunk.clear()
        if chunk:
            output.writeframesraw(chunk)


def music_sample(time_value: float, duration: float, random_source: random.Random) -> tuple[float, float]:
    del random_source
    # Every oscillator completes an integer number of cycles over the 32-second
    # loop, so the waveform itself joins cleanly at the loop boundary.
    bass = 0.13 * math.sin(TAU * 55.0 * time_value)
    drone = 0.065 * math.sin(TAU * 82.5 * time_value + 0.35 * math.sin(TAU * 0.125 * time_value))
    fifth = 0.045 * math.sin(TAU * 123.75 * time_value)
    breath = 0.025 * math.sin(TAU * 220.0 * time_value + 0.7 * math.sin(TAU * 0.25 * time_value))

    pulse_env, pulse_age = periodic_envelope(time_value, 2.0, 0.72)
    pulse = pulse_env * 0.085 * math.sin(TAU * (110.0 - 18.0 * pulse_age) * pulse_age)

    bell = 0.0
    bell_pan = 0.0
    scale = (220.0, 247.5, 293.3333333333, 330.0, 366.6666666667, 293.3333333333, 247.5, 165.0)
    for step, frequency in enumerate(scale):
        start = step * 4.0 + 1.0
        age = (time_value - start) % duration
        envelope = event_envelope(age, 0.0, 2.4, 0.012)
        if envelope > 0.0:
            bell += envelope * 0.075 * (
                math.sin(TAU * frequency * age)
                + 0.42 * math.sin(TAU * frequency * 2.01 * age)
                + 0.18 * math.sin(TAU * frequency * 3.97 * age)
            )
            bell_pan += envelope * (-0.55 if step % 2 == 0 else 0.55)

    whisper = 0.012 * math.sin(TAU * 440.0 * time_value + 2.0 * math.sin(TAU * 0.0625 * time_value))
    base = bass + drone + fifth + breath + pulse + whisper
    pan = max(-0.65, min(0.65, bell_pan))
    return base + bell * (1.0 - pan * 0.28), base + bell * (1.0 + pan * 0.28)


def click_sample(time_value: float, duration: float, random_source: random.Random) -> float:
    del duration
    noise = random_source.uniform(-1.0, 1.0)
    envelope = math.exp(-time_value * 42.0)
    return envelope * (0.23 * math.sin(TAU * 880.0 * time_value) + 0.07 * noise)


def deploy_sample(time_value: float, duration: float, random_source: random.Random) -> float:
    del random_source
    envelope = event_envelope(time_value, 0.0, duration, 0.015)
    sweep = math.sin(TAU * (150.0 + 460.0 * time_value) * time_value)
    seal = math.sin(TAU * 660.0 * time_value) * math.exp(-time_value * 9.0)
    return envelope * 0.30 * sweep + 0.12 * seal


def wave_start_sample(time_value: float, duration: float, random_source: random.Random) -> float:
    del random_source
    body = 0.0
    for index, frequency in enumerate((110.0, 146.6666667, 220.0)):
        start = index * 0.18
        envelope = event_envelope(time_value, start, duration - start, 0.025)
        body += 0.12 * envelope * math.sin(TAU * frequency * (time_value - start))
    return body


def promote_sample(time_value: float, duration: float, random_source: random.Random) -> float:
    del random_source
    envelope = event_envelope(time_value, 0.0, duration, 0.03)
    gliss = math.sin(TAU * (180.0 * time_value + 160.0 * time_value * time_value))
    halo = math.sin(TAU * 720.0 * time_value) * math.exp(-time_value * 2.8)
    return envelope * (0.22 * gliss + 0.09 * halo)


def madness_sample(time_value: float, duration: float, random_source: random.Random) -> float:
    envelope = event_envelope(time_value, 0.0, duration, 0.008)
    noise = random_source.uniform(-1.0, 1.0)
    warped = math.sin(TAU * (96.0 + 40.0 * math.sin(TAU * 5.0 * time_value)) * time_value)
    return envelope * (0.20 * warped + 0.10 * noise * math.sin(TAU * 17.0 * time_value))


def suppress_sample(time_value: float, duration: float, random_source: random.Random) -> float:
    del random_source
    envelope = event_envelope(time_value, 0.0, duration, 0.018)
    descending = math.sin(TAU * (520.0 - 240.0 * time_value) * time_value)
    ring = math.sin(TAU * 293.3333333 * time_value)
    return envelope * (0.20 * descending + 0.11 * ring)


def victory_sample(time_value: float, duration: float, random_source: random.Random) -> float:
    del random_source
    notes = (220.0, 277.5, 330.0, 440.0)
    result = 0.0
    for index, frequency in enumerate(notes):
        start = index * 0.28
        envelope = event_envelope(time_value, start, duration - start, 0.015)
        result += envelope * 0.11 * (math.sin(TAU * frequency * (time_value - start)) + 0.3 * math.sin(TAU * frequency * 2.0 * (time_value - start)))
    return result


def defeat_sample(time_value: float, duration: float, random_source: random.Random) -> float:
    del random_source
    envelope = event_envelope(time_value, 0.0, duration, 0.04)
    fall = math.sin(TAU * (165.0 - 38.0 * time_value) * time_value)
    low = math.sin(TAU * 55.0 * time_value)
    return envelope * (0.16 * fall + 0.11 * low)


def attack_sample(kind: str):
    profiles = {
        "tyrant": (105.0, 410.0, 0.30, 0.07),
        "visionary": (620.0, 210.0, 0.20, 0.02),
        "red_priest": (175.0, 760.0, 0.25, 0.10),
        "justiciar": (330.0, 330.0, 0.28, 0.035),
        "fool": (440.0, 950.0, 0.20, 0.045),
    }
    base, sweep, tone_gain, noise_gain = profiles[kind]

    def sampler(time_value: float, duration: float, random_source: random.Random) -> float:
        envelope = event_envelope(time_value, 0.0, duration, 0.004)
        pitch = base + sweep * time_value
        tone = math.sin(TAU * pitch * time_value)
        overtone = math.sin(TAU * pitch * 2.02 * time_value)
        noise = random_source.uniform(-1.0, 1.0)
        if kind == "red_priest":
            noise *= math.sin(TAU * 27.0 * time_value)
        elif kind == "fool":
            tone *= math.sin(TAU * 13.0 * time_value)
        return envelope * (tone_gain * tone + tone_gain * 0.32 * overtone + noise_gain * noise)

    return sampler


ASSETS = [
    ("music/occult_battle_loop_r1.wav", 32.0, 2, music_sample, "music", True),
    ("sfx/ui_click.wav", 0.12, 1, click_sample, "ui", False),
    ("sfx/deploy.wav", 0.52, 1, deploy_sample, "gameplay", False),
    ("sfx/wave_start.wav", 1.10, 1, wave_start_sample, "gameplay", False),
    ("sfx/promote.wav", 1.35, 1, promote_sample, "sequence", False),
    ("sfx/madness.wav", 1.25, 1, madness_sample, "sequence", False),
    ("sfx/suppress.wav", 0.90, 1, suppress_sample, "sequence", False),
    ("sfx/victory.wav", 2.20, 1, victory_sample, "result", False),
    ("sfx/defeat.wav", 2.20, 1, defeat_sample, "result", False),
    ("sfx/attack_tyrant.wav", 0.34, 1, attack_sample("tyrant"), "attack", False),
    ("sfx/attack_visionary.wav", 0.32, 1, attack_sample("visionary"), "attack", False),
    ("sfx/attack_red_priest.wav", 0.36, 1, attack_sample("red_priest"), "attack", False),
    ("sfx/attack_justiciar.wav", 0.38, 1, attack_sample("justiciar"), "attack", False),
    ("sfx/attack_fool.wav", 0.40, 1, attack_sample("fool"), "attack", False),
]


def main() -> None:
    audio_root = ROOT / "assets" / "audio"
    manifest_entries = []
    for relative_path, duration, channels, sampler, category, loop in ASSETS:
        destination = audio_root / relative_path
        write_wav(destination, duration, channels, sampler)
        manifest_entries.append(
            {
                "id": destination.stem,
                "path": f"res://assets/audio/{relative_path}",
                "category": category,
                "duration_seconds": duration,
                "sample_rate": SAMPLE_RATE,
                "channels": channels,
                "loop": loop,
                "sha256": hashlib.sha256(destination.read_bytes()).hexdigest(),
            }
        )
        print(f"generated {destination.relative_to(ROOT)}")

    manifest = {
        "schema_version": "audio-manifest.r1",
        "source_refs": ["PLAN-022", "CHANGE-2026-039"],
        "provenance": {
            "origin": "project-authored deterministic waveform synthesis",
            "third_party_samples": False,
            "redistribution": "project-owned; no external recording or composition embedded",
            "generator": "res://work/audio/generate_audio_assets.py",
            "seed": SEED,
        },
        "mix_policy": {
            "buses": ["Master", "Music", "SFX"],
            "sfx_voice_limit": 8,
            "global_attack_min_interval_ms": 65,
        },
        "assets": manifest_entries,
    }
    manifest_path = ROOT / "resources" / "audio" / "audio-manifest.r1.json"
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"generated {manifest_path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
