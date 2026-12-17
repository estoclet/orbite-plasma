#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Eric STOCLET (Stoelabs) <https://stoelabs.fr>
# SPDX-License-Identifier: GPL-3.0-or-later
# Désinstalle Orbite : supprime les fichiers installés et remet les réglages
# sauvegardés par installer.sh (dernière sauvegarde, ou celle passée en argument).
#
# Usage : ./desinstaller.sh [dossier-de-sauvegarde] [--simulation]
set -euo pipefail

data="${XDG_DATA_HOME:-$HOME/.local/share}"
conf="${XDG_CONFIG_HOME:-$HOME/.config}"
etat="$data/orbite-plasma"
simulation=non; sauvegarde=""
for a in "$@"; do
  case "$a" in
    --simulation) simulation=oui ;;
    -h|--help) sed -n '4,7p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) sauvegarde="$a" ;;
  esac
done
faire() { if [ "$simulation" = oui ]; then printf '  [simulation] %s\n' "$*" >&2; else "$@"; fi; }

if [ -z "$sauvegarde" ]; then
  sauvegarde=$(ls -d "$etat"/sauvegarde-* 2>/dev/null | sort | tail -1 || true)
fi
[ -n "$sauvegarde" ] && [ -d "$sauvegarde" ] || { echo "Aucune sauvegarde trouvée dans $etat." >&2; exit 1; }
echo "Sauvegarde utilisée : $sauvegarde"

# 1) Réglages : on remet les fichiers sauvegardés, on supprime ceux qui n'existaient pas.
for f in "$sauvegarde"/*; do
  [ "$(basename "$f")" = themes-actifs ] && continue
  faire cp -p "$f" "$conf/"
done
if [ -f "$sauvegarde/.absents" ]; then
  while read -r f; do faire rm -f "$conf/$f"; done < "$sauvegarde/.absents"
fi

# 2) Thèmes actifs avant l'installation.
lire() { sed -n "s/^$1=//p" "$sauvegarde/themes-actifs"; }
couleurs=$(lire ColorScheme); plasma=$(lire PlasmaTheme); icones=$(lire Icons)
curseur=$(lire Cursor); fond=$(lire Wallpaper)
faire plasma-apply-colorscheme "${couleurs:-BreezeLight}" || true
faire plasma-apply-desktoptheme "${plasma:-default}" || true
changeicons=$(ls /usr/lib/*/libexec/plasma-changeicons /usr/libexec/plasma-changeicons 2>/dev/null | head -1 || true)
[ -n "$changeicons" ] && faire "$changeicons" "${icones:-breeze}" || true
faire plasma-apply-cursortheme "${curseur:-breeze_cursors}" || true
faire qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
  "desktops().forEach(function(d){d.wallpaperPlugin='${fond:-org.kde.image}';});" >/dev/null || true

# 3) Fichiers installés.
if [ -f "$etat/fichiers-installes" ]; then
  while read -r f; do faire rm -f "$f"; done < "$etat/fichiers-installes"
  [ "$simulation" = oui ] || rm -f "$etat/fichiers-installes"
fi

faire qdbus6 org.kde.KWin /KWin reconfigure >/dev/null || true
# Décharge ce qu'Orbite a activé en direct (les autres effets reprennent leur état à la prochaine session).
faire qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect orbitefire >/dev/null 2>&1 || true
faire qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript sons-fenetres >/dev/null 2>&1 || true
echo "✓ Orbite est désinstallé. Fermez puis rouvrez la session Plasma."
echo "  Les sauvegardes restent dans $etat (à supprimer à la main si besoin)."
