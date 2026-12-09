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
import hashlib
import os
import shutil
import stat
import struct
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path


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
    return "ffmpeg"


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


def resample(data: bytes, ffmpeg: str | None = None) -> bytes:
    return subprocess.run(
        [
            ffmpeg or find_ffmpeg(), "-nostdin", "-v", "error", "-f", "ogg", "-i", "pipe:0",
            "-ac", "1", "-ar", "48000", "-c:a", "libvorbis", "-q:a", "4", "-f", "ogg", "pipe:1",
        ],
        input=data,
        stdout=subprocess.PIPE,
        check=True,
    ).stdout


def load_replacement(src: Path, cache: Path, ffmpeg: str | None = None) -> bytes:
    data = src.read_bytes()
    channels, rate, _samples = ogg_info(data)
    if channels == 1 and rate == 48000:
        return data
    cached = cache / (src.stem + ".cache")
    signature = b"mono48-vorbis-q4-v1 " + hashlib.sha256(data).hexdigest().encode("ascii") + b"\n"
    try:
        previous = cached.read_bytes()
        if previous.startswith(signature):
            payload = previous[len(signature):]
            if ogg_info(payload)[:2] == (1, 48000):
                return payload
    except (FileNotFoundError, ValueError):
        pass
    converted = resample(data, ffmpeg)
    if ogg_info(converted)[:2] != (1, 48000):
        raise ValueError(f"unexpected conversion format for {src.name}")
    cache.mkdir(parents=True, exist_ok=True)
    fd, name = tempfile.mkstemp(dir=cache)
    temporary_path = Path(name)
    try:
        with os.fdopen(fd, "wb") as temporary:
            temporary.write(signature + converted)
        temporary_path.replace(cached)
    finally:
        temporary_path.unlink(missing_ok=True)
    return converted


def build_one(src: Path, voices: Path, cache: Path, dest_dir: Path, ffmpeg: str | None = None) -> str:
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
        payloads.append(load_replacement(chosen, cache, ffmpeg))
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
    if not rows:
        raise ValueError(f"empty archive: {path.name}")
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
    parser.add_argument("--ffmpeg", type=Path, help="path to a locally installed FFmpeg executable")
    parser.add_argument("--only", default="")
    parser.add_argument("--pending", action="store_true", help="replace a disposable installer staging bank")
    parser.add_argument("--workers", type=int, default=6)
    args = parser.parse_args()
    if args.pending and (args.only or args.out.name != "koe.pending"):
        parser.error("--pending requires a complete build to a directory named koe.pending")
    ffmpeg = str(args.ffmpeg.resolve()) if args.ffmpeg else find_ffmpeg()
    if not Path(ffmpeg).is_file():
        print("ffmpeg missing", ffmpeg, file=sys.stderr)
        return 1
    encoders = subprocess.run([ffmpeg, "-hide_banner", "-encoders"], capture_output=True)
    if encoders.returncode != 0 or not any(
        line.split()[1:2] == [b"libvorbis"] for line in encoders.stdout.splitlines()
    ):
        print("ffmpeg must support the libvorbis encoder", file=sys.stderr)
        return 1
    sources = sorted(args.koe.glob("*.ovk"))
    if args.only:
        sources = [path for path in sources if path.name.lower() == args.only.lower()]
    if not sources:
        print(f"no matching OVK archives in {args.koe}", file=sys.stderr)
        return 1
    print(f"archives {len(sources)}", flush=True)
    workers = max(1, args.workers)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="ovk-build-", dir=args.out.parent) as temp:
        staging = Path(temp) / "bank"
        staging.mkdir()
        with ThreadPoolExecutor(max_workers=workers) as pool:
            futures = [
                pool.submit(build_one, path, args.voices, args.cache, staging, ffmpeg) for path in sources
            ]
            for done, future in enumerate(as_completed(futures), 1):
                print(f"[{done}/{len(sources)}] {future.result()}", flush=True)
        for source in sources:
            validate(staging / source.name)
        if args.pending:
            previous = Path(temp) / "previous-pending"
            try:
                old = args.out.lstat()
            except FileNotFoundError:
                old = None
            if old is not None:
                if (not stat.S_ISDIR(old.st_mode) or args.out.is_symlink()
                    or getattr(old, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT):
                    raise ValueError(f"not a regular staging directory: {args.out}")
                if any(not entry.is_file() or entry.suffix.lower() != ".ovk" for entry in args.out.iterdir()):
                    raise ValueError(f"unexpected files in staging directory: {args.out}")
                args.out.rename(previous)
            try:
                staging.rename(args.out)
            except OSError:
                if old is not None:
                    previous.rename(args.out)
                raise
        else:
            args.out.mkdir(exist_ok=True)
            for source in sources:
                (staging / source.name).replace(args.out / source.name)
    print(f"validate ok ({len(sources)} archives)", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
