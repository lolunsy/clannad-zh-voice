"""Build Chinese Siglus OVK archives from the loose voice pack.

Reads the Steam ``koe`` directory and never writes back to it.
Payloads are Ogg Vorbis. This Steam edition stores them in the clear
(first byte is already ``O``). Each index row is
``size, offset, number, sample_count``, little-endian.

Chinese clips are 24 kHz. The original banks are 48 kHz mono, and the
fourth field is the sample count at that rate, so replacements are
resampled to 48 kHz mono before they go in. Clips that are already
48 kHz are copied byte for byte. Missing ids keep the original payload.
"""
from __future__ import annotations

import argparse
import os
import shutil
import struct
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

FFMPEG_DEFAULT = r"C:\Users\小智\AppData\Local\Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-8.1-full_build\bin\ffmpeg.exe"


def find_ffmpeg() -> str:
    chosen = os.environ.get("FFMPEG")
    if chosen and Path(chosen).is_file():
        return chosen
    found = shutil.which("ffmpeg")
    if found:
        return found
    beside = Path(__file__).with_name("ffmpeg.exe")
    if beside.is_file():
        return str(beside)
    return FFMPEG_DEFAULT


def ogg_info(data: bytes) -> tuple[int, int, int]:
    """Return (channels, sample_rate, total_samples) from a Vorbis Ogg."""
    if not data.startswith(b"OggS"):
        raise ValueError("not an ogg")
    pos = 0
    last = 0
    channels = rate = 0
    size = len(data)
    while pos + 27 <= size and data[pos : pos + 4] == b"OggS":
        granule = struct.unpack_from("<q", data, pos + 6)[0]
        nseg = data[pos + 26]
        segs = data[pos + 27 : pos + 27 + nseg]
        header = 27 + nseg
        body = sum(segs)
        if granule > 0:
            last = granule
        packet = data[pos + header : pos + header + body]
        if channels == 0 and len(packet) >= 16 and packet[0] == 1 and packet[1:7] == b"vorbis":
            channels = packet[11]
            rate = struct.unpack_from("<I", packet, 12)[0]
        pos += header + body
    if channels == 0 or rate == 0 or last <= 0:
        raise ValueError(f"incomplete vorbis header ch={channels} rate={rate} samples={last}")
    return channels, rate, last


def read_table(blob: bytes) -> list[tuple[int, int, int, int]]:
    count = struct.unpack_from("<I", blob, 0)[0]
    rows = []
    for index in range(count):
        size, offset, number, samples = struct.unpack_from("<IIII", blob, 4 + index * 16)
        rows.append((size, offset, number, samples))
    return rows


def voice_names(bank: str, number: int) -> list[str]:
    """Loose-file ids that share this archive slot."""
    names = [f"voice-{int(bank):04d}{number:05d}.ogg"]
    if bank == "0414" and number <= 240 and number % 20 == 0:
        names.append(f"voice-{number:03d}.ogg")
    return names


def resample(src: Path, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    temporary = dest.with_suffix(".part.ogg")
    subprocess.run(
        [
            find_ffmpeg(), "-y", "-nostdin", "-v", "error", "-i", str(src),
            "-ac", "1", "-ar", "48000", "-c:a", "libvorbis", "-q:a", "4",
            str(temporary),
        ],
        check=True,
    )
    temporary.replace(dest)


def load_replacement(src: Path, cache: Path) -> bytes:
    data = src.read_bytes()
    channels, rate, _samples = ogg_info(data)
    if channels == 1 and rate == 48000:
        return data
    cached = cache / (src.stem + ".ogg")
    src_mtime = src.stat().st_mtime
    if (
        not cached.is_file()
        or cached.stat().st_size < 64
        or cached.stat().st_mtime < src_mtime
    ):
        resample(src, cached)
    return cached.read_bytes()


def build_one(src: Path, voices: Path, cache: Path, dest_dir: Path) -> str:
    bank = src.stem[1:] if src.stem.lower().startswith("z") else src.stem
    original = src.read_bytes()
    rows = read_table(original)
    payloads: list[bytes] = []
    replaced = kept = 0
    for size, offset, number, _samples in rows:
        raw = original[offset : offset + size]
        key = raw[0] ^ ord("O")
        plain = bytes(byte ^ key for byte in raw) if key else raw
        chosen = None
        for name in voice_names(bank, number):
            candidate = voices / name
            if candidate.is_file():
                chosen = candidate
                break
        if chosen is None:
            payloads.append(plain)
            kept += 1
            continue
        payloads.append(load_replacement(chosen, cache))
        replaced += 1
    end = 4 + len(rows) * 16
    cursor = end
    out = bytearray(end)
    struct.pack_into("<I", out, 0, len(rows))
    for index, ((size, offset, number, _samples), payload) in enumerate(zip(rows, payloads)):
        _channels, _rate, samples = ogg_info(payload)
        if samples > 0xFFFFFFFF:
            raise ValueError(f"{src.name} #{number} sample count too large")
        struct.pack_into("<IIII", out, 4 + index * 16, len(payload), cursor, number, samples)
        out.extend(payload)
        cursor += len(payload)
        del size, offset
    dest = dest_dir / src.name
    dest.write_bytes(out)
    return f"{src.name} entries={len(rows)} replaced={replaced} kept={kept} bytes={len(out)}"


def validate(path: Path) -> None:
    blob = path.read_bytes()
    rows = read_table(blob)
    end = 4 + len(rows) * 16
    spans = []
    for size, offset, number, samples in rows:
        if offset < end or offset + size > len(blob) or samples == 0:
            raise SystemExit(f"bad row {path.name} #{number}")
        chunk = blob[offset : offset + size]
        if not chunk.startswith(b"OggS"):
            raise SystemExit(f"{path.name} #{number} is not OggS")
        _ch, rate, got = ogg_info(chunk)
        if rate != 48000 or got != samples:
            raise SystemExit(f"{path.name} #{number} rate={rate} granule={got} field={samples}")
        spans.append((offset, offset + size))
    spans.sort()
    if any(spans[i][1] > spans[i + 1][0] for i in range(len(spans) - 1)):
        raise SystemExit(f"overlap in {path.name}")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--koe", type=Path, required=True)
    parser.add_argument("--voices", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--cache", type=Path, required=True)
    parser.add_argument("--only", default="")
    parser.add_argument("--workers", type=int, default=6)
    args = parser.parse_args()
    ffmpeg = find_ffmpeg()
    if not Path(ffmpeg).is_file():
        print("ffmpeg missing", ffmpeg, file=sys.stderr)
        return 1
    args.out.mkdir(parents=True, exist_ok=True)
    args.cache.mkdir(parents=True, exist_ok=True)
    sources = sorted(args.koe.glob("*.ovk"))
    if args.only:
        sources = [path for path in sources if path.name.lower() == args.only.lower()]
    print(f"archives {len(sources)}", flush=True)
    workers = max(1, args.workers)
    done = 0
    with ThreadPoolExecutor(max_workers=workers) as pool:
        futures = [
            pool.submit(build_one, path, args.voices, args.cache, args.out) for path in sources
        ]
        for future in as_completed(futures):
            done += 1
            print(f"[{done}/{len(sources)}] {future.result()}", flush=True)
    if args.only:
        validate(args.out / sources[0].name)
        print("validate ok", sources[0].name, flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
