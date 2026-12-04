"""Smoke test the Windows plug-in operations with Lightroom SDK stubs."""
import base64
import os
from pathlib import Path
import struct
import subprocess
import tempfile

from lupa.lua51 import LuaRuntime
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = ROOT / "AnamorphicDesqueeze.lrplugin"


def make_dng(path):
    """Write a small uncompressed CFA TIFF with DNG metadata."""
    tags = [
        (256, 4, 1, 16), (257, 4, 1, 16), (258, 3, 1, 8),
        (259, 3, 1, 1), (262, 3, 1, 32803), (273, 4, 1, 0),
        (274, 3, 1, 6), (277, 3, 1, 1), (278, 4, 1, 16),
        (279, 4, 1, 256), (284, 3, 1, 1),
        (33421, 3, 2, 0x00020002), (33422, 1, 4, 0x02010100),
        (50706, 1, 4, 0x00000401), (50718, 5, 2, 0),
    ]
    extra = 8 + 2 + len(tags) * 12 + 4
    values = {273: extra + 16, 50718: extra}
    data = b"II" + struct.pack("<HIH", 42, 8, len(tags))
    data += b"".join(struct.pack("<HHII", tag, kind, count, values.get(tag, value))
                     for tag, kind, count, value in tags)
    data += struct.pack("<IIIII", 0, 1, 1, 1, 1) + bytes(range(256))
    path.write_bytes(data)


def run_command(command):
    assert len(command) < 8191, "Windows command exceeds cmd.exe limit"
    return subprocess.run("cmd.exe /d /s /c " + command.decode("ascii"),
                          check=False).returncode


def read_file(path):
    return Path(os.fsdecode(path)).read_bytes()


def file_type(path):
    path = Path(os.fsdecode(path))
    if path.is_file():
        return b"file"
    if path.is_dir():
        return b"directory"
    return False


def join_path(base, child):
    return os.fsencode(Path(os.fsdecode(base)) / os.fsdecode(child))


def main():
    lua = LuaRuntime(encoding=None)
    globals_ = lua.globals()
    globals_.win_execute = run_command
    globals_.win_read = read_file
    globals_.win_exists = file_type
    globals_.win_join = join_path
    globals_.win_base64 = base64.b64encode
    globals_.plugin_path = os.fsencode(PLUGIN)
    lua.execute(b"""
        WIN_ENV = true
        _PLUGIN = { path = plugin_path }
        package.path = plugin_path .. "/?.lua;" .. package.path
        function LOC(value) return value:match("=(.*)$") end
        local sdk = {
            LrFileUtils = { exists = win_exists, readFile = win_read },
            LrPathUtils = { child = win_join },
            LrStringUtils = { encodeBase64 = win_base64 },
            LrTasks = { execute = win_execute, pcall = pcall },
        }
        function import(name) return assert(sdk[name], name) end
    """)

    run = lua.eval(b"""function(original, staged, copy, jpeg, before, after, log)
        local platform = require "Platform"
        local metadata = require "DngMetadata"
        local exif = assert(platform.findExifTool(log), platform.readText(log))
        local initial = metadata.read(exif, original, log)
        assert(initial.scale == "1/1 1/1" and initial.orientation == 6)
        local stamp = assert(platform.sourceStamp(original, log), platform.readText(log))
        assert(platform.stageOriginal(original, staged, log) == 0, platform.readText(log))
        local target = metadata.target("1.5", "vertical")
        assert(metadata.adjust(exif, staged, staged, log, target, false) == "processed")
        assert(platform.replaceOriginal(staged, original, "stale stamp", log) ~= 0)
        assert(metadata.read(exif, original, log).scale == initial.scale)
        assert(platform.replaceOriginal(staged, original, stamp, log) == 0, platform.readText(log))
        local written = metadata.read(exif, original, log)
        assert(written.scale == target and written.previous == initial.scale and written.orientation == 6)
        assert(metadata.adjust(exif, original, original, log, nil, true) == "processed")
        local restored = metadata.read(exif, original, log)
        assert(restored.scale == initial.scale and not restored.previous and restored.orientation == 6)
        assert(metadata.adjust(exif, original, copy, log, target, false) == "processed")
        assert(metadata.read(exif, copy, log).scale == target)
        assert(metadata.read(exif, original, log).scale == initial.scale)
        assert(platform.imageSize(jpeg, log) == 0, platform.readText(log))
        assert(platform.readText(log):find("pixelWidth: 120", 1, true))
        assert(platform.renderPreview(jpeg, before, 120, 80, 330, 210, log) == 0, platform.readText(log))
        assert(platform.renderPreview(jpeg, after, 180, 80, 330, 210, log) == 0, platform.readText(log))
    end""")

    with tempfile.TemporaryDirectory(prefix="SqueezeMark-") as directory:
        root = Path(directory)
        original = root / "Fotó & Épreuve % ' 測試.dng"
        copy = root / "Entzerrt 測試.dng"
        staged, jpeg, log = (root / name for name in ("staged.dng", "source.jpg", "output.log"))
        before, after = root / "before.jpg", root / "after.jpg"
        make_dng(original)
        Image.new("RGB", (120, 80), "white").save(jpeg)
        run(*(os.fsencode(path) for path in (original, staged, copy, jpeg, before, after, log)))

        for image, expected_width in ((before, 120), (after, 180)):
            with Image.open(image) as rendered:
                assert rendered.size == (330, 210)
                row = [x for x in range(330) if rendered.getpixel((x, 105))[0] > 128]
                assert len(row) == expected_width, (image, len(row))

        assert not staged.exists()
        assert {file.name for file in root.glob("*.dng")} == {original.name, copy.name}
    print("Windows ExifTool, UTF-8 paths, in-place write/undo, conflict protection, copy and JPEG preview passed")


if __name__ == "__main__":
    main()
