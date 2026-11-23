# Routine

Lanceur Windows pour scripts, applications et fichiers, avec agenda, notes et suivi Jira.

Les données restent en local, dans `%APPDATA%\Routine`.

## Fonctions

- **Routines** — tuiles de lancement, sections, réordonnancement, séquences, confirmation
- **Arguments au lancement** — choix prédéfinis éditables (pays, flags, champ libre) et réponses envoyées au script pendant qu’il tourne dans le journal
- **Agenda** — semaine, matin / après-midi, tâches récurrentes
- **Notes** — fichiers Markdown, éditeur avec gras / italique / taille
- **Journal du jour** — une note datée en tête du carnet, jours passés au calendrier, carte Journal dans l’agenda
- **Jira** — tableau et tickets (compte configuré dans Options)
- **Mise à jour** — Options vérifie la dernière release GitHub (`vX.Y.Z`)

## Installation

1. Télécharger le zip Windows de la [dernière release](https://github.com/renaudcor/routine_flutter/releases/latest)
2. Extraire le dossier et lancer `routine.exe`

Les notes par défaut sont dans `%APPDATA%\Routine\notes` (un autre dossier peut être choisi dans Options).

## Développement

Flutter SDK, Windows desktop.

```powershell
flutter pub get
flutter test
flutter run -d windows
```

La version affichée dans Options vient de `pubspec.yaml` (`1.3.0`). Une nouvelle release GitHub doit être taguée `vX.Y.Z` avec un zip `Routine-X.Y.Z-windows.zip`.
