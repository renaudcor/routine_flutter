# Routine

Lanceur Windows pour scripts, applications et fichiers, avec agenda, notes et suivi Jira.

Les données restent en local, dans `%APPDATA%\Routine`.

## Fonctions

- **Routines** — tuiles de lancement, sections, réordonnancement, séquences, confirmation
- **Arguments au lancement** — choix prédéfinis éditables (pays, flags, champ libre) et réponses envoyées au script pendant qu’il tourne dans le journal
- **Agenda** — semaine, matin / après-midi, tâches récurrentes
- **Notes** — fichiers Markdown, éditeur avec gras / italique / taille, tableaux, titres hors du corps, retours à la ligne conservés, onglets de classeur
- **Journal du jour** — une note datée en tête du carnet, jours écrits surlignés au calendrier et dans l’agenda
- **ToDo** — liste de tâches, cases à cocher aussi dans les notes
- **Jira** — tableau (colonnes repliables), tickets, saisie de temps, modification et suppression d’une entrée
- **Langue** — français, anglais, espagnol, allemand, italien, boutons drapeaux dans Options
- **Mise à jour** — Options vérifie la dernière release GitHub (`vX.Y.Z`)

## Installation

Sur la [page Releases](https://github.com/renaudcor/routine_flutter/releases/latest), télécharger **`Routine-1.5.0-windows.zip`** (le build Windows, avec `routine.exe`).  
Ne pas prendre *Source code (zip)* : ce sont les sources du dépôt.

1. Extraire le dossier `Routine`
2. Lancer `routine.exe`

Les notes par défaut sont dans `%APPDATA%\Routine\notes` (un autre dossier peut être choisi dans Options).

## Développement

Flutter SDK, Windows desktop.

```powershell
flutter pub get
flutter test
flutter run -d windows
```

La version affichée dans Options vient de `pubspec.yaml` (`1.5.0`). Une nouvelle release GitHub doit être taguée `vX.Y.Z` avec un zip `Routine-X.Y.Z-windows.zip`.
