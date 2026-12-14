#!/usr/bin/env python3
"""Assemble the repo's themes/ folder from the locally tuned Glass Islands setup.

Re-run after tweaking the live themes to refresh the repo copy. Renames the
Waypoint-derived pieces to "Glass Islands" so the published theme is clearly a
separate (derived) work, and keeps every upstream licence file.
"""
import json, os, re, shutil, sys
from pathlib import Path

HOME = Path.home()
REPO = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent)
T = REPO / "themes"
if T.exists():
    shutil.rmtree(T)

MODES = {
    "light": dict(V="Light", scheme_src="Waypoint-Glass-Light", style_src="waypoint-light-glass",
                  kv_src="WaypointGlassLight", icons="Tela-circle-blue"),
    "dark":  dict(V="Dark",  scheme_src="Waypoint-Glass-Dark",  style_src="waypoint-dark-glass",
                  kv_src="WaypointGlass",      icons="Tela-circle-blue-dark"),
}

def put(rel, text):
    p = T / rel; p.parent.mkdir(parents=True, exist_ok=True); p.write_text(text)

for m, c in MODES.items():
    V = c["V"]
    scheme_id, style_id, kv_id, lnf_id = f"GlassIslands-{V}", f"glass-islands-{m}", f"GlassIslands{V}", f"glass.islands.{m}"

    # --- colour scheme -------------------------------------------------------
    s = (HOME / f".local/share/color-schemes/{c['scheme_src']}.colors").read_text()
    s = re.sub(r"^Name=.*$", f"Name=Glass Islands {V}", s, flags=re.M)
    put(f"color-schemes/{scheme_id}.colors", s)

    # --- Plasma style --------------------------------------------------------
    src = HOME / f".local/share/plasma/desktoptheme/{c['style_src']}"
    dst = T / f"plasma/desktoptheme/{style_id}"
    shutil.copytree(src, dst)
    md = json.loads((dst / "metadata.json").read_text())
    md["KPlugin"].update(Id=style_id, Name=f"Glass Islands {V}",
                         Description=f"Glass Islands {V}: Waypoint {V} Plasma Style with a blue accent and a soft underline task indicator",
                         Authors=[{"Name": "Glass Islands contributors"}, {"Name": "The Linux Workbench (Waypoint)"}])
    (dst / "metadata.json").write_text(json.dumps(md, indent=1))
    cr = dst / "CREDITS"
    cr.write_text("Glass Islands " + V + " Plasma Style: modified from the Waypoint Plasma Style\n"
                  "(blue accent instead of amber, softer active-task indicator).\n\n" + (cr.read_text() if cr.exists() else ""))

    # --- Kvantum -------------------------------------------------------------
    ksrc = HOME / f".config/Kvantum/{c['kv_src']}"
    kdst = T / f"kvantum/{kv_id}"; kdst.mkdir(parents=True)
    for f in ksrc.iterdir():
        name = f.name.replace(c["kv_src"], kv_id)
        shutil.copy(f, kdst / name)
    kv = kdst / f"{kv_id}.kvconfig"
    kv.write_text(re.sub(r"^comment=.*$",
                         f"comment=Glass Islands {V}: modified from Waypoint {V} (blue accent, cyan selection, rounder menus, more translucency)",
                         kv.read_text(), flags=re.M))

    # --- Global theme (look-and-feel) ---------------------------------------
    ld = T / f"plasma/look-and-feel/{lnf_id}/contents"; ld.mkdir(parents=True)
    shutil.copy(T / f"color-schemes/{scheme_id}.colors", ld / "colors")
    (ld.parent / "metadata.json").write_text(json.dumps({
        "KPackageStructure": "Plasma/LookAndFeel",
        "KPlugin": {"Authors": [{"Name": "Glass Islands contributors"}], "Category": "",
                    "Description": f"Glass Islands {V}: translucent, blurred, rounded KDE Plasma theme.",
                    "Id": lnf_id, "License": "GPL-3.0-or-later", "Name": f"Glass Islands {V}", "Version": "1.0", "Website": ""},
        "X-Plasma-APIVersion": "2", "X-Plasma-MainScript": "defaults"}, indent=1))
    (ld / "defaults").write_text(f"""[kdeglobals][General]
ColorScheme={scheme_id}

[kdeglobals][Icons]
Theme={c['icons']}

[kdeglobals][KDE]
widgetStyle=kvantum

[plasmarc][Theme]
name={style_id}

[kwinrc][WindowSwitcher]
LayoutName=org.kde.breeze.desktop

[kwinrc][org.kde.kdecoration2]
library=org.kde.klassy
theme=Klassy

[ksplashrc][KSplash]
Engine=KSplashQML
Theme=org.kde.breeze.desktop
""")

    # --- Konsole ---------------------------------------------------------------
    for ext in ("colorscheme", "profile"):
        shutil.copy(HOME / f".local/share/konsole/Glass{V}.{ext}", T / "konsole" / f"Glass{V}.{ext}") \
            if (T / "konsole").exists() else ((T / "konsole").mkdir(parents=True), shutil.copy(HOME / f".local/share/konsole/Glass{V}.{ext}", T / "konsole" / f"Glass{V}.{ext}"))

    # --- Alacritty -------------------------------------------------------------
    (T / "alacritty").mkdir(exist_ok=True)
    shutil.copy(HOME / f".config/alacritty/colors-{m}.toml", T / f"alacritty/colors-{m}.toml")

    # --- Panel Colorizer preset -------------------------------------------------
    pdst = T / f"panel-colorizer/Glass Islands {V}"; pdst.mkdir(parents=True)
    shutil.copy(HOME / f".config/panel-colorizer/presets/Glass Islands {V}/settings.json", pdst / "settings.json")

# fastfetch (optional extra)
(T / "fastfetch").mkdir()
shutil.copy(HOME / ".config/fastfetch/config.jsonc", T / "fastfetch/config.jsonc")

# licences for derived Kvantum / global-theme parts
lic = HOME / ".config/Kvantum/WaypointDark/COPYING"
for d in (T / "kvantum").iterdir():
    if not (d / "COPYING").exists(): shutil.copy(lic, d / "COPYING")
for d in (T / "plasma/look-and-feel").iterdir():
    shutil.copy(lic, d / "COPYING")

# sanity: no personal paths or leftover Waypoint ids in the published copy
bad = []
for p in T.rglob("*"):
    if p.is_file() and p.suffix not in (".svgz", ".png", ".jpg"):
        t = p.read_text(errors="ignore")
        if str(HOME) in t or "Waypoint-Glass" in t or "waypoint-dark-glass" in t or "waypoint-light-glass" in t:
            bad.append(str(p.relative_to(REPO)))
print("themes built in", T)
print("files:", sum(1 for _ in T.rglob('*') if _.is_file()))
print("leftover personal/old ids:", bad or "none")
