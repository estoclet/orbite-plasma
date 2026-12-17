# Orbite — a KDE Plasma 6 theme

*[Version française](README.fr.md)*

A dark, violet desktop for KDE Plasma 6: an animated wallpaper with a large clock,
live system sensors and the track now playing, lively window animations, and an
FM‑synthesised sound theme.

![Desktop](docs/captures/01-bureau.jpg)

| Konsole | Kate | Lock screen |
|---|---|---|
| ![Konsole](docs/captures/02-konsole.jpg) | ![Kate](docs/captures/03-kate.jpg) | ![Lock screen](docs/captures/04-verrouillage.jpg) |

By Eric STOCLET — [Stoelabs](https://stoelabs.fr)

## What's inside

| Component | Path | Notes |
|---|---|---|
| Colour scheme **Orbite** | `share/color-schemes/` | Based on Breeze Dark |
| Plasma style **Orbite** | `share/plasma/desktoptheme/` | Breeze with stronger contrast and saturation behind panels |
| Animated wallpaper **Orbite** | `share/plasma/wallpapers/orbite/` | Clock, greeting, CPU/RAM/temperature, now playing, drifting particles, mouse parallax (paused on battery) |
| Wallpaper image **Orbite Nebula** | `share/wallpapers/OrbiteNebuleuse/` | 4K, procedurally generated (`tools/generer-fond.py`) |
| Lock screen background **Orbite • Lock screen** | `share/plasma/wallpapers/orbite.lock/` | Large centred clock |
| KWin effect **Orbite Fire** | `share/kwin/effects/orbitefire/` | Windows burn when opened/closed — adapted from *Burn My Windows* |
| Sound theme **Orbite Pulsar** | `share/sounds/OrbitePulsar/` | 79 sounds, fully synthesised (`tools/`) |
| Window minimise sound | `share/kwin/scripts/sons-fenetres/`, `bin/son-evenement`, `systemd/` | Plasma 6 no longer plays window sounds; this KWin script brings it back |
| Event sounds | `config/notifications/` | Phone (KDE Connect), network, Bluetooth, Konsole, mail, updates, errors… |
| Konsole profile and colours | `share/konsole/` | IBM Plex Mono, 86 % opacity with blur |
| Kate colour theme | `share/org.kde.syntax-highlighting/themes/` | |
| btop theme | `config/btop/themes/` | |
| Launchers | `share/applications/`, `bin/orbite-concentration` | *Concentration* mode (plain wallpaper, fewer effects), system monitor, audio spectrum, system info |

Window decoration settings (Breeze, centred title, large violet shadows, tiny
borders), the effect parameters (wobbly windows, glide, magic lamp, cube, cover
switch…) are applied by the installer.

## Requirements

- KDE Plasma **6** (tested with 6.7 on Kubuntu)
- Recommended, installed separately:
  - icons **Candy Icons** — *System Settings › Icons › Get New…*
  - cursor **Bibata Modern Ice** — *System Settings › Cursors*, or the `bibata-cursor-theme` package
  - fonts **IBM Plex Mono** (`fonts-ibm-plex`) and **Ubuntu Sans** (`fonts-ubuntu`)
- Optional, for the launchers: `btop`, `cava`, `fastfetch`

## Install

```bash
./installer.sh                                       # uses the Orbite Nebula image
./installer.sh --image ~/Pictures/my-wallpaper.jpg   # or your own image
```

Options: `--sans-effets` (keep your KWin effects), `--sans-sons` (no sounds),
`--panneaux` (make existing panels floating, translucent and fit-to-content),
`--simulation` (show what would be done). Then log out and back in.

Everything is per-user (no `sudo`). Before changing anything, the installer saves
your current settings to `~/.local/share/orbite-plasma/sauvegarde-<date>/`.

The image can be changed later: right-click the desktop › wallpaper settings.
The greeting uses your account's first name; it can be changed there too.

## Uninstall

```bash
./desinstaller.sh
```

Restores the saved settings, re-applies your previous themes and removes the
installed files.

## Manual setup

`docs/TUTORIEL.html` (in French) explains how to reproduce the look by hand,
using only Plasma's settings. `docs/ecran-connexion-et-demarrage.md` covers the
login screen (SDDM) and boot splash (Plymouth), which are not shipped.

## Regenerating assets

- `tools/generer-fond.py OUT.jpg` — the wallpaper image (numpy, Pillow)
- `tools/generer-sons.py` then `tools/normaliser-sons.py` — the sound theme
- `tools/captures.sh` — the screenshots, taken in an isolated, invisible Plasma session

## Credits and licences

See [CREDITS.md](CREDITS.md). Original work is released under the
**GPL‑3.0‑or‑later** ([LICENSE](LICENSE)); components derived from other
projects keep their original licence.
