#!/usr/bin/env bash
# Glass Islands for KDE Plasma 6 — installer
#
#   ./install.sh --light      Glass Islands Light only
#   ./install.sh --dark       Glass Islands Dark only
#   ./install.sh --auto       both, switching automatically with Plasma's light/dark mode
#
# Options:
#   --no-deps     don't install packages (you install them yourself)
#   --no-panels   don't restyle panels with Panel Colorizer
#   --fastfetch   also install the matching fastfetch config (your old one is backed up)
#   -y, --yes     don't ask questions
#
# Everything the installer changes is backed up first; ./uninstall.sh restores it.

set -euo pipefail

REPO_OWNER="Experience4793"
REPO_NAME="glass-islands-kde"
BRANCH="main"

MODE=""; DEPS=1; PANELS=1; FASTFETCH=0; YES=0
for a in "$@"; do
  case "$a" in
    --light|--dark|--auto) MODE="${a#--}" ;;
    --no-deps) DEPS=0 ;;
    --no-panels) PANELS=0 ;;
    --fastfetch) FASTFETCH=1 ;;
    -y|--yes) YES=1 ;;
    -h|--help) sed -n '2,16p' "$0" 2>/dev/null || echo "see README"; exit 0 ;;
    *) echo "Unknown option: $a (try --help)"; exit 1 ;;
  esac
done

c_b=$'\e[1;34m'; c_c=$'\e[36m'; c_y=$'\e[33m'; c_r=$'\e[31m'; c_0=$'\e[0m'
say(){ printf '%s==>%s %s\n' "$c_b" "$c_0" "$*"; }
note(){ printf '%s  ->%s %s\n' "$c_c" "$c_0" "$*"; }
warn(){ printf '%s  !!%s %s\n' "$c_y" "$c_0" "$*"; }
die(){ printf '%sError:%s %s\n' "$c_r" "$c_0" "$*"; exit 1; }
ask(){ [ "$YES" = 1 ] && return 0; local r; read -r -p "$1 [Y/n] " r </dev/tty || true; [[ -z "$r" || "$r" =~ ^[Yy] ]]; }

# ---------------------------------------------------------------- source files
SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -z "$SRC" ] || [ ! -d "$SRC/themes" ]; then
  [ "$REPO_OWNER" = "Experience4793" ] && die "run this from a clone of the repository"
  SRC="$(mktemp -d)"; trap 'rm -rf "$SRC"' EXIT
  say "Downloading Glass Islands"
  curl -fsSL "https://github.com/$REPO_OWNER/$REPO_NAME/archive/refs/heads/$BRANCH.tar.gz" | tar xz -C "$SRC" --strip-components=1
fi
T="$SRC/themes"

# ---------------------------------------------------------------- choose mode
if [ -z "$MODE" ]; then
  [ "$YES" = 1 ] && MODE=auto || {
    echo; echo "  1) Glass Islands Light"; echo "  2) Glass Islands Dark"; echo "  3) Both, switching with light/dark mode (recommended)"
    read -r -p "Which one? [3] " n </dev/tty || true
    case "${n:-3}" in 1) MODE=light ;; 2) MODE=dark ;; *) MODE=auto ;; esac; }
fi
say "Installing Glass Islands ($MODE)"

# ---------------------------------------------------------------- checks
command -v plasmashell >/dev/null || die "KDE Plasma isn't installed"
PV=$(plasmashell --version 2>/dev/null | grep -oE "[0-9]+" | head -1 || true)
[ "${PV:-0}" -ge 6 ] || die "Glass Islands needs Plasma 6 (found ${PV:-unknown})"
for c in kwriteconfig6 kreadconfig6 plasma-apply-lookandfeel python3; do command -v "$c" >/dev/null || die "missing $c"; done
QDBUS=$(command -v qdbus6 || command -v qdbus || true)
[ -n "$QDBUS" ] || warn "qdbus6 not found: panels and effects will apply after you log out and back in"
[ "${XDG_SESSION_TYPE:-}" = wayland ] || warn "Tested on Wayland; X11 should work but blur may differ"

