#!/usr/bin/env bash
# Glass Islands — uninstaller. Removes the installed theme files and restores the settings
# backup taken at install time. Packages (Kvantum, Klassy, Better Blur, …) are left installed.
set -uo pipefail
DATA="$HOME/.local/share/glass-islands"
YES=0; [ "${1:-}" = "-y" ] && YES=1
ask(){ [ "$YES" = 1 ] && return 0; local r; read -r -p "$1 [Y/n] " r </dev/tty || true; [[ -z "$r" || "$r" =~ ^[Yy] ]]; }

[ -d "$DATA" ] || { echo "Glass Islands doesn't look installed."; exit 0; }

systemctl --user disable --now glass-islands-sync.service >/dev/null 2>&1

BK=$(cat "$DATA/last-backup" 2>/dev/null || true)
if [ -n "$BK" ] && [ -f "$BK" ] && ask "Restore the settings you had before installing ($BK)?"; then
  tar xzf "$BK" -C "$HOME" && echo "==> settings restored"
  LNF=$(kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage)
  case "$LNF" in ""|glass.islands.*) LNF=org.kde.breeze.desktop ;; esac
else
  LNF=org.kde.breeze.desktop
fi
# leave Plasma on a theme that still exists
plasma-apply-lookandfeel -a "$LNF" >/dev/null 2>&1 || plasma-apply-lookandfeel -a org.kde.breeze.desktop >/dev/null 2>&1
kv="$HOME/.config/Kvantum/kvantum.kvconfig"; grep -q 'GlassIslands' "$kv" 2>/dev/null && rm -f "$kv"
kwriteconfig6 --file kdeglobals --group KDE --key DefaultLightLookAndFeel --delete 2>/dev/null
kwriteconfig6 --file kdeglobals --group KDE --key DefaultDarkLookAndFeel --delete 2>/dev/null

if [ -f "$DATA/manifest" ]; then
  while IFS= read -r p; do
    case "$p" in "$HOME"/*) rm -rf -- "$p" ;; esac
  done < "$DATA/manifest"
fi
systemctl --user daemon-reload 2>/dev/null
echo "==> Glass Islands removed. Backups are kept in $DATA/backups."
echo "    Log out and back in to finish."
