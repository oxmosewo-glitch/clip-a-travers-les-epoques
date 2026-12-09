# Clip à travers les époques

Prototype pour l'atelier **Clip musical interactif** du Digital Event de l'ESD Bordeaux.
Un fader efface les couches de l'image pour remonter le temps, sans jamais arrêter ni relancer la vidéo.

**En ligne : https://oxmosewo-glitch.github.io/clip-a-travers-les-epoques/**

## Le principe

Toutes les époques sont rangées dans **une seule vidéo en mosaïque**. La page lit ce fichier unique et n'affiche que la case choisie par le fader. Comme tout tient dans un seul fichier, les époques ne peuvent pas se décaler : la synchro est garantie.

Deux passages d'une époque à l'autre, rendus en WebGL :
- **Érosion** (par défaut) : la couche du dessus se ronge par taches, avec un bord qui brûle comme de la pellicule.
- **Fondu** : un fondu enchaîné simple.

## Lancer

Chrome bloque une vidéo dans une page ouverte en `file://`. Il faut servir le dossier :

```bash
python3 -m http.server 8000
```

Puis ouvrir http://localhost:8000. Autre solution : glisser `mosaique-3-epoques.mp4` sur la page.

## Commandes

| Geste | Effet |
|:--|:--|
| Fader, flèches, clic sur une époque | voyager dans le temps |
| Maj + flèche | sauter d'une époque |
| E | changer d'effet |
| F | plein écran |
| N | cacher le nom de l'époque |
| Espace | pause |
| Fader MIDI USB | branché au premier clic dans la page (Chrome) |
| Glisser une vidéo sur la page | charger une autre mosaïque (sa piste son est jouée) |

## Préparer une mosaïque

Règles pour l'atelier :
- toutes les époques ont exactement la même durée, la même cadence et le même cadrage : on tourne une fois, on habille plusieurs fois ;
- les cases se lisent de gauche à droite : la première est la couche visible au départ ;
- la musique est dans le fichier mosaïque, elle joue sans coupure.

Pour décliner une prise en trois époques (Aujourd'hui, 1970, 1920) :

```bash
./build-mosaique.sh source.mp4
```

Pour assembler des époques déjà montées (4 fichiers 1080p + la musique, mosaïque 2 × 2) :

```bash
ffmpeg -i epoque1.mp4 -i epoque2.mp4 -i epoque3.mp4 -i epoque4.mp4 -i musique.wav \
  -filter_complex "[0:v][1:v][2:v][3:v]xstack=inputs=4:layout=0_0|w0_0|0_h0|w0_h0[v]" \
  -map "[v]" -map 4:a -c:v libx264 -crf 18 -preset slow -pix_fmt yuv420p \
  -c:a aac -b:a 320k -shortest mosaique.mp4
```

La grille et les noms des époques se règlent en haut du script de `index.html` (objet `S`).

## Crédits

Vidéo de démo : clip 3619 « Man dancing on the street of a neighborhood », [Mixkit](https://mixkit.co/free-stock-video/man-dancing-on-the-street-of-a-neighborhood-3619/), licence Mixkit Stock Video Free.

OXMOSE, Gatien Leclère
