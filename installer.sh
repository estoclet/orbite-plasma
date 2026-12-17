#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Eric STOCLET (Stoelabs) <https://stoelabs.fr>
# SPDX-License-Identifier: GPL-3.0-or-later
# Installe et applique le thème Orbite pour KDE Plasma 6 (utilisateur courant, sans sudo).
#
# Usage : ./installer.sh [options]
#   --image FICHIER    image de fond du bureau et de l'écran de verrouillage
#                      (par défaut : « Orbite Nébuleuse », fournie)
#   --sans-effets      ne touche pas aux effets KWin (animations, cube, gélatine…)
#   --sans-sons        n'installe ni le thème sonore ni les sons d'évènements
#   --panneaux         rend les panneaux existants flottants, translucides et ajustés au contenu
#   --simulation       affiche ce qui serait fait, sans rien modifier
#   -h, --help         cette aide
#
# Avant toute modification, les réglages actuels sont copiés dans
# ~/.local/share/orbite-plasma/sauvegarde-<date>/ ; ./desinstaller.sh les remet en place.
set -euo pipefail

depot="$(cd "$(dirname "$0")" && pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
conf="${XDG_CONFIG_HOME:-$HOME/.config}"
bin="$HOME/.local/bin"
etat="$data/orbite-plasma"

image=""; effets=oui; sons=oui; panneaux=non; simulation=non
while [ $# -gt 0 ]; do
  case "$1" in
    --image) image="$(realpath "$2")"; shift ;;
    --sans-effets) effets=non ;;
    --sans-sons) sons=non ;;
    --panneaux) panneaux=oui ;;
    --simulation) simulation=oui ;;
    -h|--help) sed -n '4,16p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Option inconnue : $1 (voir --help)" >&2; exit 2 ;;
  esac
  shift
done