# ---------------------------------------------------------------- dependencies
REPO_PKGS=(kvantum tela-circle-icon-theme-blue)
AUR_PKGS=(klassy-bin kwin-effects-better-blur-dx plasma6-applets-panel-colorizer)
OPT_PKGS=(ffmpeg)
have_pkg(){ pacman -Qq "$1" >/dev/null 2>&1; }
if [ "$DEPS" = 1 ]; then
  if command -v pacman >/dev/null; then
    missing=(); for p in "${REPO_PKGS[@]}" "${OPT_PKGS[@]}"; do have_pkg "$p" || missing+=("$p"); done
    if [ ${#missing[@]} -gt 0 ]; then
      say "Installing packages: ${missing[*]}"; sudo pacman -S --needed --noconfirm "${missing[@]}" || warn "pacman failed; continuing"
    fi
    helper=$(command -v paru || command -v yay || true)
    aur_missing=(); for p in "${AUR_PKGS[@]}"; do have_pkg "$p" || have_pkg "${p%-bin}" || have_pkg "${p}-git" || aur_missing+=("$p"); done
    if [ ${#aur_missing[@]} -gt 0 ]; then
      if [ -n "$helper" ]; then
        say "Installing AUR packages with $(basename "$helper"): ${aur_missing[*]}"
        "$helper" -S --needed "${aur_missing[@]}" || warn "some AUR packages failed; those parts will be skipped"
      else
        warn "No AUR helper (paru/yay). Install these yourself for the full look: ${aur_missing[*]}"
      fi
    fi
  else
    warn "Not an Arch-based system. Install these with your package manager:"
    warn "  Kvantum, Tela circle icons (blue), Klassy, KWin Better Blur DX, Panel Colorizer"
  fi
fi
HAVE_KLASSY=0; command -v klassy-settings >/dev/null && HAVE_KLASSY=1
HAVE_BLUR=0;   ls /usr/lib/qt6/plugins/kwin/effects/plugins/better_blur_dx.so >/dev/null 2>&1 && HAVE_BLUR=1
HAVE_PC=0;     [ -d /usr/share/plasma/plasmoids/luisbocanegra.panel.colorizer ] || [ -d "$HOME/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer" ] && HAVE_PC=1
HAVE_KV=0;     command -v kvantummanager >/dev/null && HAVE_KV=1
[ "$HAVE_KV" = 1 ] || warn "Kvantum missing: app windows won't get the glass style"

# ---------------------------------------------------------------- backup
DATA="$HOME/.local/share/glass-islands"; mkdir -p "$DATA/backups"
BK="$DATA/backups/before-glass-islands-$(date +%Y%m%d-%H%M%S).tar.gz"
say "Backing up your current settings"
( cd "$HOME" && tar czf "$BK" --ignore-failed-read \
    .config/kdeglobals .config/kwinrc .config/plasmarc .config/kscreenlockerrc .config/konsolerc \
    .config/plasma-org.kde.plasma.desktop-appletsrc .config/Kvantum/kvantum.kvconfig .config/klassy \
    .config/alacritty/alacritty.toml .config/fastfetch/config.jsonc .config/kcminputrc 2>/dev/null ) || true
echo "$BK" > "$DATA/last-backup"; note "$BK"

# ---------------------------------------------------------------- copy theme files
MAN="$DATA/manifest"; : > "$MAN"
inst(){ # inst <src> <dest-dir>
  mkdir -p "$2"; cp -r "$1" "$2/"; echo "$2/$(basename "$1")" >> "$MAN"; }
say "Installing theme files"
for f in "$T"/color-schemes/*.colors;          do inst "$f" "$HOME/.local/share/color-schemes"; done
for d in "$T"/plasma/desktoptheme/*/;          do inst "${d%/}" "$HOME/.local/share/plasma/desktoptheme"; done
for d in "$T"/plasma/look-and-feel/*/;         do inst "${d%/}" "$HOME/.local/share/plasma/look-and-feel"; done
for d in "$T"/kvantum/*/;                      do inst "${d%/}" "$HOME/.config/Kvantum"; done
for f in "$T"/konsole/*;                       do inst "$f" "$HOME/.local/share/konsole"; done
for d in "$T"/panel-colorizer/*/;              do inst "${d%/}" "$HOME/.config/panel-colorizer/presets"; done
for d in "$SRC"/plasmoids/*/;                  do inst "${d%/}" "$HOME/.local/share/plasma/plasmoids"; done
inst "$SRC/bin/glass-islands-sync" "$HOME/.local/bin"; chmod +x "$HOME/.local/bin/glass-islands-sync"
rm -rf "$HOME/.cache/ksvg-elements" "$HOME"/.cache/plasma_theme_*.kcache 2>/dev/null || true

# ---------------------------------------------------------------- wallpapers
LW=""; DW=""; CW=/usr/share/wallpapers/cachyos-wallpapers
if [ -f "$CW/wave.png" ]; then
  LW="$CW/wave.png"; DW="$CW/wave2.png"
  if [ -f "$CW/wave2.png" ] && command -v ffmpeg >/dev/null; then
    mkdir -p "$HOME/.local/share/wallpapers"; DW="$HOME/.local/share/wallpapers/glass-islands-deep.png"
    ffmpeg -loglevel error -y -i "$CW/wave2.png" \
      -vf "eq=gamma=0.72:contrast=1.08:saturation=0.85,curves=all='0/0 0.5/0.36 1/0.82'" "$DW" \
      && echo "$DW" >> "$MAN" || DW="$CW/wave2.png"
  fi
  note "wallpapers: $(basename "$LW") / $(basename "$DW")"
else
  note "CachyOS wave wallpapers not found: keeping your wallpaper (set one in the config file)"
fi

mkdir -p "$HOME/.config/glass-islands"
cat > "$HOME/.config/glass-islands/glass-islands.conf" <<EOF
# Glass Islands settings — edit and run:  glass-islands-sync light   (or dark)
MODE=$MODE
LIGHT_WALLPAPER="$LW"
DARK_WALLPAPER="$DW"
APPLY_PANELS=$([ "$PANELS" = 1 ] && [ "$HAVE_PC" = 1 ] && echo 1 || echo 0)
# LIGHT_KVANTUM=GlassIslandsLight      DARK_KVANTUM=GlassIslandsDark
# LIGHT_KONSOLE=GlassLight.profile     DARK_KONSOLE=GlassDark.profile
EOF
echo "$HOME/.config/glass-islands" >> "$MAN"

# ---------------------------------------------------------------- KWin: effects, blur, decorations
say "Setting up animations, blur and window decorations"
kw(){ kwriteconfig6 --file kwinrc --group "$1" --key "$2" "$3"; }
kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0.7
kw Plugins glideEnabled true; kw Plugins scaleEnabled false
kw Plugins magiclampEnabled true; kw Plugins squashEnabled false
kw Plugins slidingpopupsEnabled true; kw Plugins translucencyEnabled true
kw Effect-translucency MoveResize 85
if [ "$HAVE_BLUR" = 1 ]; then
  kw Plugins blurEnabled false; kw Plugins better_blur_dxEnabled true
  B=Effect-better_blur_dx
  kw $B BlurStrength 8; kw $B NoiseStrength 2; kw $B CornerRadius 12
  kw $B BlurMatching true; kw $B BlurNonMatching false
  kw $B BlurDecorations true; kw $B BlurMenus true; kw $B BlurDocks true
  kwriteconfig6 --file kwinrc --group $B --key WindowClasses $'alacritty\nkonsole\ndiscord\ncode\nspotify'
else
  warn "Better Blur not installed: using Plasma's standard blur"
fi
if [ "$HAVE_KLASSY" = 1 ]; then
  klassy-settings -w "Glassy Klassy" >/dev/null 2>&1 || true
  kwriteconfig6 --file klassy/klassyrc --group Windeco --key WindowCornerRadius 12
  kwriteconfig6 --file klassy/klassyrc --group Windeco --key RoundAllCornersWhenNoBorders true
else
  warn "Klassy not installed: window titlebars keep your current decoration"
  for f in "$HOME"/.local/share/plasma/look-and-feel/glass.islands.*/contents/defaults; do
    python3 -I - "$f" <<'EOF'
import re,sys; p=sys.argv[1]; s=open(p).read()
s=re.sub(r"\[kwinrc\]\[org.kde.kdecoration2\]\nlibrary=org.kde.klassy\ntheme=Klassy\n\n?","",s); open(p,"w").write(s)
EOF
  done
fi
if [ -n "$QDBUS" ]; then
  E="org.kde.KWin /Effects org.kde.kwin.Effects"
  for e in scale squash; do $QDBUS $E.unloadEffect $e >/dev/null 2>&1 || true; done
  [ "$HAVE_BLUR" = 1 ] && { $QDBUS $E.unloadEffect blur >/dev/null 2>&1 || true; $QDBUS $E.loadEffect better_blur_dx >/dev/null 2>&1 || true; }
  for e in glide magiclamp slidingpopups translucency; do $QDBUS $E.loadEffect $e >/dev/null 2>&1 || true; done
  $QDBUS org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
fi

# ---------------------------------------------------------------- panels
if [ "$PANELS" = 1 ] && [ "$HAVE_PC" = 1 ] && [ -n "$QDBUS" ]; then
  say "Turning your panels into glass islands"
  $QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
    panels().forEach(function(p){ if (!p.widgets("luisbocanegra.panel.colorizer").length) {
      var c=p.addWidget("luisbocanegra.panel.colorizer"); c.currentConfigGroup=["General"]; c.writeConfig("hideWidget", true); } });' >/dev/null 2>&1 \
    || warn "couldn't reach plasmashell; panels will be styled next time you run glass-islands-sync"
elif [ "$PANELS" = 1 ]; then
  warn "Panel Colorizer missing: panels keep their current look"
fi

# ---------------------------------------------------------------- terminals
A="$HOME/.config/alacritty"
if [ -f "$A/alacritty.toml" ]; then
  say "Theming Alacritty"
  for m in light dark; do cp "$T/alacritty/colors-$m.toml" "$A/glass-islands-$m.toml"; echo "$A/glass-islands-$m.toml" >> "$MAN"; done
  echo "$A/glass-islands-active.toml" >> "$MAN"
  python3 -I - "$A/alacritty.toml" <<'EOF'
import re, sys
p = sys.argv[1]; s = open(p).read(); imp = '"~/.config/alacritty/glass-islands-active.toml"'
if "glass-islands-active.toml" not in s:
    if re.search(r"^import\s*=\s*\[", s, re.M):
        s = re.sub(r"^(import\s*=\s*\[)", r"\1" + imp + ", ", s, count=1, flags=re.M)
    elif re.search(r"^\[general\]\s*$", s, re.M):
        s = re.sub(r"^(\[general\]\s*\n)", r"\1import = [" + imp + "]\n", s, count=1, flags=re.M)
    else:
        s = "[general]\nimport = [" + imp + "]\n\n" + s
    open(p, "w").write(s)
if re.search(r"^\[colors\.(primary|normal)\]", s, re.M):
    print("  !! your alacritty.toml has its own [colors]; they override the theme. Remove them to use Glass Islands colours.")
EOF
fi

if [ "$FASTFETCH" = 1 ]; then
  mkdir -p "$HOME/.config/fastfetch"
  [ -f "$HOME/.config/fastfetch/config.jsonc" ] && cp "$HOME/.config/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc.before-glass-islands"
  cp "$T/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"; note "fastfetch config installed"
fi

# ---------------------------------------------------------------- apply
systemctl --user disable --now glass-islands-sync.service >/dev/null 2>&1 || true
case "$MODE" in
  light|dark)
    say "Applying Glass Islands ${MODE^}"
    plasma-apply-lookandfeel -a "glass.islands.$MODE" >/dev/null
    "$HOME/.local/bin/glass-islands-sync" "$MODE" ;;
  auto)
    say "Pairing light and dark, and enabling automatic switching"
    kwriteconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel glass.islands.light
    kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel glass.islands.dark
    cur=$(gdbus call --session --dest org.freedesktop.portal.Desktop --object-path /org/freedesktop/portal/desktop \
          --method org.freedesktop.portal.Settings.ReadOne org.freedesktop.appearance color-scheme 2>/dev/null | grep -oE 'uint32 [0-9]' | awk '{print $2}' || true)
    [ "$cur" = 1 ] && m=dark || m=light
    plasma-apply-lookandfeel -a "glass.islands.$m" >/dev/null
    "$HOME/.local/bin/glass-islands-sync" "$m"
    mkdir -p "$HOME/.config/systemd/user"
    cp "$SRC/systemd/glass-islands-sync.service" "$HOME/.config/systemd/user/"
    echo "$HOME/.config/systemd/user/glass-islands-sync.service" >> "$MAN"
    systemctl --user daemon-reload
    systemctl --user enable --now glass-islands-sync.service >/dev/null 2>&1 || warn "couldn't start the switching service" ;;
esac

if [ -n "$QDBUS" ] && ask "Restart the Plasma shell now so everything picks up the new style?"; then
  systemctl --user restart plasma-plasmashell 2>/dev/null || { kquitapp6 plasmashell >/dev/null 2>&1; (plasmashell >/dev/null 2>&1 &) ; }
fi

echo
say "Done. Glass Islands ${MODE^} is installed."
note "Log out and back in once so every app picks up the Kvantum glass style."
note "New: add the Today widget from Add Widgets → Glass Islands Today"
[ "$MODE" = auto ] && note "Switch with System Settings → Colors & Themes → Global Theme, or run: glass-islands-sync toggle"
note "Undo everything with ./uninstall.sh (your backup: $BK)"
