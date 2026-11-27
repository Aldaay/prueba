#!/usr/bin/env python3
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


HOME = Path.home()
CONFIG = HOME / ".config"
WALLPAPERS = HOME / "Pictures" / "Wallpapers"
HYPRPAPER_CONFIG = CONFIG / "hypr" / "hyprpaper.conf"

PALETTES = {
    "Nero": {
        "background": "#141111",
        "background_alt": "#1d273b",
        "background_solid": "#21222c",
        "foreground": "#ffffff",
        "selected": "#1b61e3",
        "active": "#98c379",
        "urgent": "#e06c75",
        "inactive": "#0a49a1",
        "orange": "#ffb86c",
        "gray": "#44475a",
        "red": "#bd0a0d",
        "green": "#50fa7b",
        "yellow": "#e3c809",
        "cyan": "#8be9fd",
        "purple": "#bd93f9",
        "pink": "#ff79c6",
        "red_gray": "#ff6e6e",
        "bright_green": "#69ff94",
        "bright_yellow": "#ffffa5",
        "bright_cyan": "#a4ffff",
        "blue_gray": "#6272a4",
        "bright_purple": "#d6acff",
        "bright_pink": "#ff92df",
        "arch_blue": "#89b4fa",
        "css_background": "rgba(20, 20, 20, 0.3)",
    },
    "Dracula": {
        "background": "#282a36",
        "background_alt": "#44475a",
        "background_solid": "#21222c",
        "foreground": "#f8f8f2",
        "selected": "#bd93f9",
        "active": "#50fa7b",
        "urgent": "#ff5555",
        "inactive": "#6272a4",
        "orange": "#ffb86c",
        "gray": "#44475a",
        "red": "#ff5555",
        "green": "#50fa7b",
        "yellow": "#f1fa8c",
        "cyan": "#8be9fd",
        "purple": "#bd93f9",
        "pink": "#ff79c6",
        "red_gray": "#ff6e6e",
        "bright_green": "#69ff94",
        "bright_yellow": "#ffffa5",
        "bright_cyan": "#a4ffff",
        "blue_gray": "#6272a4",
        "bright_purple": "#d6acff",
        "bright_pink": "#ff92df",
        "arch_blue": "#89b4fa",
        "css_background": "rgba(40, 42, 54, 0.85)",
    },
    "Nord": {
        "background": "#2e3440",
        "background_alt": "#3b4252",
        "background_solid": "#2e3440",
        "foreground": "#eceff4",
        "selected": "#88c0d0",
        "active": "#a3be8c",
        "urgent": "#bf616a",
        "inactive": "#4c566a",
        "orange": "#d08770",
        "gray": "#4c566a",
        "red": "#bf616a",
        "green": "#a3be8c",
        "yellow": "#ebcb8b",
        "cyan": "#8fbcbb",
        "purple": "#b48ead",
        "pink": "#b48ead",
        "red_gray": "#bf616a",
        "bright_green": "#a3be8c",
        "bright_yellow": "#ebcb8b",
        "bright_cyan": "#8fbcbb",
        "blue_gray": "#5e81ac",
        "bright_purple": "#b48ead",
        "bright_pink": "#b48ead",
        "arch_blue": "#88c0d0",
        "css_background": "rgba(46, 52, 64, 0.85)",
    },
    "Wired": {
        "background": "#07110d",
        "background_alt": "#102019",
        "background_solid": "#0b1510",
        "foreground": "#d2f3df",
        "selected": "#38b878",
        "active": "#a3f7c2",
        "urgent": "#e06c75",
        "inactive": "#24523a",
        "orange": "#d99b69",
        "gray": "#35483c",
        "red": "#d85c62",
        "green": "#54d68b",
        "yellow": "#c5d875",
        "cyan": "#6ed6b0",
        "purple": "#8fae9a",
        "pink": "#d1849a",
        "red_gray": "#e27679",
        "bright_green": "#8cf0ad",
        "bright_yellow": "#e1f3a0",
        "bright_cyan": "#9af2d1",
        "blue_gray": "#527d69",
        "bright_purple": "#b2c9b8",
        "bright_pink": "#e6a5b5",
        "arch_blue": "#79cba2",
        "css_background": "rgba(7, 17, 13, 0.85)",
    },
}

CSS_NAMES = {
    "background": "css_background",
    "orange": "orange",
    "gray": "gray",
    "black": "background_solid",
    "red": "red",
    "green": "green",
    "yellow": "yellow",
    "cyan": "cyan",
    "blue": "selected",
    "darkBlue": "inactive",
    "purple": "purple",
    "pink": "pink",
    "white": "foreground",
    "red-gray": "red_gray",
    "brgreen": "bright_green",
    "bryellow": "bright_yellow",
    "brcyan": "bright_cyan",
    "blue-gray": "blue_gray",
    "brpurple": "bright_purple",
    "brpink": "bright_pink",
    "arch_blue": "arch_blue",
    "foreground": "foreground",
    "grey": "gray",
}

MONITORS = {
    "Pantalla integrada · eDP-1": "eDP-1",
    "Monitor externo · HDMI-A-1": "HDMI-A-1",
}


def atomic_write(path, contents):
    path.parent.mkdir(parents=True, exist_ok=True)
    mode = path.stat().st_mode if path.exists() else 0o644
    with tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", dir=path.parent, delete=False
    ) as temporary:
        temporary.write(contents)
        temporary_path = Path(temporary.name)
    os.chmod(temporary_path, mode)
    temporary_path.replace(path)


