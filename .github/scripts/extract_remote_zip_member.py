#!/usr/bin/env python3
"""Download one member from a remote ZIP without fetching the entire archive."""

from __future__ import annotations

import argparse
import binascii
import os
from pathlib import Path
import struct
import sys
import urllib.request
import zlib


EOCD_SIGNATURE = b"PK\x05\x06"
CENTRAL_SIGNATURE = b"PK\x01\x02"
LOCAL_SIGNATURE = b"PK\x03\x04"


def request(url: str, *, start: int | None = None, end: int | None = None) -> bytes:
    headers = {"User-Agent": "TowerDeFenseGodotAndAI-web-export"}
    if start is not None and end is not None:
        headers["Range"] = f"bytes={start}-{end}"
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers)) as response:
        if start is not None and response.status != 206:
            raise RuntimeError(f"server ignored byte range {start}-{end}")
        return response.read()


def remote_size(url: str) -> int:
    headers = {"User-Agent": "TowerDeFenseGodotAndAI-web-export"}
    request_object = urllib.request.Request(url, headers=headers, method="HEAD")
    with urllib.request.urlopen(request_object) as response:
        length = response.headers.get("Content-Length")
    if length is None:
        raise RuntimeError("remote archive did not provide Content-Length")
    return int(length)


def find_member(url: str, member_name: str) -> tuple[int, int, int, int]:
    size = remote_size(url)
    tail_size = min(size, 65_557)
    tail_offset = size - tail_size
    tail = request(url, start=tail_offset, end=size - 1)
    eocd_offset = tail.rfind(EOCD_SIGNATURE)
    if eocd_offset < 0:
        raise RuntimeError("ZIP end-of-central-directory record was not found")

    eocd = struct.unpack_from("<4s4H2LH", tail, eocd_offset)
    _, disk_number, central_disk, _, entries, central_size, central_offset, _ = eocd
    if disk_number != 0 or central_disk != 0:
        raise RuntimeError("multi-disk ZIP archives are not supported")
    if entries == 0xFFFF or central_size == 0xFFFFFFFF or central_offset == 0xFFFFFFFF:
        raise RuntimeError("ZIP64 archives are not supported")

    central = request(
        url,
        start=central_offset,
        end=central_offset + central_size - 1,
    )
    cursor = 0
    for _ in range(entries):
        if central[cursor : cursor + 4] != CENTRAL_SIGNATURE:
            raise RuntimeError("invalid central-directory entry")
        fields = struct.unpack_from("<4s6H3I5H2I", central, cursor)
        (
            _,
            _,
            _,
            _,
            compression,
            _,
            _,
            crc32,
            compressed_size,
            uncompressed_size,
            name_length,
            extra_length,
            comment_length,
            _,
            _,
            _,
            local_offset,
        ) = fields
        name_start = cursor + 46
        name = central[name_start : name_start + name_length].decode("utf-8")
        if name == member_name:
            return local_offset, compression, compressed_size, uncompressed_size, crc32
        cursor = name_start + name_length + extra_length + comment_length
    raise RuntimeError(f"member not found: {member_name}")


def extract(url: str, member_name: str, output_path: Path) -> None:
    local_offset, compression, compressed_size, uncompressed_size, expected_crc = find_member(
        url, member_name
    )
    local_header = request(url, start=local_offset, end=local_offset + 29)
    fields = struct.unpack("<4s5H3I2H", local_header)
    if fields[0] != LOCAL_SIGNATURE:
        raise RuntimeError("invalid local ZIP header")
    name_length, extra_length = fields[-2:]
    data_offset = local_offset + 30 + name_length + extra_length
    compressed = request(
        url,
        start=data_offset,
        end=data_offset + compressed_size - 1,
    )

    if compression == 0:
        data = compressed
    elif compression == 8:
        data = zlib.decompress(compressed, -zlib.MAX_WBITS)
    else:
        raise RuntimeError(f"unsupported ZIP compression method: {compression}")

    if len(data) != uncompressed_size:
        raise RuntimeError("extracted member size does not match the ZIP directory")
    actual_crc = binascii.crc32(data) & 0xFFFFFFFF
    if actual_crc != expected_crc:
        raise RuntimeError("extracted member CRC does not match the ZIP directory")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    temporary_path = output_path.with_suffix(output_path.suffix + ".tmp")
    temporary_path.write_bytes(data)
    os.replace(temporary_path, output_path)
    print(f"Extracted {member_name} -> {output_path} ({len(data)} bytes)")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("url")
    parser.add_argument("member")
    parser.add_argument("output", type=Path)
    arguments = parser.parse_args()
    try:
        extract(arguments.url, arguments.member, arguments.output)
    except Exception as error:  # Keep CI failure output concise and actionable.
        print(f"error: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