# --- Outils ----------------------------------------------------------------
faire() { if [ "$simulation" = oui ]; then printf '  [simulation] %s\n' "$*" >&2; else "$@"; fi; }
ecrire() { faire kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"; }
info() { printf '\n\033[1;35m▸ %s\033[0m\n' "$*"; }
avertir() { printf '  \033[33m! %s\033[0m\n' "$*"; }
existe() { command -v "$1" >/dev/null 2>&1; }
theme_icones_present() { [ -d "$data/icons/$1" ] || [ -d "/usr/share/icons/$1" ] || [ -d "$HOME/.icons/$1" ]; }

# --- Vérifications -----------------------------------------------------------
info "Vérifications"
existe plasmashell || { echo "KDE Plasma n'est pas installé." >&2; exit 1; }
version=$(plasmashell --version 2>/dev/null | grep -oE '[0-9]+' | head -1)
[ "${version:-0}" -ge 6 ] || { echo "Plasma 6 est requis (version détectée : ${version:-?})." >&2; exit 1; }
for o in kwriteconfig6 kreadconfig6 qdbus6 plasma-apply-colorscheme plasma-apply-desktoptheme; do
  existe "$o" || { echo "Commande manquante : $o" >&2; exit 1; }
done
[ -z "$image" ] || [ -f "$image" ] || { echo "Image introuvable : $image" >&2; exit 1; }
echo "  Plasma $version détecté."
theme_icones_present candy-icons || avertir "Icônes « Candy Icons » absentes : Paramètres › Icônes › Obtenir des nouveautés…"
theme_icones_present Bibata-Modern-Ice || avertir "Pointeur « Bibata Modern Ice » absent : Paramètres › Pointeurs, ou paquet bibata-cursor-theme"
grep -qi "IBM Plex Mono" < <(fc-list) || avertir "Police IBM Plex Mono absente (paquet fonts-ibm-plex) : utilisée par le terminal et le fond d'écran"
grep -qi "Ubuntu Sans" < <(fc-list) || avertir "Police Ubuntu Sans absente (paquet fonts-ubuntu) : utilisée par l'horloge du fond d'écran"

# --- Sauvegarde des réglages actuels -----------------------------------------
sauvegarde="$etat/sauvegarde-$(date +%Y%m%d-%H%M%S)"
info "Sauvegarde des réglages actuels dans $sauvegarde"
fichiers_conf=(kdeglobals kwinrc breezerc plasmarc kscreenlockerrc konsolerc katerc kcminputrc
               plasma-org.kde.plasma.desktop-appletsrc plasmashellrc)
for f in config/notifications/*.notifyrc; do fichiers_conf+=("$(basename "$f")"); done
if [ "$simulation" = non ]; then
  mkdir -p "$sauvegarde"
  for f in "${fichiers_conf[@]}"; do
    if [ -f "$conf/$f" ]; then cp -p "$conf/$f" "$sauvegarde/"; else echo "$f" >> "$sauvegarde/.absents"; fi
  done
  # Thèmes actifs, pour pouvoir les réappliquer à la désinstallation.
  {
    echo "ColorScheme=$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)"
    echo "PlasmaTheme=$(kreadconfig6 --file plasmarc --group Theme --key name)"
    echo "Icons=$(kreadconfig6 --file kdeglobals --group Icons --key Theme)"
    echo "Cursor=$(kreadconfig6 --file kcminputrc --group Mouse --key cursorTheme)"
    echo "Wallpaper=$(qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'print(desktops()[0].wallpaperPlugin)' 2>/dev/null || true)"
  } > "$sauvegarde/themes-actifs"
else
  echo "  [simulation] copie de ${#fichiers_conf[@]} fichiers de réglages"
fi

# --- Copie des fichiers du thème --------------------------------------------
info "Copie des fichiers du thème"
manifeste="$etat/fichiers-installes"
copier() { # source (relative au dépôt) → destination ; enregistre les fichiers copiés
  local src="$depot/$1" dest="$2"
  if [ "$simulation" = oui ]; then echo "  [simulation] $1 → $dest"; return; fi
  mkdir -p "$dest"
  (cd "$src" && find . -type f) | while read -r f; do
    mkdir -p "$dest/$(dirname "$f")"
    cp "$src/$f" "$dest/$f"
    echo "$dest/${f#./}" >> "$manifeste"
  done
}
[ "$simulation" = oui ] || { mkdir -p "$etat"; : > "$manifeste"; }
copier share/color-schemes "$data/color-schemes"
copier share/plasma "$data/plasma"
copier share/wallpapers "$data/wallpapers"
copier share/konsole "$data/konsole"
copier share/org.kde.syntax-highlighting "$data/org.kde.syntax-highlighting"
copier share/applications "$data/applications"
copier config/btop "$conf/btop"
copier bin "$bin"
if [ "$effets" = oui ]; then copier share/kwin/effects "$data/kwin/effects"; fi
if [ "$sons" = oui ]; then
  copier share/sounds "$data/sounds"
  copier share/kwin/scripts "$data/kwin/scripts"
  copier systemd "$conf/systemd/user"
fi
[ "$simulation" = oui ] || chmod +x "$bin/orbite-concentration" "$bin/son-evenement"

# --- Apparence -------------------------------------------------------------
info "Couleurs, style Plasma, icônes, pointeur"
faire plasma-apply-colorscheme Orbite
faire plasma-apply-desktoptheme Orbite
changeicons=$(ls /usr/lib/*/libexec/plasma-changeicons /usr/libexec/plasma-changeicons 2>/dev/null | head -1 || true)
if theme_icones_present candy-icons && [ -n "$changeicons" ]; then faire "$changeicons" candy-icons; fi
if theme_icones_present Bibata-Modern-Ice && existe plasma-apply-cursortheme; then
  faire plasma-apply-cursortheme Bibata-Modern-Ice --size 30 || faire plasma-apply-cursortheme Bibata-Modern-Ice
fi

info "Décorations de fenêtres (Brise)"
ecrire breezerc Common OutlineEnabled true
ecrire breezerc Common RoundedCorners true
ecrire breezerc Common ShadowColor 81,31,116
ecrire breezerc Common ShadowSize ShadowLarge
ecrire breezerc Common ShadowStrength 220
ecrire breezerc Windeco DrawBackgroundGradient true
ecrire breezerc Windeco TitleAlignment AlignCenterFullWidth
ecrire kwinrc org.kde.kdecoration2 BorderSize Tiny
ecrire kwinrc org.kde.kdecoration2 BorderSizeAuto false

if [ "$effets" = oui ]; then
  info "Effets et animations"
  for p in wobblywindows glide magiclamp maximize cube orbitefire translucency; do ecrire kwinrc Plugins "${p}Enabled" true; done
  for p in scale squash; do ecrire kwinrc Plugins "${p}Enabled" false; done
  ecrire kwinrc Effect-blur BlurStrength 11
  ecrire kwinrc Effect-cube BackgroundColor 19,11,35
  ecrire kwinrc Effect-cube BorderActivate 5
  ecrire kwinrc Effect-glide Duration 180
  ecrire kwinrc Effect-glide InDistance 14
  ecrire kwinrc Effect-glide InOpacity 0.28
  ecrire kwinrc Effect-glide InRotationAngle 1
  ecrire kwinrc Effect-glide OutDistance 12
  ecrire kwinrc Effect-glide OutOpacity 0
  ecrire kwinrc Effect-glide OutRotationAngle 1
  ecrire kwinrc Effect-magiclamp AnimationDuration 285
  ecrire kwinrc Effect-translucency MoveResize 90
  ecrire kwinrc Effect-wobblywindows AdvancedMode true
  ecrire kwinrc Effect-wobblywindows Drag 76
  ecrire kwinrc Effect-wobblywindows MoveFactor 8
  ecrire kwinrc Effect-wobblywindows MoveWobble true
  ecrire kwinrc Effect-wobblywindows ResizeWobble true
  ecrire kwinrc Effect-wobblywindows Stiffness 18
  ecrire kwinrc TabBox LayoutName coverswitch
