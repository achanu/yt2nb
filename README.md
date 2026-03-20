# yt2nb

Génère des sources pour [NotebookLM](https://notebooklm.google.com/) à partir d'une playlist YouTube.

## Ce que ça fait

1. Récupère le nom de la playlist via `yt-dlp`
2. Télécharge les sous-titres en français et les convertit en `.txt`
3. Génère un fichier `00_consignes_notebooklm.txt` avec un prompt et la liste des URLs pour créer des liens cliquables vers les timecodes

## Prérequis

- [`yt-dlp`](https://github.com/yt-dlp/yt-dlp)
- `node` (runtime JS pour yt-dlp)
- Firefox connecté au compte YouTube si la playlist est privée/non listée

## Usage

```bash
./recup_subs.sh "https://www.youtube.com/playlist?list=..."
```

Les fichiers sont générés dans un dossier portant le nom de la playlist. Importer ce dossier dans NotebookLM.

## Structure de sortie

```
output/
└── <Nom de la playlist>/
    ├── 00_consignes_notebooklm.txt   # prompt + liste des URLs
    ├── 01_Titre de la vidéo.txt      # sous-titres vidéo 1
    ├── 02_Titre de la vidéo.txt      # sous-titres vidéo 2
    └── ...
logs/                                 # logs d'exécution (ignorés par git)
```
