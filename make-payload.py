"""Encode a Windows build against its matching official installation."""
import argparse
import hashlib
import json
import struct
from pathlib import Path


def archive_entries(data):
    _, header_size, _, json_size = struct.unpack_from("<IIII", data)
    header = json.loads(data[16:16 + json_size])
    base = 8 + header_size
    entries = {"": (0, base)}

    def visit(files, prefix):
        for name, entry in files.items():
            path = prefix + name
            if "files" in entry:
                visit(entry["files"], path + "/")
            elif "offset" in entry:
                entries[path] = (base + int(entry["offset"]), entry["size"])
    visit(header["files"], "")
    return entries


def encode(original, target, is_asar, literals):
    src, dst = memoryview(original), memoryview(target)
    parts = []

    def add(offset, length):
        if parts:
            position, size = parts[-1]
            if (position >= 0) == (offset >= 0) and offset == position + (size if position >= 0 else -size):
                parts[-1][1] += length
                return
        parts.append([offset, length])

    def region(start, length, old, available):
        for delta in range(0, length, 65536):
            size = min(65536, length - delta)
            chunk = dst[start + delta:start + delta + size]
            if delta + size <= available and chunk == src[old + delta:old + delta + size]:
                add(old + delta, size)
            else:
                add(-1 - literals.tell(), size)
                literals.write(chunk)

    if is_asar and original:
        before = archive_entries(original)
        cursor = 0
        for key, (start, size) in sorted(archive_entries(target).items(), key=lambda item:item[1][0]):
            if not size:
                continue
            assert start >= cursor
            region(cursor, start - cursor, 0, 0)
            region(start, size, *before.get(key, (0, 0)))
            cursor = start + size
        region(cursor, len(target) - cursor, 0, 0)
    else:
        region(0, len(target), 0, len(original))
    return parts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("official", "application", "manifest", "output"):
        parser.add_argument("--" + name, required=True, type=Path)
    parser.add_argument("--server-archive", type=Path, help="Use a prepared public server.asar")
    args = parser.parse_args()
    manifest = json.loads(args.manifest.read_text(encoding="utf-8-sig"))
    args.output.mkdir(parents=True, exist_ok=True)
    with (args.output / "changes.bin").open("wb") as literals:
        for entry in manifest:
            path = Path(entry["path"])
            if path.is_absolute() or ".." in path.parts:
                raise ValueError(path)
            filename = args.application / path
            if args.server_archive and path.as_posix() == "resources/server.asar":
                filename = args.server_archive
            target = filename.read_bytes()
            if hashlib.sha256(target).hexdigest().upper() != entry["sha256"]:
                raise ValueError(f"Unexpected build file: {path}")
            baseline = args.official / path
            original = baseline.read_bytes() if baseline.is_file() else b""
            if original != target or not baseline.is_file():
                entry["parts"] = encode(original, target, path.suffix == ".asar", literals)
            entry["size"] = len(target)
    (args.output / "payload.json").write_text(json.dumps(manifest, separators=(",", ":")), encoding="utf-8")


if __name__ == "__main__":
    main()