fi

if [ "$sons" = oui ]; then
  info "Sons"
  ecrire kdeglobals Sounds Theme OrbitePulsar
  ecrire kwinrc Plugins sons-fenetresEnabled true
  # Sons d'évènements : on fusionne clé par clé, sans écraser les autres réglages.
  for f in "$depot"/config/notifications/*.notifyrc; do
    nom=$(basename "$f"); groupe=""
    while IFS= read -r l; do
      case "$l" in
        "["*"]") groupe="${l#[}"; groupe="${groupe%]}" ;;
        *=*) [ -n "$groupe" ] && ecrire "$nom" "$groupe" "${l%%=*}" "${l#*=}" ;;
      esac
    done < "$f"
  done
  faire systemctl --user daemon-reload
fi

info "Terminal et éditeur"
ecrire konsolerc "Desktop Entry" DefaultProfile Orbite.profile
ecrire katerc "KTextEditor Renderer" "Auto Color Theme Selection" false
ecrire katerc "KTextEditor Renderer" "Color Theme" Orbite
existe btop && echo "  btop : choisir le thème « Orbite » dans ses options (touche o)."

info "Fond d'écran et écran de verrouillage"
url="file://$data/wallpapers/OrbiteNebuleuse/contents/images/3840x2160.jpg"; [ -n "$image" ] && url="file://$image"
script="desktops().forEach(function(d){d.wallpaperPlugin='orbite';d.currentConfigGroup=['Wallpaper','orbite','General'];d.writeConfig('Image','$url');});"
faire qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$script" >/dev/null
ecrire kscreenlockerrc Greeter WallpaperPlugin orbite.lock
faire kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group orbite.lock --group General --key Image "$url"

if [ "$panneaux" = oui ]; then
  info "Panneaux"
  faire qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
    "panels().forEach(function(p){p.floating=true;p.opacity='translucent';p.lengthMode='fit';});" >/dev/null
fi

info "Rechargement"
faire qdbus6 org.kde.KWin /KWin reconfigure >/dev/null || true
# KWin ne (dé)charge pas les effets ni les scripts en relisant sa configuration :
# on le fait directement, pour que tout soit actif sans rouvrir la session.
effets_kwin() { qdbus6 org.kde.KWin /Effects "org.kde.kwin.Effects.$1" "$2" >/dev/null 2>&1 || true; }
if [ "$effets" = oui ]; then
  # Glide anime l'ouverture, le feu la fermeture : le premier effet chargé se sert en premier,
  # le feu doit donc l'être avant Glide (c'est l'ordre d'une ouverture de session).
  # KWin décharge de façon asynchrone, d'où les pauses.
  for p in glide scale squash; do faire effets_kwin unloadEffect "$p"; done
  if [ "$(qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded orbitefire 2>/dev/null)" = true ]; then
    faire effets_kwin unloadEffect orbitefire; [ "$simulation" = oui ] || sleep 1
  fi
  for p in orbitefire wobblywindows magiclamp maximize cube translucency; do faire effets_kwin loadEffect "$p"; done
  # Un effet tout juste copié n'est pas toujours vu par KWin du premier coup : on réessaie.
  if [ "$simulation" = non ]; then
    for _ in 1 2 3 4 5; do
      [ "$(qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded orbitefire 2>/dev/null)" = true ] && break
      sleep 1; effets_kwin loadEffect orbitefire
    done
  fi
  faire effets_kwin loadEffect glide
fi
if [ "$sons" = oui ] && [ "$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.isScriptLoaded sons-fenetres 2>/dev/null)" != true ]; then
  id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$data/kwin/scripts/sons-fenetres/contents/code/main.js" sons-fenetres 2>/dev/null || true)
  [ -n "$id" ] && [ "$id" != -1 ] && faire qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run >/dev/null 2>&1 || true
fi

echo
echo "✓ Orbite est installé. Fermez puis rouvrez la session Plasma pour que tout soit pris en compte."
[ -n "$image" ] || echo "  Image de fond : « Orbite Nébuleuse ». Pour en changer : clic droit sur le bureau › configuration du fond d'écran, ou relancez avec --image."
echo "  Pour revenir en arrière : ./desinstaller.sh"
