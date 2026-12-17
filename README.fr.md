# Orbite — un thème pour KDE Plasma 6

*[English version](README.md)*

Un bureau KDE Plasma 6 sombre aux accents violets : un fond d'écran animé avec une
grande horloge, les capteurs du système et la musique en cours, des animations de
fenêtres vivantes et un thème sonore entièrement synthétisé.

![Bureau](docs/captures/01-bureau.jpg)

| Konsole | Kate | Écran de verrouillage |
|---|---|---|
| ![Konsole](docs/captures/02-konsole.jpg) | ![Kate](docs/captures/03-kate.jpg) | ![Écran de verrouillage](docs/captures/04-verrouillage.jpg) |

Par Eric STOCLET — [Stoelabs](https://stoelabs.fr)

## Contenu

| Élément | Emplacement | Remarques |
|---|---|---|
| Jeu de couleurs **Orbite** | `share/color-schemes/` | Dérivé de Brise sombre |
| Style Plasma **Orbite** | `share/plasma/desktoptheme/` | Brise, avec un contraste et une saturation renforcés derrière les panneaux |
| Fond d'écran animé **Orbite** | `share/plasma/wallpapers/orbite/` | Horloge, salutation, processeur, mémoire et température, musique en cours, particules, parallaxe sous la souris (en pause sur batterie) |
| Image de fond **Orbite Nébuleuse** | `share/wallpapers/OrbiteNebuleuse/` | 4K, générée par programme (`tools/generer-fond.py`) |
| Écran de verrouillage **Orbite • Veille** | `share/plasma/wallpapers/orbite.lock/` | Grande horloge centrée |
| Effet KWin **Orbite Fire** | `share/kwin/effects/orbitefire/` | Les fenêtres se consument en flammes à leur fermeture ; adapté de *Burn My Windows* |
| Thème sonore **Orbite Pulsar** | `share/sounds/OrbitePulsar/` | 79 sons, entièrement synthétisés (`tools/`) |
| Son de réduction des fenêtres | `share/kwin/scripts/sons-fenetres/`, `bin/son-evenement`, `systemd/` | Plasma 6 ne joue plus de sons de fenêtres : ce script KWin le rétablit |
| Sons d'évènements | `config/notifications/` | Téléphone (KDE Connect), réseau, Bluetooth, Konsole, courrier, mises à jour, erreurs… |
| Profil et couleurs Konsole | `share/konsole/` | IBM Plex Mono, opacité 86 % avec flou |
| Thème de couleurs Kate | `share/org.kde.syntax-highlighting/themes/` | |
| Thème btop | `config/btop/themes/` | |
| Lanceurs | `share/applications/`, `bin/orbite-concentration` | Mode *Concentration* (fond uni, moins d'effets), moniteur système, spectre audio, informations système |

Le programme d'installation applique aussi les réglages des décorations de
fenêtres et des effets.

## Prérequis

- KDE Plasma **6** (testé avec Plasma 6.7 sous Kubuntu)
- Recommandés, à installer à part :
  - icônes **Candy Icons** : *Paramètres du système › Icônes › Obtenir des nouveautés…*
  - pointeur **Bibata Modern Ice** : *Paramètres du système › Pointeurs*, ou paquet `bibata-cursor-theme`
  - polices **IBM Plex Mono** (`fonts-ibm-plex`) et **Ubuntu Sans** (`fonts-ubuntu`)
- Facultatifs, pour les lanceurs : `btop`, `cava`, `fastfetch`

## Installation

```bash
./installer.sh                                 # avec l'image Orbite Nébuleuse
./installer.sh --image ~/Images/mon-fond.jpg   # ou avec votre image
```

Options :
- `--sans-effets` : garde vos effets KWin ;
- `--sans-sons` : aucun son ;
- `--panneaux` : rend les panneaux existants flottants, translucides et ajustés au contenu ;
- `--simulation` : affiche ce qui serait fait, sans rien modifier.

Fermez ensuite la session puis rouvrez-la.

Tout s'installe pour l'utilisateur courant, sans `sudo`. Avant toute modification,
vos réglages sont copiés dans `~/.local/share/orbite-plasma/sauvegarde-<date>/`.

Pour changer d'image plus tard : clic droit sur le bureau, puis configuration du
fond d'écran. La salutation reprend le prénom du compte ; il se modifie au même endroit.

## Désinstallation

```bash
./desinstaller.sh
```

Le script remet les réglages sauvegardés, réapplique vos thèmes précédents et
supprime les fichiers installés.

## Reproduire le thème à la main

`docs/TUTORIEL.html` explique comment reproduire l'apparence avec les seuls réglages
de Plasma. `docs/ecran-connexion-et-demarrage.md` traite de l'écran de connexion
(SDDM) et de l'animation de démarrage (Plymouth), qui ne sont pas fournis.

## Régénérer les ressources

- `tools/generer-fond.py SORTIE.jpg` : l'image de fond (numpy, Pillow)
- `tools/generer-sons.py` puis `tools/normaliser-sons.py` : le thème sonore
- `tools/captures.sh` : les captures, prises dans une session Plasma isolée et invisible

## Crédits et licences

Voir [CREDITS.md](CREDITS.md). Les créations originales sont publiées sous
**GPL‑3.0‑or‑later** ([LICENSE](LICENSE)). Les éléments dérivés d'autres projets
gardent leur licence d'origine.
