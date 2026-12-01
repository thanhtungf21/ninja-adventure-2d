#!/usr/bin/env python3
"""Chạy một lệnh có giao diện (Godot có render) trên màn hình X ảo, không hiện lên màn hình chính.

Cách làm: tạo một cửa sổ X **không bao giờ map** trên màn hình hiện tại, cho Xephyr dùng nó làm
màn hình gốc (`-parent`), rồi chạy lệnh với DISPLAY trỏ vào Xephyr. Vì cửa sổ cha không hiện,
mọi thứ vẽ trong Xephyr không xuất hiện trên màn hình, không lấy focus. Ảnh chụp lấy từ GPU/khung
hình của chính ứng dụng (ví dụ `get_texture().get_image()` trong Godot) nên vẫn đúng.

    python3 tools/offscreen_display.py -- godot --path . --script res://tests/capture_prototype.gd -- out/

Cần: X11 (DISPLAY), Xephyr (gói xserver-xephyr), libX11. Không cần quyền root.
"""
import ctypes
import os
import subprocess
import sys
import time

WIDTH, HEIGHT = 1280, 720


def free_display() -> int:
    for number in range(60, 100):
        if not os.path.exists(f"/tmp/.X11-unix/X{number}") and not os.path.exists(f"/tmp/.X{number}-lock"):
            return number
    raise SystemExit("Không tìm được số display trống.")


def main() -> int:
    args = sys.argv[1:]
    if args and args[0] == "--":
        args = args[1:]
    if not args:
        print(__doc__)
        return 2
    if not os.environ.get("DISPLAY"):
        raise SystemExit("Cần phiên X11 (DISPLAY trống).")

    x11 = ctypes.CDLL("libX11.so.6")
    x11.XOpenDisplay.restype = ctypes.c_void_p
    x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
    x11.XDefaultRootWindow.restype = ctypes.c_ulong
    x11.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
    x11.XCreateSimpleWindow.restype = ctypes.c_ulong
    x11.XCreateSimpleWindow.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_int, ctypes.c_int,
                                        ctypes.c_uint, ctypes.c_uint, ctypes.c_uint, ctypes.c_ulong, ctypes.c_ulong]
    x11.XFlush.argtypes = [ctypes.c_void_p]
    x11.XDestroyWindow.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
    x11.XCloseDisplay.argtypes = [ctypes.c_void_p]

    host = x11.XOpenDisplay(None)
    if not host:
        raise SystemExit("Không mở được màn hình X hiện tại.")
    # Cửa sổ cha không map: không hiện, không có trong taskbar, không lấy focus.
    parent = x11.XCreateSimpleWindow(host, x11.XDefaultRootWindow(host), 0, 0, WIDTH, HEIGHT, 0, 0, 0)
    x11.XFlush(host)

    number = free_display()
    xephyr = subprocess.Popen(
        ["Xephyr", f":{number}", "-parent", hex(parent), "-screen", f"{WIDTH}x{HEIGHT}",
         "-no-host-grab", "-nolisten", "tcp", "-noreset"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        socket = f"/tmp/.X11-unix/X{number}"
        for _ in range(100):
            if os.path.exists(socket) or xephyr.poll() is not None:
                break
            time.sleep(0.05)
        if not os.path.exists(socket):
            raise SystemExit("Xephyr không khởi động được.")
        env = dict(os.environ, DISPLAY=f":{number}")
        env.pop("WAYLAND_DISPLAY", None)
        return subprocess.call(args, env=env)
    finally:
        xephyr.terminate()
        try:
            xephyr.wait(timeout=5)
        except subprocess.TimeoutExpired:
            xephyr.kill()
        x11.XDestroyWindow(host, parent)
        x11.XCloseDisplay(host)


if __name__ == "__main__":
    sys.exit(main())
