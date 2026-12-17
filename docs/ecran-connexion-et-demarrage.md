# Écran de connexion et animation de démarrage

Ces deux éléments demandent les droits administrateur. Les variantes violettes
d'origine ne sont pas fournies, car elles dérivent des thèmes Kubuntu (logo inclus).
Voici comment s'en approcher avec les réglages de Plasma.

## Écran de connexion (SDDM)

1. *Paramètres du système › Couleurs & Thèmes › Écran de connexion (sddm)* : thème **Brise**.
2. Dans ses réglages, choisir comme arrière-plan la même image que le bureau.
3. *Appliquer la configuration de Plasma...* : reprend le pointeur Bibata et les polices.

Valeurs d'origine, pour référence : couleur de repli `#160C24`, horloge affichée,
logo masqué, taille de police 10.

## Animation de démarrage (Plymouth)

*Paramètres du système › Couleurs & Thèmes › Animation de démarrage* : **Brise**.

L'original utilisait le module Plymouth `two-step` avec :

| Paramètre | Valeur |
|---|---|
| Dégradé d'arrière-plan | `#100B23` → `#200B2F` |
| Barre de progression | `#E7A1FE` sur `#606060` |
| Police | Ubuntu 12, titre Ubuntu Light 30 |

Pour créer votre propre variante, copiez un thème `two-step` existant (par exemple
`/usr/share/plymouth/themes/spinner`), modifiez ces valeurs dans son fichier
`.plymouth`, puis :

```bash
sudo update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth /usr/share/plymouth/themes/<theme>/<theme>.plymouth 100
sudo update-alternatives --set default.plymouth /usr/share/plymouth/themes/<theme>/<theme>.plymouth
sudo update-initramfs -u
```
