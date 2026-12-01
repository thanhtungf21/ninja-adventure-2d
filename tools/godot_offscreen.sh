#!/usr/bin/env bash
# Chạy Godot có render (chụp màn, quay hình) trên màn hình ảo,
# không bật cửa sổ lên màn hình đang làm việc.
#
#   tools/godot_offscreen.sh --path . --script res://tests/capture_prototype.gd -- <thư mục ra>
#
# Ưu tiên Xvfb nếu có. Không có thì dùng Xephyr gắn vào một cửa sổ X không bao giờ hiện
# (tools/offscreen_display.py), không cần quyền root.
# Test thường không cần render: dùng `godot --headless ...` trực tiếp.
# Biến GODOT chọn file chạy Godot (mặc định: `godot` trong PATH).
set -euo pipefail

GODOT="${GODOT:-godot}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if ! command -v "$GODOT" >/dev/null 2>&1; then
	echo "Không tìm thấy Godot. Đặt GODOT=/đường/dẫn/Godot_v4.7.2-stable_linux.x86_64" >&2
	exit 2
fi

if command -v xvfb-run >/dev/null 2>&1; then
	exec env -u WAYLAND_DISPLAY xvfb-run -a -s "-screen 0 1280x720x24 -nolisten tcp" \
		"$GODOT" --display-driver x11 --audio-driver Dummy "$@"
fi
if command -v Xephyr >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
	exec python3 "$HERE/offscreen_display.py" -- "$GODOT" --display-driver x11 --audio-driver Dummy "$@"
fi
echo "Không có Xvfb hay Xephyr, không chạy để tránh bật cửa sổ lên màn hình chính." >&2
echo "Cài một trong hai: sudo apt install xvfb   (hoặc xserver-xephyr)" >&2
exit 3
