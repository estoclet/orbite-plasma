#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Eric STOCLET (Stoelabs) <https://stoelabs.fr>
# SPDX-License-Identifier: GPL-3.0-or-later
# Refait les captures de docs/captures/ dans une session Plasma isolée et invisible :
# dossier personnel neuf, bus D-Bus séparé, KWin virtuel 1920×1080. Votre session n'est pas touchée.
# Usage : tools/captures.sh   (nécessite spectacle, konsole, kate, fastfetch)
set -u
DEPOT="$(cd "$(dirname "$0")/.." && pwd)"
B="$(mktemp -d)"
trap 'rm -rf "$B"' EXIT
mkdir -p "$B/home/.local/share/icons" "$B/run" "$B/captures" "$B/shims"
chmod 700 "$B/run"
# Icônes Candy Icons de l'utilisateur, si présentes.
for d in "${XDG_DATA_HOME:-$HOME/.local/share}/icons/candy-icons" "$HOME/.icons/candy-icons"; do
  [ -d "$d" ] && cp -R "$d" "$B/home/.local/share/icons/" && break
done
printf '#!/bin/sh\nexit 0\n' > "$B/shims/systemctl"; chmod +x "$B/shims/systemctl"
export B DEPOT HOME="$B/home" XDG_RUNTIME_DIR="$B/run" XDG_CONFIG_HOME="$B/home/.config" \
       XDG_DATA_HOME="$B/home/.local/share" XDG_CACHE_HOME="$B/home/.cache" XDG_STATE_HOME="$B/home/.local/state" \
       XDG_CURRENT_DESKTOP=KDE KDE_FULL_SESSION=true KDE_SESSION_VERSION=6 XDG_SESSION_TYPE=wayland \
       QT_QPA_PLATFORM=wayland WAYLAND_DISPLAY=orbite-test PATH="$B/shims:$PATH"
unset DISPLAY SESSION_MANAGER DBUS_SESSION_BUS_ADDRESS
cat > "$B/scenario.sh" <<'SCENARIO'
C="$B/captures"
etape() { echo "=== $(date +%T) $*"; }
attendre_bus() { for _ in $(seq 60); do qdbus6 "$1" >/dev/null 2>&1 && return 0; sleep 0.5; done; echo "ÉCHEC : $1 absent"; return 1; }
plasma() { qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
capture() { sleep "${2:-6}"; timeout 30 spectacle -b -n -f -o "$C/$1.png" && echo "capture $1 : OK" || echo "capture $1 : ÉCHEC"; }

etape "KWin virtuel"
kwin_wayland --virtual --width 1920 --height 1080 --socket orbite-test --no-lockscreen > "$B/kwin.log" 2>&1 &
for _ in $(seq 60); do [ -S "$XDG_RUNTIME_DIR/orbite-test" ] && break; sleep 0.5; done
attendre_bus org.kde.KWin || exit 1

etape "Plasma"
plasmashell --no-respawn > "$B/plasmashell.log" 2>&1 &
attendre_bus org.kde.plasmashell || exit 1
sleep 8

etape "Installation d'Orbite"
"$DEPOT/installer.sh" --panneaux; echo "installer rc=$?"

etape "Panneaux comme l'original : dock en bas, zone de notification en haut"
plasma "panels().forEach(function(p){p.widgets().forEach(function(w){if(w.type=='org.kde.plasma.systemtray'||w.type=='org.kde.plasma.digitalclock'||w.type=='org.kde.plasma.showdesktop')w.remove();});});"
plasma "var p=new Panel; p.location='top'; p.height=36; p.alignment='right'; p.lengthMode='fit'; p.floating=true; p.opacity='translucent'; p.addWidget('org.kde.plasma.systemtray'); p.addWidget('org.kde.plasma.digitalclock');"
kwriteconfig6 --file katerc --group General --key "Show Url Nav Bar" false
# Redémarre Plasma pour qu'il relise tous les réglages.
kquitapp6 plasmashell >/dev/null 2>&1; sleep 2
plasmashell --no-respawn >> "$B/plasmashell.log" 2>&1 &
attendre_bus org.kde.plasmashell
capture 01-bureau 14

placer() { # classe x y largeur hauteur
  printf 'workspace.windowList().forEach(function(w){if(String(w.resourceClass).indexOf("%s")>=0){w.frameGeometry={x:%d,y:%d,width:%d,height:%d};}});' "$@" > "$B/placer.js"
  id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$B/placer.js" "placer-$RANDOM")
  qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run >/dev/null
  sleep 1; qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.stop >/dev/null 2>&1
}

etape "Konsole"
cp "$DEPOT/tools/generer-fond.py" "$HOME/generer-fond.py"
printf "PS1='\\\\[\\\\e[38;2;231;161;254m\\\\]orbite\\\\[\\\\e[0m\\\\] \\\\w ❯ '\n" > "$HOME/.bashrc-demo"
konsole --separate --workdir "$HOME" -e bash -c 'clear; fastfetch --structure OS:Kernel:DE:WM:Theme:Icons:Font:Cursor:Terminal:TerminalFont:CPU:Memory:Break:Colors; exec bash --rcfile "$HOME/.bashrc-demo" -i' &
pid_konsole=$!
sleep 6; placer konsole 300 170 1320 720
capture 02-konsole 3
kill $pid_konsole

etape "Kate"
kate -n "$HOME/generer-fond.py" > /dev/null 2>&1 &
pid_kate=$!
sleep 8; placer kate 230 130 1460 820
capture 03-kate 3
kill $pid_kate

etape "Fond de l'écran de verrouillage"
echo 'workspace.windowList().forEach(function(w){if(w.normalWindow)w.closeWindow();});' > "$B/fermer.js"
id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$B/fermer.js" fermer)
qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run >/dev/null; sleep 2
url="file://$HOME/.local/share/wallpapers/OrbiteNebuleuse/contents/images/3840x2160.jpg"
plasma "desktops().forEach(function(d){d.wallpaperPlugin='orbite.lock';d.currentConfigGroup=['Wallpaper','orbite.lock','General'];d.writeConfig('Image','$url');});"
plasma "panels().forEach(function(p){p.hiding='autohide';});" >/dev/null 2>&1
capture 04-verrouillage 6

etape "Fin"
# shellcheck disable=SC2046 # liste de PID, découpage voulu
kill $(jobs -p | tail -n +2) 2>/dev/null; sleep 1
# shellcheck disable=SC2046
kill $(jobs -p) 2>/dev/null
wait
SCENARIO
dbus-run-session -- bash "$B/scenario.sh" > "$B/journal.txt" 2>&1
grep -E 'installer rc|capture' "$B/journal.txt"
python3 - "$B/captures" "$DEPOT/docs/captures" <<'PY'
import sys
from pathlib import Path
from PIL import Image
for p in sorted(Path(sys.argv[1]).glob("*.png")):
    Image.open(p).convert("RGB").save(Path(sys.argv[2]) / (p.stem + ".jpg"), quality=88, optimize=True)
    print("docs/captures/" + p.stem + ".jpg")
PY
