#!/usr/bin/env python3
import json
import re
import subprocess
from pathlib import Path

ANSI_RE = re.compile(r"\x1b\[[0-9;]*m")
RESET = "\x1b[0m"


def vis_len(s: str) -> int:
    return len(ANSI_RE.sub("", s))


def pad_right(s: str, width: int) -> str:
    return s + " " * max(0, width - vis_len(s))


def center(s: str, width: int) -> str:
    pad = max(0, width - vis_len(s))
    left = pad // 2
    return " " * left + s + " " * (pad - left)


def load_logo_colors() -> dict[str, str]:
    cfg_path = Path.home() / ".config/fastfetch/config.jsonc"
    raw = re.sub(r"(?m)^\s*//.*$", "", cfg_path.read_text())
    cfg = json.loads(raw)
    colors = cfg.get("logo", {}).get("color", {})
    return {f"${k}": f"\x1b[{v}m" for k, v in colors.items()}


def load_logo() -> list[str]:
    logo_colors = load_logo_colors()
    logo_path = Path.home() / ".config/fastfetch/logo.txt"
    lines = []
    for raw in logo_path.read_text().splitlines():
        line = raw
        for tok, code in logo_colors.items():
            line = line.replace(tok, code)
        lines.append(line + RESET)
    return lines


def main() -> None:
    out = subprocess.check_output(
        ["fastfetch", "--logo", "none", "--pipe", "false"],
        text=True,
    )
    all_lines = out.splitlines()
    text_lines = [l for l in all_lines if ANSI_RE.sub("", l).strip()]
    # Color palette lines contain ANSI codes but only spaces when stripped
    palette_lines = [
        l for l in all_lines if not ANSI_RE.sub("", l).strip() and "\x1b[" in l
    ]

    title = text_lines[0]
    os_line = text_lines[2]
    items = text_lines[3:19]
    left_col = items[:8]
    right_col = items[8:]

    col1_w = max((vis_len(x) for x in left_col), default=0)
    col2_w = max((vis_len(x) for x in right_col), default=0)
    col_gap = 4
    total_w = col1_w + col_gap + col2_w

    info_lines = [
        center(title, total_w),
        center(os_line, total_w),
        "",
    ]
    for i in range(max(len(left_col), len(right_col))):
        l = left_col[i] if i < len(left_col) else ""
        r = right_col[i] if i < len(right_col) else ""
        info_lines.append(f"{pad_right(l, col1_w)}{' ' * col_gap}{r}")

    if palette_lines:
        info_lines.append("")
        for p in palette_lines:
            info_lines.append(center(p, total_w))

    logo = load_logo()
    logo_w = max((vis_len(l) for l in logo), default=0)
    logo_gap = 4

    top_pad = max(0, (len(info_lines) - len(logo)) // 2)
    padded_logo = [""] * top_pad + logo

    rows = max(len(padded_logo), len(info_lines))
    for i in range(rows):
        lg = padded_logo[i] if i < len(padded_logo) else ""
        inf = info_lines[i] if i < len(info_lines) else ""
        print(f"{pad_right(lg, logo_w)}{' ' * logo_gap}{inf}")


if __name__ == "__main__":
    main()