def rofi_menu(prompt, choices):
    result = subprocess.run(
        ["rofi", "-dmenu", "-i", "-p", prompt],
        input="\n".join(choices) + "\n",
        text=True,
        capture_output=True,
        check=False,
    )
    if result.returncode == 1:
        return None
    if result.returncode:
        raise subprocess.CalledProcessError(
            result.returncode, result.args, result.stdout, result.stderr
        )
    return result.stdout.strip() or None


def notify(message, error=False):
    command = shutil.which("notify-send")
    if command:
        subprocess.run(
            [command, "-u", "critical" if error else "normal", "Selector de temas", message],
            check=False,
        )
    else:
        print(message, file=sys.stderr if error else sys.stdout)


def apply_palette(name):
    palette = PALETTES[name]
    hypr_colors = (
        f"$theme_active_border = rgb({palette['selected'].lstrip('#')})\n"
        f"$theme_inactive_border = rgb({palette['inactive'].lstrip('#')})\n"
    )
    waybar_colors = "".join(
        f"@define-color {css_name} {palette[value_name]};\n"
        for css_name, value_name in CSS_NAMES.items()
    )
    rofi_colors = (
        "* {\n"
        f"    background: {palette['background']};\n"
        f"    background-alt: {palette['background_alt']};\n"
        f"    foreground: {palette['foreground']};\n"
        f"    selected: {palette['selected']};\n"
        f"    active: {palette['active']};\n"
        f"    urgent: {palette['urgent']};\n"
        "}\n"
    )

    atomic_write(CONFIG / "hypr" / "theme-colors.conf", hypr_colors)
    atomic_write(CONFIG / "waybar" / "theme-colors.css", waybar_colors)
    atomic_write(CONFIG / "rofi" / "themes" / "current-colors.rasi", rofi_colors)
    subprocess.run(["hyprctl", "reload"], check=True, capture_output=True, text=True)
    reload_waybar()
    notify(f"Colores aplicados: {name}")


def reload_waybar():
    pids = subprocess.run(
        ["pgrep", "-x", "waybar"], check=False, capture_output=True, text=True
    )
    if pids.returncode not in (0, 1):
        raise subprocess.CalledProcessError(pids.returncode, pids.args, pids.stdout, pids.stderr)
    for pid in pids.stdout.split():
        subprocess.run(["kill", "-USR2", pid], check=True)


def wallpaper_files():
    if not WALLPAPERS.is_dir():
        raise FileNotFoundError(f"No existe la carpeta de fondos: {WALLPAPERS}")
    files = sorted(
        path
        for path in WALLPAPERS.iterdir()
        if path.is_file() and path.suffix.lower() in {".png", ".jpg", ".jpeg", ".webp", ".avif"}
    )
    if not files:
        raise FileNotFoundError(f"No hay imágenes en {WALLPAPERS}")
    return files


def update_hyprpaper_config(monitor, wallpaper):
    if not HYPRPAPER_CONFIG.is_file():
        raise FileNotFoundError(f"No existe la configuración: {HYPRPAPER_CONFIG}")
    config = HYPRPAPER_CONFIG.read_text(encoding="utf-8")
    block_pattern = re.compile(r"wallpaper\s*\{[^}]*\}", re.DOTALL)
    found = False

    def replace_monitor_block(match):
        nonlocal found
        block = match.group(0)
        monitor_line = re.search(r"(?m)^\s*monitor\s*=\s*(\S+)\s*$", block)
        if not monitor_line or monitor_line.group(1) != monitor:
            return block
        found = True
        path_line = re.compile(r"(?m)^(\s*)path\s*=.*$")
        if path_line.search(block):
            return path_line.sub(lambda path_match: f"{path_match.group(1)}path = {wallpaper}", block, count=1)
        return block.rstrip()[:-1] + f"    path = {wallpaper}\n}}"

    config = block_pattern.sub(replace_monitor_block, config)
    if not found:
        config = config.rstrip() + (
            f"\n\nwallpaper {{\n    monitor = {monitor}\n    path = {wallpaper}\n}}\n"
        )
    atomic_write(HYPRPAPER_CONFIG, config)


def apply_wallpaper(monitor, wallpaper):
    update_hyprpaper_config(monitor, wallpaper)
    monitors = json.loads(
        subprocess.run(
            ["hyprctl", "-j", "monitors"], check=True, capture_output=True, text=True
        ).stdout
    )
    if any(item.get("name") == monitor for item in monitors):
        subprocess.run(
            ["hyprctl", "hyprpaper", "wallpaper", f"{monitor},{wallpaper}"],
            check=True,
            capture_output=True,
            text=True,
        )
        notify(f"Fondo actualizado en {monitor}")
    else:
        notify(f"Fondo guardado para {monitor}; se aplicará cuando esté conectado")


def main():
    action = rofi_menu(
        "Apariencia",
        ["Cambiar colores", "Fondo de pantalla"],
    )
    if action == "Cambiar colores":
        name = rofi_menu("Paleta", list(PALETTES))
        if name:
            apply_palette(name)
    elif action == "Fondo de pantalla":
        monitor_label = rofi_menu("Monitor", list(MONITORS))
        if not monitor_label:
            return
        files = wallpaper_files()
        wallpaper_name = rofi_menu("Fondo", [path.name for path in files])
        if wallpaper_name:
            wallpaper = next(path for path in files if path.name == wallpaper_name)
            apply_wallpaper(MONITORS[monitor_label], wallpaper)


if __name__ == "__main__":
    try:
        main()
    except (OSError, subprocess.CalledProcessError, ValueError, StopIteration) as error:
        details = getattr(error, "stderr", None)
        message = f"{error}\n{details}" if details else str(error)
        notify(message, error=True)
        raise SystemExit(1)
