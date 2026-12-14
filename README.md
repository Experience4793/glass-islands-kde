# Glass Islands for KDE Plasma 6

Frosted-glass windows and menus, panels that float as rounded islands, and smooth animations.
Comes in **Light**, **Dark**, or **Auto**: both themes, switching with Plasma's light/dark mode.

**Website and previews:** https://Experience4793.github.io/glass-islands-kde/

![Glass Islands switching between light and dark](docs/img/auto.webp)

## Install

Pick one:

```bash
# Light only
curl -fsSL https://raw.githubusercontent.com/Experience4793/glass-islands-kde/main/install.sh | bash -s -- --light

# Dark only
curl -fsSL https://raw.githubusercontent.com/Experience4793/glass-islands-kde/main/install.sh | bash -s -- --dark

# Both, switching automatically (recommended)
curl -fsSL https://raw.githubusercontent.com/Experience4793/glass-islands-kde/main/install.sh | bash -s -- --auto
```

Or clone the repository and run `./install.sh` (it asks which one you want).

| Option | What it does |
|---|---|
| `--light` / `--dark` / `--auto` | Which variant to install |
| `--no-deps` | Don't install packages |
| `--no-panels` | Don't restyle your panels |
| `--fastfetch` | Also install the matching fastfetch config (yours is backed up) |
| `-y` | Don't ask questions |

### Requirements

- KDE Plasma 6 (tested on 6.8, Wayland)
- For automatic package install: an Arch-based distro (CachyOS, Arch, EndeavourOS) with `paru` or `yay`.
  The installer adds `kvantum`, `tela-circle-icon-theme-blue`, `ffmpeg`, and from the AUR `klassy-bin`,
  `kwin-effects-better-blur-dx` and `plasma6-applets-panel-colorizer`.
- On other distros, install Kvantum, Klassy, KWin Better Blur DX, Panel Colorizer and the Tela Circle (blue)
  icons yourself, then run `./install.sh --no-deps`. Missing pieces are skipped with a warning.

> **Better Blur** is built for one exact KWin version. If blur disappears after a Plasma update,
> rebuild it: `paru -S kwin-effects-better-blur-dx`.

## What it changes

- **Global themes** `Glass Islands Light` / `Dark`: color scheme (blue accent), Plasma style
  (soft underline task indicator), Tela Circle icons, Klassy titlebars
- **Kvantum** `GlassIslandsLight` / `Dark`: translucent, blurred app windows, rounded menus and
  tooltips, cyan-green selection
- **KWin**: glide and Magic Lamp animations, Better Blur, 12px window corners, animation speed 0.7
- **Panels**: a Panel Colorizer preset that turns each widget into a floating glass pill
- **Terminals**: Konsole schemes and profiles, Alacritty colors (added with an `import`, your config stays)
- **Wallpaper**: on CachyOS, the `wave` wallpaper for light and a darkened version, generated locally, for dark.
  Elsewhere your wallpaper is left alone; set one in `~/.config/glass-islands/glass-islands.conf`.

### Auto mode

Both global themes are registered as Plasma's light/dark pair. A small user service
(`glass-islands-sync.service`) follows the system light/dark preference and switches what a global theme
can't: Kvantum, panels, wallpaper and lock screen, Konsole, Alacritty and GTK. It works however you switch:
Global Theme settings, Plasma's day/night schedule, or `glass-islands-sync toggle`.

## Tweak it

| What | Where |
|---|---|
| App and menu transparency | Kvantum Manager → Configure Active Theme → Compositing & General Look |
| Titlebar opacity and corners | System Settings → Window Decorations → Klassy |
| Blur strength and which apps get blur | System Settings → Desktop Effects → Better Blur |
| Panel pill colors and opacity | Panel Colorizer settings (presets "Glass Islands Light/Dark") |
| Wallpapers, Kvantum/Konsole names per mode | `~/.config/glass-islands/glass-islands.conf` |

Kvantum keeps separate light and dark themes, so set the slider in each mode.

## Uninstall

```bash
./uninstall.sh
```

Restores the settings backed up at install time (kept in `~/.local/share/glass-islands/backups/`),
removes the installed theme files and stops the switching service. Packages stay installed.

## Credits and license

Glass Islands is a modified version of **Waypoint** for KDE Plasma by The Linux Workbench. The Kvantum themes,
global themes and color schemes are GPL-3.0-or-later; the Plasma styles are LGPL-2.0-or-later, based on
KDE Breeze. Each keeps its upstream `COPYING` file. Changes from Waypoint: blue accent and cyan-green selection
instead of amber, more translucency, rounded menus and tooltips, a softer task indicator, and the island panel
and terminal styling. The installer and sync scripts are GPL-3.0-or-later.

Uses [Kvantum](https://github.com/tsujan/Kvantum), [Klassy](https://github.com/paulmcauley/klassy),
[KWin Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx),
[Panel Colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer) and the
[Tela Circle icons](https://github.com/vinceliuice/Tela-circle-icon-theme).
The wallpapers shown come from the CachyOS wallpaper collection and are **not** included here.
