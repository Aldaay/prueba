#!/usr/bin/env python3
import json
import os
import signal
import subprocess
import time
from pathlib import Path


CONFIG_DIR = Path.home() / ".config" / "waybar"
REVEAL_CONFIG = CONFIG_DIR / "reveal-config.jsonc"
REVEAL_STYLE = CONFIG_DIR / "reveal-style.css"
EDGE_TOLERANCE = 2
ARROW_HALF_WIDTH = 36
ARROW_HEIGHT = 32
POLL_INTERVAL = 0.12

running = True


def stop_watching(_signum, _frame):
    global running
    running = False


def hyprctl_json(*args):
    result = subprocess.run(
        ["hyprctl", "-j", *args],
        check=True,
        capture_output=True,
        text=True,
    )
    return json.loads(result.stdout)


def cursor_at_top_center(cursor, monitors, arrow_visible):
    for monitor in monitors:
        center_x = monitor["x"] + monitor["width"] / 2
        x_inside = abs(cursor["x"] - center_x) <= ARROW_HALF_WIDTH
        if arrow_visible:
            y_inside = monitor["y"] - EDGE_TOLERANCE <= cursor["y"] <= (
                monitor["y"] + ARROW_HEIGHT
            )
        else:
            y_inside = monitor["y"] - EDGE_TOLERANCE <= cursor["y"] <= (
                monitor["y"] + EDGE_TOLERANCE
            )
        if x_inside and y_inside:
            return True
    return False


def main():
    global running
    signal.signal(signal.SIGTERM, stop_watching)
    signal.signal(signal.SIGINT, stop_watching)

    revealer = subprocess.Popen(
        [
            "waybar",
            "--config",
            str(REVEAL_CONFIG),
            "--style",
            str(REVEAL_STYLE),
        ]
    )
    arrow_visible = False

    try:
        time.sleep(0.3)
        if revealer.poll() is not None:
            raise RuntimeError("Waybar terminó antes de iniciar la flecha")

        monitors = hyprctl_json("monitors")
        next_monitor_refresh = time.monotonic() + 1
        while running:
            if revealer.poll() is not None:
                raise RuntimeError("La barra indicadora de Waybar se cerró")
            now = time.monotonic()
            if now >= next_monitor_refresh:
                monitors = hyprctl_json("monitors")
                next_monitor_refresh = now + 1

            cursor = hyprctl_json("cursorpos")
            should_show = cursor_at_top_center(cursor, monitors, arrow_visible)
            if should_show != arrow_visible:
                os.kill(revealer.pid, signal.SIGUSR1)
                arrow_visible = should_show
            time.sleep(POLL_INTERVAL)
    finally:
        if revealer.poll() is None:
            revealer.terminate()
            try:
                revealer.wait(timeout=2)
            except subprocess.TimeoutExpired:
                revealer.kill()
                revealer.wait()


if __name__ == "__main__":
    main()
