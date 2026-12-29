<p align="center"><img src="mlengine/brand/icon_256.png" width="128" alt="ML Engine"></p>

# ML Engine

Un moteur de jeu 3D avec son éditeur, pour créer tout type de jeu. Première version en cours de construction.

ML Engine est construit sur [Godot Engine](https://godotengine.org) 4.8 (licence MIT). Ce n'est pas un produit officiel du projet Godot.

## Ce qui est propre à ML Engine

- `mlengine/brand` : logo, couleurs et script d'identité ([charte graphique](mlengine/brand/charter.png))
- `mlengine/demos/rue` : une rue au crépuscule après la pluie, réglable dans l'inspecteur (étages, eau au sol, fenêtres allumées)

Le reste du code vient de Godot 4.8-stable, avec le moins de changements possible, pour pouvoir suivre ses mises à jour.

## Fabriquer le moteur

Il faut Python, SCons (`pip install scons zstandard`) et un compilateur C++.

Windows :

```
scons platform=windows target=editor d3d12=no accesskit=no
```

Linux :

```
scons platform=linuxbsd target=editor accesskit=no
```

Le programme se trouve ensuite dans le dossier `bin`.

## Passer à une nouvelle version de Godot

Remplacer les sources par celles de la nouvelle version, puis lancer :

```
pip install polib pillow
python3 mlengine/brand/brand.py .
```

## Licence

Le code de Godot est sous licence MIT, © les auteurs de Godot Engine (`LICENSE.txt`, `COPYRIGHT.txt`, `AUTHORS.md`). Ces fichiers doivent rester dans toute copie du moteur.
