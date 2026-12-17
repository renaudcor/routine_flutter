import 'package:flutter/widgets.dart';

class AppLanguage {
  static const codes = ['fr', 'en', 'es', 'de', 'it'];

  static const flags = {
    'fr': '🇫🇷',
    'en': '🇬🇧',
    'es': '🇪🇸',
    'de': '🇩🇪',
    'it': '🇮🇹',
  };

  static const names = {
    'fr': 'Français',
    'en': 'English',
    'es': 'Español',
    'de': 'Deutsch',
    'it': 'Italiano',
  };

  static String normalize(String? code) {
    final value = (code ?? 'fr').trim().toLowerCase();
    return codes.contains(value) ? value : 'fr';
  }
}

class S {
  S(String code) : code = AppLanguage.normalize(code);

  final String code;
  static S active = S('fr');

  static S of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SScope>();
    return scope?.strings ?? active;
  }

  String t({
    required String fr,
    required String en,
    required String es,
    required String de,
    required String it,
  }) {
    return switch (code) {
      'en' => en,
      'es' => es,
      'de' => de,
      'it' => it,
      _ => fr,
    };
  }

  String get cancel => t(
    fr: 'Annuler',
    en: 'Cancel',
    es: 'Cancelar',
    de: 'Abbrechen',
    it: 'Annulla',
  );
  String get delete => t(
    fr: 'Supprimer',
    en: 'Delete',
    es: 'Eliminar',
    de: 'Löschen',
    it: 'Elimina',
  );
  String get save => t(
    fr: 'Enregistrer',
    en: 'Save',
    es: 'Guardar',
    de: 'Speichern',
    it: 'Salva',
  );
  String get create =>
      t(fr: 'Créer', en: 'Create', es: 'Crear', de: 'Erstellen', it: 'Crea');
  String get close =>
      t(fr: 'Fermer', en: 'Close', es: 'Cerrar', de: 'Schließen', it: 'Chiudi');
  String get edit => t(
    fr: 'Modifier',
    en: 'Edit',
    es: 'Editar',
    de: 'Bearbeiten',
    it: 'Modifica',
  );
  String get add => t(
    fr: 'Ajouter',
    en: 'Add',
    es: 'Añadir',
    de: 'Hinzufügen',
    it: 'Aggiungi',
  );
  String get rename => t(
    fr: 'Renommer',
    en: 'Rename',
    es: 'Renombrar',
    de: 'Umbenennen',
    it: 'Rinomina',
  );
  String get refresh => t(
    fr: 'Actualiser',
    en: 'Refresh',
    es: 'Actualizar',
    de: 'Aktualisieren',
    it: 'Aggiorna',
  );
  String get insert => t(
    fr: 'Insérer',
    en: 'Insert',
    es: 'Insertar',
    de: 'Einfügen',
    it: 'Inserisci',
  );
  String get browse => t(
    fr: 'Parcourir',
    en: 'Browse',
    es: 'Examinar',
    de: 'Durchsuchen',
    it: 'Sfoglia',
  );
  String get send =>
      t(fr: 'Envoyer', en: 'Send', es: 'Enviar', de: 'Senden', it: 'Invia');
  String get stop =>
      t(fr: 'Arrêter', en: 'Stop', es: 'Detener', de: 'Stopp', it: 'Ferma');
  String get launch =>
      t(fr: 'Lancer', en: 'Run', es: 'Ejecutar', de: 'Starten', it: 'Avvia');
  String get color =>
      t(fr: 'Couleur', en: 'Color', es: 'Color', de: 'Farbe', it: 'Colore');
  String get name =>
      t(fr: 'Nom', en: 'Name', es: 'Nombre', de: 'Name', it: 'Nome');
  String get titleLabel =>
      t(fr: 'Titre', en: 'Title', es: 'Título', de: 'Titel', it: 'Titolo');
  String get description => t(
    fr: 'Description',
    en: 'Description',
    es: 'Descripción',
    de: 'Beschreibung',
    it: 'Descrizione',
  );
  String get notes =>
      t(fr: 'Notes', en: 'Notes', es: 'Notas', de: 'Notizen', it: 'Note');
  String get journal => t(
    fr: 'Journal',
    en: 'Journal',
    es: 'Diario',
    de: 'Tagebuch',
    it: 'Diario',
  );
  String get today =>
      t(fr: 'Aujourd’hui', en: 'Today', es: 'Hoy', de: 'Heute', it: 'Oggi');
  String get morning => t(
    fr: 'Matin',
    en: 'Morning',
    es: 'Mañana',
    de: 'Vormittag',
    it: 'Mattina',
  );
  String get afternoon => t(
    fr: 'Après-midi',
    en: 'Afternoon',
    es: 'Tarde',
    de: 'Nachmittag',
    it: 'Pomeriggio',
  );
  String get columns => t(
    fr: 'Colonnes',
    en: 'Columns',
    es: 'Columnas',
    de: 'Spalten',
    it: 'Colonne',
  );
  String get rows =>
      t(fr: 'Lignes', en: 'Rows', es: 'Filas', de: 'Zeilen', it: 'Righe');
  String get optional => t(
    fr: 'Optionnel',
    en: 'Optional',
    es: 'Opcional',
    de: 'Optional',
    it: 'Facoltativo',
  );
  String get required => t(
    fr: 'Obligatoire',
    en: 'Required',
    es: 'Obligatorio',
    de: 'Pflichtfeld',
    it: 'Obbligatorio',
  );
  String get language => t(
    fr: 'Langue',
    en: 'Language',
    es: 'Idioma',
    de: 'Sprache',
    it: 'Lingua',
  );

  String get navRoutines => t(
    fr: 'Routines',
    en: 'Routines',
    es: 'Rutinas',
    de: 'Routinen',
    it: 'Routine',
  );
  String get navAgenda => t(
    fr: 'Agenda',
    en: 'Calendar',
    es: 'Agenda',
    de: 'Kalender',
    it: 'Agenda',
  );
  String get navOptions => t(
    fr: 'Options',
    en: 'Settings',
    es: 'Ajustes',
    de: 'Einstellungen',
    it: 'Opzioni',
  );

  String get settingsKicker => t(
    fr: 'RÉGLAGES',
    en: 'SETTINGS',
    es: 'AJUSTES',
    de: 'EINSTELLUNGEN',
    it: 'IMPOSTAZIONI',
  );
  String get lavaTitle => t(
    fr: 'Lampe à lave dans la console',
    en: 'Lava lamp in the console',
    es: 'Lámpara de lava en la consola',
    de: 'Lavalampe in der Konsole',
    it: 'Lampada lava nella console',
  );
  String get lavaSubtitle => t(
    fr: 'Bulles discrètes derrière le journal',
    en: 'Soft bubbles behind the log',
    es: 'Burbujas suaves detrás del registro',
    de: 'Dezente Blasen hinter dem Protokoll',
    it: 'Bolle discrete dietro il registro',
  );
  String get colorKicker =>
      t(fr: 'COULEUR', en: 'COLOR', es: 'COLOR', de: 'FARBE', it: 'COLORE');
  String get preview => t(
    fr: 'Aperçu',
    en: 'Preview',
    es: 'Vista previa',
    de: 'Vorschau',
    it: 'Anteprima',
  );
  String get effectOff => t(
    fr: 'Effet désactivé',
    en: 'Effect off',
    es: 'Efecto desactivado',
    de: 'Effekt aus',
    it: 'Effetto disattivato',
  );
  String get notesHint => t(
    fr: 'Chaque note est un fichier Markdown dans ce dossier.',
    en: 'Each note is a Markdown file in this folder.',
    es: 'Cada nota es un archivo Markdown en esta carpeta.',
    de: 'Jede Notiz ist eine Markdown-Datei in diesem Ordner.',
    it: 'Ogni nota è un file Markdown in questa cartella.',
  );
  String get notesFolderDialog => t(
    fr: 'Dossier des notes',
    en: 'Notes folder',
    es: 'Carpeta de notas',
    de: 'Notizenordner',
    it: 'Cartella delle note',
  );
  String get defaultFolder => t(
    fr: 'Dossier par défaut',
    en: 'Default folder',
    es: 'Carpeta predeterminada',
    de: 'Standardordner',
    it: 'Cartella predefinita',
  );
  String get webFolderUnavailable => t(
    fr: 'Le choix du dossier n’est pas disponible dans l’aperçu web.',
    en: 'Choosing a folder is not available in the web preview.',
    es: 'Elegir carpeta no está disponible en la vista web.',
    de: 'Die Ordnerauswahl ist in der Webvorschau nicht verfügbar.',
    it: 'La scelta della cartella non è disponibile nell’anteprima web.',
  );
  String get webPreview => t(
    fr: 'Preview web — l’UI se modifie ici. Les vrais lancements restent dans routine.exe.',
    en: 'Web preview — edit the UI here. Real launches stay in routine.exe.',
    es: 'Vista web — la interfaz se edita aquí. Los lanzamientos reales quedan en routine.exe.',
    de: 'Webvorschau — die Oberfläche wird hier bearbeitet. Echte Starts bleiben in routine.exe.',
    it: 'Anteprima web — l’interfaccia si modifica qui. Gli avvii veri restano in routine.exe.',
  );

  String get updateTitle => t(
    fr: 'Mise à jour',
    en: 'Update',
    es: 'Actualización',
    de: 'Aktualisierung',
    it: 'Aggiornamento',
  );
  String installedVersion(String version) => t(
    fr: 'Version installée $version. Les releases GitHub utilisent un tag vX.Y.Z.',
    en: 'Installed version $version. GitHub releases use a vX.Y.Z tag.',
    es: 'Versión instalada $version. Las releases de GitHub usan una etiqueta vX.Y.Z.',
    de: 'Installierte Version $version. GitHub-Releases nutzen ein Tag vX.Y.Z.',
    it: 'Versione installata $version. Le release GitHub usano un tag vX.Y.Z.',
  );
  String get checking => t(
    fr: 'Vérification…',
    en: 'Checking…',
    es: 'Comprobando…',
    de: 'Prüfung…',
    it: 'Verifica…',
  );
  String get checkUpdates => t(
    fr: 'Vérifier',
    en: 'Check',
    es: 'Comprobar',
    de: 'Prüfen',
    it: 'Verifica',
  );
  String versionAvailable(String label) => t(
    fr: 'Version $label disponible.',
    en: 'Version $label is available.',
    es: 'Versión $label disponible.',
    de: 'Version $label ist verfügbar.',
    it: 'Versione $label disponibile.',
  );
  String upToDate(String version) => t(
    fr: 'Vous êtes à jour ($version).',
    en: 'You are up to date ($version).',
    es: 'Estás al día ($version).',
    de: 'Du bist auf dem neuesten Stand ($version).',
    it: 'Sei aggiornato ($version).',
  );
  String installTitle(String label) => t(
    fr: 'Installer $label ?',
    en: 'Install $label?',
    es: '¿Instalar $label?',
    de: '$label installieren?',
    it: 'Installare $label?',
  );
  String get installBody => t(
    fr: 'L’application va télécharger le zip GitHub, remplacer les fichiers du dossier d’installation puis redémarrer. Vos données restent dans le dossier utilisateur Windows.',
    en: 'The app will download the GitHub zip, replace the install folder, then restart. Your data stays in the Windows user folder.',
    es: 'La app descargará el zip de GitHub, reemplazará la carpeta de instalación y se reiniciará. Tus datos siguen en la carpeta de usuario de Windows.',
    de: 'Die App lädt das GitHub-Zip, ersetzt den Installationsordner und startet neu. Deine Daten bleiben im Windows-Benutzerordner.',
    it: 'L’app scaricherà lo zip GitHub, sostituirà la cartella di installazione e si riavvierà. I dati restano nella cartella utente di Windows.',
  );
  String updateTo(String label) => t(
    fr: 'Mettre à jour vers $label',
    en: 'Update to $label',
    es: 'Actualizar a $label',
    de: 'Auf $label aktualisieren',
    it: 'Aggiorna a $label',
  );

  String get launcherKicker => t(
    fr: 'LANCEUR LOCAL',
    en: 'LOCAL LAUNCHER',
    es: 'LANZADOR LOCAL',
    de: 'LOKALER STARTER',
    it: 'AVVIATORE LOCALE',
  );
  String get newButton => t(
    fr: 'Nouveau bouton',
    en: 'New button',
    es: 'Nuevo botón',
    de: 'Neue Schaltfläche',
    it: 'Nuovo pulsante',
  );
  String get editButton => t(
    fr: 'Modifier le bouton',
    en: 'Edit button',
    es: 'Editar botón',
    de: 'Schaltfläche bearbeiten',
    it: 'Modifica pulsante',
  );
  String get buttons => t(
    fr: 'BOUTONS',
    en: 'BUTTONS',
    es: 'BOTONES',
    de: 'SCHALTFLÄCHEN',
    it: 'PULSANTI',
  );
  String get newSection => t(
    fr: 'Nouvelle section',
    en: 'New section',
    es: 'Nueva sección',
    de: 'Neuer Abschnitt',
    it: 'Nuova sezione',
  );
  String get renameSection => t(
    fr: 'Renommer la section',
    en: 'Rename section',
    es: 'Renombrar sección',
    de: 'Abschnitt umbenennen',
    it: 'Rinomina sezione',
  );
  String get sectionNameHint => t(
    fr: 'Nom de la section',
    en: 'Section name',
    es: 'Nombre de la sección',
    de: 'Abschnittsname',
    it: 'Nome della sezione',
  );
  String get sequences => t(
    fr: 'SÉQUENCES',
    en: 'SEQUENCES',
    es: 'SECUENCIAS',
    de: 'SEQUENZEN',
    it: 'SEQUENZE',
  );
  String get newSequence => t(
    fr: 'Nouvelle séquence',
    en: 'New sequence',
    es: 'Nueva secuencia',
    de: 'Neue Sequenz',
    it: 'Nuova sequenza',
  );
  String get editSequence => t(
    fr: 'Modifier la séquence',
    en: 'Edit sequence',
    es: 'Editar secuencia',
    de: 'Sequenz bearbeiten',
    it: 'Modifica sequenza',
  );
  String get deleteSectionTip => t(
    fr: 'Supprimer la section',
    en: 'Delete section',
    es: 'Eliminar sección',
    de: 'Abschnitt löschen',
    it: 'Elimina sezione',
  );
  String get newTask => t(
    fr: 'Nouvelle tâche',
    en: 'New task',
    es: 'Nueva tarea',
    de: 'Neue Aufgabe',
    it: 'Nuova attività',
  );
  String get editTask => t(
    fr: 'Modifier la tâche',
    en: 'Edit task',
    es: 'Editar tarea',
    de: 'Aufgabe bearbeiten',
    it: 'Modifica attività',
  );
  String get update => t(
    fr: 'Mettre à jour',
    en: 'Update',
    es: 'Actualizar',
    de: 'Aktualisieren',
    it: 'Aggiorna',
  );
  String get sequencesNeedButtons => t(
    fr: 'Créez d’abord des boutons, puis enchaînez-les ici.',
    en: 'Create buttons first, then chain them here.',
    es: 'Crea primero botones y luego encadénalos aquí.',
    de: 'Erstelle zuerst Schaltflächen und verbinde sie dann hier.',
    it: 'Crea prima i pulsanti, poi collegali qui.',
  );
  String get noSequence => t(
    fr: 'Aucune séquence. Reliez plusieurs boutons : le suivant ne part que lorsque le précédent est terminé.',
    en: 'No sequence. Link several buttons: the next one starts only when the previous one has finished.',
    es: 'Ninguna secuencia. Enlaza varios botones: el siguiente empieza solo cuando el anterior termina.',
    de: 'Keine Sequenz. Verknüpfe mehrere Schaltflächen: die nächste startet erst, wenn die vorige fertig ist.',
    it: 'Nessuna sequenza. Collega più pulsanti: il successivo parte solo quando il precedente è finito.',
  );
  String get dragReorder => t(
    fr: 'Glisser pour réordonner',
    en: 'Drag to reorder',
    es: 'Arrastrar para reordenar',
    de: 'Ziehen zum Sortieren',
    it: 'Trascina per riordinare',
  );
  String get openLocation => t(
    fr: 'Ouvrir l’emplacement',
    en: 'Open location',
    es: 'Abrir ubicación',
    de: 'Speicherort öffnen',
    it: 'Apri percorso',
  );
  String get configure => t(
    fr: 'Paramétrer',
    en: 'Configure',
    es: 'Configurar',
    de: 'Einrichten',
    it: 'Configura',
  );
  String launchNamed(String title) => t(
    fr: 'Lancer « $title » ?',
    en: 'Run “$title”?',
    es: '¿Ejecutar « $title »?',
    de: '„$title“ starten?',
    it: 'Avviare « $title »?',
  );
  String get deleteButton => t(
    fr: 'Supprimer ce bouton ?',
    en: 'Delete this button?',
    es: '¿Eliminar este botón?',
    de: 'Diese Schaltfläche löschen?',
    it: 'Eliminare questo pulsante?',
  );
  String deleteSection(String title) => t(
    fr: 'Supprimer « $title » ? Les boutons iront dans Général.',
    en: 'Delete “$title”? Buttons will move to General.',
    es: '¿Eliminar « $title »? Los botones irán a General.',
    de: '„$title“ löschen? Die Schaltflächen wandern nach Allgemein.',
    it: 'Eliminare « $title »? I pulsanti andranno in Generale.',
  );
  String launchSequence(String title) => t(
    fr: 'Lancer la séquence « $title » ?',
    en: 'Run sequence “$title”?',
    es: '¿Ejecutar la secuencia « $title »?',
    de: 'Sequenz „$title“ starten?',
    it: 'Avviare la sequenza « $title »?',
  );
  String get deleteSequence => t(
    fr: 'Supprimer cette séquence ?',
    en: 'Delete this sequence?',
    es: '¿Eliminar esta secuencia?',
    de: 'Diese Sequenz löschen?',
    it: 'Eliminare questa sequenza?',
  );

  String get commandOrPath => t(
    fr: 'Commande ou chemin',
    en: 'Command or path',
    es: 'Comando o ruta',
    de: 'Befehl oder Pfad',
    it: 'Comando o percorso',
  );
  String get argumentsOptional => t(
    fr: 'Arguments (optionnels)',
    en: 'Arguments (optional)',
    es: 'Argumentos (opcionales)',
    de: 'Argumente (optional)',
    it: 'Argomenti (facoltativi)',
  );
  String get workingFolder => t(
    fr: 'Dossier de travail',
    en: 'Working folder',
    es: 'Carpeta de trabajo',
    de: 'Arbeitsordner',
    it: 'Cartella di lavoro',
  );
  String get typeLabel =>
      t(fr: 'Type', en: 'Type', es: 'Tipo', de: 'Typ', it: 'Tipo');
  String get automatic => t(
    fr: 'Automatique',
    en: 'Automatic',
    es: 'Automático',
    de: 'Automatisch',
    it: 'Automatico',
  );
  String get executable => t(
    fr: 'Exécutable',
    en: 'Executable',
    es: 'Ejecutable',
    de: 'Programm',
    it: 'Eseguibile',
  );
  String get scriptType => t(
    fr: 'Script (.ps1, .bat, .py, .js)',
    en: 'Script (.ps1, .bat, .py, .js)',
    es: 'Script (.ps1, .bat, .py, .js)',
    de: 'Skript (.ps1, .bat, .py, .js)',
    it: 'Script (.ps1, .bat, .py, .js)',
  );
  String get shellCommand => t(
    fr: 'Commande shell',
    en: 'Shell command',
    es: 'Comando shell',
    de: 'Shell-Befehl',
    it: 'Comando shell',
  );
  String get output =>
      t(fr: 'Sortie', en: 'Output', es: 'Salida', de: 'Ausgabe', it: 'Output');
  String get logInApp => t(
    fr: 'Journal dans l’application',
    en: 'Log inside the app',
    es: 'Registro en la aplicación',
    de: 'Protokoll in der App',
    it: 'Registro nell’app',
  );
  String get nativeTerminal => t(
    fr: 'Terminal Windows natif',
    en: 'Native Windows terminal',
    es: 'Terminal nativo de Windows',
    de: 'Natives Windows-Terminal',
    it: 'Terminale Windows nativo',
  );
  String get icon =>
      t(fr: 'Icône', en: 'Icon', es: 'Icono', de: 'Symbol', it: 'Icona');
  String get confirmBeforeLaunch => t(
    fr: 'Demander confirmation avant lancement',
    en: 'Ask for confirmation before running',
    es: 'Pedir confirmación antes de ejecutar',
    de: 'Vor dem Start bestätigen',
    it: 'Chiedi conferma prima dell’avvio',
  );
  String get askExtraArgs => t(
    fr: 'Demander des arguments supplémentaires au lancement',
    en: 'Ask for extra arguments when running',
    es: 'Pedir argumentos extra al ejecutar',
    de: 'Beim Start zusätzliche Argumente fragen',
    it: 'Chiedi argomenti extra all’avvio',
  );
  String get browseFile => t(
    fr: 'Parcourir un fichier ou une application',
    en: 'Browse for a file or app',
    es: 'Buscar un archivo o aplicación',
    de: 'Datei oder App durchsuchen',
    it: 'Sfoglia un file o un’app',
  );
  String get chooseFile => t(
    fr: 'Choisir un fichier ou une application',
    en: 'Choose a file or an application',
    es: 'Elegir un archivo o una aplicación',
    de: 'Datei oder Anwendung wählen',
    it: 'Scegli un file o un’applicazione',
  );
  String get iconWebUnavailable => t(
    fr: 'Chargement d’icône indisponible en preview web.',
    en: 'Icon loading is unavailable in the web preview.',
    es: 'La carga de iconos no está disponible en la vista web.',
    de: 'Symbole lassen sich in der Webvorschau nicht laden.',
    it: 'Il caricamento delle icone non è disponibile nell’anteprima web.',
  );
  String get browseDesktopOnly => t(
    fr: 'Le parcours de fichier est disponible dans routine.exe.',
    en: 'File browsing is available in routine.exe.',
    es: 'Examinar archivos está disponible en routine.exe.',
    de: 'Die Dateiauswahl gibt es in routine.exe.',
    it: 'La selezione file è disponibile in routine.exe.',
  );
  String get section => t(
    fr: 'Section',
    en: 'Section',
    es: 'Sección',
    de: 'Abschnitt',
    it: 'Sezione',
  );
  String get launchChoices => t(
    fr: 'Choix au lancement',
    en: 'Choices at launch',
    es: 'Opciones al ejecutar',
    de: 'Auswahl beim Start',
    it: 'Scelte all’avvio',
  );
  String get addChoice => t(
    fr: 'Ajouter un choix',
    en: 'Add a choice',
    es: 'Añadir una opción',
    de: 'Auswahl hinzufügen',
    it: 'Aggiungi una scelta',
  );
  String get choicesHelp => t(
    fr: 'Un groupe = une question (pays, mode, champ libre…). Les valeurs restent éditables au lancement.',
    en: 'One group = one question (country, mode, free field…). Values stay editable at launch.',
    es: 'Un grupo = una pregunta (país, modo, campo libre…). Los valores siguen siendo editables al ejecutar.',
    de: 'Eine Gruppe = eine Frage (Land, Modus, freies Feld…). Die Werte bleiben beim Start editierbar.',
    it: 'Un gruppo = una domanda (paese, modalità, campo libero…). I valori restano modificabili all’avvio.',
  );
  String get moveUp => t(
    fr: 'Monter',
    en: 'Move up',
    es: 'Subir',
    de: 'Nach oben',
    it: 'Sposta su',
  );
  String get moveDown => t(
    fr: 'Descendre',
    en: 'Move down',
    es: 'Bajar',
    de: 'Nach unten',
    it: 'Sposta giù',
  );
  String get labelExample => t(
    fr: 'Libellé (ex. Pays)',
    en: 'Label (e.g. Country)',
    es: 'Etiqueta (ej. País)',
    de: 'Bezeichnung (z. B. Land)',
    it: 'Etichetta (es. Paese)',
  );
  String get includeFreeField => t(
    fr: 'Inclure un champ libre',
    en: 'Include a free field',
    es: 'Incluir un campo libre',
    de: 'Freies Feld einschließen',
    it: 'Includi un campo libero',
  );
  String get defaultValue => t(
    fr: 'Valeur par défaut',
    en: 'Default value',
    es: 'Valor predeterminado',
    de: 'Standardwert',
    it: 'Valore predefinito',
  );
  String get displayName => t(
    fr: 'Nom affiché',
    en: 'Display name',
    es: 'Nombre mostrado',
    de: 'Anzeigename',
    it: 'Nome visualizzato',
  );
  String get valueExample => t(
    fr: 'Valeur (ex. -France)',
    en: 'Value (e.g. -France)',
    es: 'Valor (ej. -Francia)',
    de: 'Wert (z. B. -Frankreich)',
    it: 'Valore (es. -Francia)',
  );
  String get remove => t(
    fr: 'Retirer',
    en: 'Remove',
    es: 'Quitar',
    de: 'Entfernen',
    it: 'Rimuovi',
  );
  String get option =>
      t(fr: 'Option', en: 'Option', es: 'Opción', de: 'Option', it: 'Opzione');
  String get presetReplies => t(
    fr: 'Réponses prédéfinies (saisie du script)',
    en: 'Preset replies (script input)',
    es: 'Respuestas predefinidas (entrada del script)',
    de: 'Vorgegebene Antworten (Skripteingabe)',
    it: 'Risposte predefinite (input dello script)',
  );
  String get presetHelp => t(
    fr: 'Boutons proposés dans le journal quand le script attend une entrée. Inactif dans un terminal Windows natif.',
    en: 'Buttons shown in the log when the script waits for input. Inactive in a native Windows terminal.',
    es: 'Botones del registro cuando el script espera una entrada. Inactivos en un terminal nativo de Windows.',
    de: 'Schaltflächen im Protokoll, wenn das Skript auf Eingabe wartet. Inaktiv im nativen Windows-Terminal.',
    it: 'Pulsanti nel registro quando lo script attende un input. Inattivi in un terminale Windows nativo.',
  );
  String get presetName => t(
    fr: 'Nom (ex. Oui)',
    en: 'Name (e.g. Yes)',
    es: 'Nombre (ej. Sí)',
    de: 'Name (z. B. Ja)',
    it: 'Nome (es. Sì)',
  );
  String get presetSent => t(
    fr: 'Envoyé (ex. y)',
    en: 'Sent (e.g. y)',
    es: 'Enviado (ej. y)',
    de: 'Gesendet (z. B. y)',
    it: 'Inviato (es. y)',
  );
  String get replyHint => t(
    fr: 'Répondre au script…',
    en: 'Reply to the script…',
    es: 'Responder al script…',
    de: 'Dem Skript antworten…',
    it: 'Rispondi allo script…',
  );
  String get addStep => t(
    fr: 'Ajouter une étape',
    en: 'Add a step',
    es: 'Añadir un paso',
    de: 'Schritt hinzufügen',
    it: 'Aggiungi un passaggio',
  );
  String stepN(int n) => t(
    fr: 'Étape $n',
    en: 'Step $n',
    es: 'Paso $n',
    de: 'Schritt $n',
    it: 'Passaggio $n',
  );
  String get needButtonsFirst => t(
    fr: 'Créez d’abord des boutons pour les enchaîner.',
    en: 'Create buttons first so you can chain them.',
    es: 'Crea primero botones para encadenarlos.',
    de: 'Erstelle zuerst Schaltflächen, um sie zu verbinden.',
    it: 'Crea prima i pulsanti per collegarli.',
  );
  String get runThisStep => t(
    fr: 'Lancer cette étape',
    en: 'Run this step',
    es: 'Ejecutar este paso',
    de: 'Diesen Schritt starten',
    it: 'Avvia questo passaggio',
  );
  String get alwaysFirst => t(
    fr: 'Toujours exécutée en premier',
    en: 'Always runs first',
    es: 'Siempre se ejecuta primero',
    de: 'Läuft immer zuerst',
    it: 'Eseguita sempre per prima',
  );
  String get always =>
      t(fr: 'Toujours', en: 'Always', es: 'Siempre', de: 'Immer', it: 'Sempre');
  String get ifPreviousOk => t(
    fr: 'Si la précédente a réussi (code 0)',
    en: 'If the previous one succeeded (code 0)',
    es: 'Si el anterior tuvo éxito (código 0)',
    de: 'Wenn der vorige erfolgreich war (Code 0)',
    it: 'Se il precedente è riuscito (codice 0)',
  );
  String get ifPreviousFailed => t(
    fr: 'Si la précédente a échoué (code ≠ 0)',
    en: 'If the previous one failed (code ≠ 0)',
    es: 'Si el anterior falló (código ≠ 0)',
    de: 'Wenn der vorige fehlschlug (Code ≠ 0)',
    it: 'Se il precedente è fallito (codice ≠ 0)',
  );
  String get ifExitCode => t(
    fr: 'Si le code de sortie est…',
    en: 'If the exit code is…',
    es: 'Si el código de salida es…',
    de: 'Wenn der Exitcode … ist',
    it: 'Se il codice di uscita è…',
  );
  String get button => t(
    fr: 'Bouton',
    en: 'Button',
    es: 'Botón',
    de: 'Schaltfläche',
    it: 'Pulsante',
  );
  String get stepsHelp => t(
    fr: 'Étapes — chaque action attend la fin de la précédente',
    en: 'Steps — each action waits for the previous one to finish',
    es: 'Pasos — cada acción espera a que termine la anterior',
    de: 'Schritte — jede Aktion wartet auf das Ende der vorigen',
    it: 'Passaggi — ogni azione aspetta la fine della precedente',
  );
  String get exitCodeHint => t(
    fr: 'Code, ex. 0',
    en: 'Code, e.g. 0',
    es: 'Código, ej. 0',
    de: 'Code, z. B. 0',
    it: 'Codice, es. 0',
  );

  String get listKicker =>
      t(fr: 'LISTE', en: 'LIST', es: 'LISTA', de: 'LISTE', it: 'LISTA');
  String get nothingPending => t(
    fr: 'Rien en attente',
    en: 'Nothing pending',
    es: 'Nada pendiente',
    de: 'Nichts offen',
    it: 'Niente in sospeso',
  );
  String pendingCount(int n) => t(
    fr: '$n en attente',
    en: '$n pending',
    es: '$n pendientes',
    de: '$n offen',
    it: '$n in sospeso',
  );
  String get clearChecked => t(
    fr: 'Effacer les cochées',
    en: 'Clear checked',
    es: 'Borrar marcadas',
    de: 'Erledigte löschen',
    it: 'Cancella spuntate',
  );
  String get newTaskHint => t(
    fr: 'Nouvelle tâche…',
    en: 'New task…',
    es: 'Nueva tarea…',
    de: 'Neue Aufgabe…',
    it: 'Nuova attività…',
  );
  String get noTaskYet => t(
    fr: 'Aucune tâche pour l’instant.\nAjoutez-en une au-dessus.',
    en: 'No task yet.\nAdd one above.',
    es: 'Ninguna tarea por ahora.\nAñade una arriba.',
    de: 'Noch keine Aufgabe.\nFüge oben eine hinzu.',
    it: 'Nessuna attività per ora.\nAggiungine una sopra.',
  );

  String get weekKicker =>
      t(fr: 'SEMAINE', en: 'WEEK', es: 'SEMANA', de: 'WOCHE', it: 'SETTIMANA');
  String get prevWeek => t(
    fr: 'Semaine précédente',
    en: 'Previous week',
    es: 'Semana anterior',
    de: 'Vorige Woche',
    it: 'Settimana precedente',
  );
  String get nextWeek => t(
    fr: 'Semaine suivante',
    en: 'Next week',
    es: 'Semana siguiente',
    de: 'Nächste Woche',
    it: 'Settimana successiva',
  );
  String get addTask => t(
    fr: 'Ajouter une tâche',
    en: 'Add a task',
    es: 'Añadir una tarea',
    de: 'Aufgabe hinzufügen',
    it: 'Aggiungi un’attività',
  );
  String get chooseVisibleDay => t(
    fr: 'Choisissez au moins un jour visible.',
    en: 'Choose at least one visible day.',
    es: 'Elige al menos un día visible.',
    de: 'Wähle mindestens einen sichtbaren Tag.',
    it: 'Scegli almeno un giorno visibile.',
  );
  String get dropHere => t(
    fr: 'Déposer ici',
    en: 'Drop here',
    es: 'Soltar aquí',
    de: 'Hier ablegen',
    it: 'Rilascia qui',
  );
  String get clickToAdd => t(
    fr: 'Clic pour ajouter',
    en: 'Click to add',
    es: 'Clic para añadir',
    de: 'Klicken zum Hinzufügen',
    it: 'Clic per aggiungere',
  );
  String get dragHalfDay => t(
    fr: 'Glisser vers une autre demi-journée',
    en: 'Drag to another half-day',
    es: 'Arrastrar a otra media jornada',
    de: 'In eine andere Tageshälfte ziehen',
    it: 'Trascina in un’altra mezza giornata',
  );
  String get journalDots => t(
    fr: 'Journal…',
    en: 'Journal…',
    es: 'Diario…',
    de: 'Tagebuch…',
    it: 'Diario…',
  );
  String get taskTitleHint => t(
    fr: 'Titre de la tâche',
    en: 'Task title',
    es: 'Título de la tarea',
    de: 'Aufgabentitel',
    it: 'Titolo dell’attività',
  );
  String get taskDescHint => t(
    fr: 'Description visible dans l’agenda',
    en: 'Description shown on the calendar',
    es: 'Descripción visible en la agenda',
    de: 'Beschreibung im Kalender',
    it: 'Descrizione visibile in agenda',
  );
  String get once => t(
    fr: 'Une seule fois',
    en: 'Once',
    es: 'Una sola vez',
    de: 'Einmal',
    it: 'Una sola volta',
  );
  String get everyNDays => t(
    fr: 'Tous les N jours',
    en: 'Every N days',
    es: 'Cada N días',
    de: 'Alle N Tage',
    it: 'Ogni N giorni',
  );
  String get everyNWeeks => t(
    fr: 'Toutes les N semaines',
    en: 'Every N weeks',
    es: 'Cada N semanas',
    de: 'Alle N Wochen',
    it: 'Ogni N settimane',
  );
  String get everyNMonths => t(
    fr: 'Tous les N mois',
    en: 'Every N months',
    es: 'Cada N meses',
    de: 'Alle N Monate',
    it: 'Ogni N mesi',
  );
  String get prevMonth => t(
    fr: 'Mois précédent',
    en: 'Previous month',
    es: 'Mes anterior',
    de: 'Voriger Monat',
    it: 'Mese precedente',
  );
  String get nextMonth => t(
    fr: 'Mois suivant',
    en: 'Next month',
    es: 'Mes siguiente',
    de: 'Nächster Monat',
    it: 'Mese successivo',
  );
  String get noteWritten => t(
    fr: 'Note écrite',
    en: 'Note written',
    es: 'Nota escrita',
    de: 'Notiz geschrieben',
    it: 'Nota scritta',
  );
  String get open =>
      t(fr: 'Ouvrir', en: 'Open', es: 'Abrir', de: 'Öffnen', it: 'Apri');
  String get highlightedDays => t(
    fr: 'Les jours surlignés ont déjà une note.',
    en: 'Highlighted days already have a note.',
    es: 'Los días resaltados ya tienen una nota.',
    de: 'Markierte Tage haben schon eine Notiz.',
    it: 'I giorni evidenziati hanno già una nota.',
  );
  String get halfDay => t(
    fr: 'Demi-journée',
    en: 'Half-day',
    es: 'Media jornada',
    de: 'Tageshälfte',
    it: 'Mezza giornata',
  );
  String get recurrence => t(
    fr: 'Récurrence',
    en: 'Repeat',
    es: 'Repetición',
    de: 'Wiederholung',
    it: 'Ripetizione',
  );
  String intervalEvery(String unit) => t(
    fr: 'Intervalle (tous les … $unit)',
    en: 'Interval (every … $unit)',
    es: 'Intervalo (cada … $unit)',
    de: 'Intervall (alle … $unit)',
    it: 'Intervallo (ogni … $unit)',
  );
  String get unitDays => t(
    fr: 'jour(s)',
    en: 'day(s)',
    es: 'día(s)',
    de: 'Tag(e)',
    it: 'giorno/i',
  );
  String get unitWeeks => t(
    fr: 'semaine(s)',
    en: 'week(s)',
    es: 'semana(s)',
    de: 'Woche(n)',
    it: 'settimana/e',
  );
  String get unitMonths => t(
    fr: 'mois',
    en: 'month(s)',
    es: 'mes(es)',
    de: 'Monat(e)',
    it: 'mese/i',
  );

  List<String> get weekdays => tList(
    fr: [
      'lundi',
      'mardi',
      'mercredi',
      'jeudi',
      'vendredi',
      'samedi',
      'dimanche',
    ],
    en: [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    es: [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ],
    de: [
      'Montag',
      'Dienstag',
      'Mittwoch',
      'Donnerstag',
      'Freitag',
      'Samstag',
      'Sonntag',
    ],
    it: [
      'lunedì',
      'martedì',
      'mercoledì',
      'giovedì',
      'venerdì',
      'sabato',
      'domenica',
    ],
  );
  List<String> get dayInitials => tList(
    fr: ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
    en: ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    es: ['L', 'M', 'X', 'J', 'V', 'S', 'D'],
    de: ['M', 'D', 'M', 'D', 'F', 'S', 'S'],
    it: ['L', 'M', 'M', 'G', 'V', 'S', 'D'],
  );
  List<String> get dayShort => tList(
    fr: ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
    en: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    es: ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'],
    de: ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'],
    it: ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'],
  );
  List<String> get months => tList(
    fr: [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ],
    en: [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    es: [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ],
    de: [
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember',
    ],
    it: [
      'gennaio',
      'febbraio',
      'marzo',
      'aprile',
      'maggio',
      'giugno',
      'luglio',
      'agosto',
      'settembre',
      'ottobre',
      'novembre',
      'dicembre',
    ],
  );

  List<String> tList({
    required List<String> fr,
    required List<String> en,
    required List<String> es,
    required List<String> de,
    required List<String> it,
  }) {
    return switch (code) {
      'en' => en,
      'es' => es,
      'de' => de,
      'it' => it,
      _ => fr,
    };
  }

  String dateLine(DateTime date) {
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return '$weekday ${date.day} $month ${date.year}';
  }

  String journalFull(DateTime date) => '$journal · ${dateLine(date)}';

  String get notebookKicker => t(
    fr: 'CARNET',
    en: 'NOTEBOOK',
    es: 'CUADERNO',
    de: 'HEFT',
    it: 'QUADERNO',
  );
  String get newNote => t(
    fr: 'Nouvelle note',
    en: 'New note',
    es: 'Nueva nota',
    de: 'Neue Notiz',
    it: 'Nuova nota',
  );
  String get folderInOptions => t(
    fr: 'Dossier défini dans Options',
    en: 'Folder set in Settings',
    es: 'Carpeta definida en Ajustes',
    de: 'Ordner in den Einstellungen',
    it: 'Cartella definita in Opzioni',
  );
  String get deleteNoteTitle => t(
    fr: 'Supprimer la note ?',
    en: 'Delete this note?',
    es: '¿Eliminar la nota?',
    de: 'Notiz löschen?',
    it: 'Eliminare la nota?',
  );
  String deleteNoteBody(String file) => t(
    fr: 'Le fichier $file sera retiré du disque.',
    en: 'The file $file will be removed from disk.',
    es: 'El archivo $file se borrará del disco.',
    de: 'Die Datei $file wird von der Festplatte entfernt.',
    it: 'Il file $file sarà rimosso dal disco.',
  );
  String get journalToday => t(
    fr: 'Journal du jour',
    en: 'Today’s journal',
    es: 'Diario de hoy',
    de: 'Tagebuch von heute',
    it: 'Diario di oggi',
  );
  String get prevDay => t(
    fr: 'Jour précédent',
    en: 'Previous day',
    es: 'Día anterior',
    de: 'Voriger Tag',
    it: 'Giorno precedente',
  );
  String get nextDay => t(
    fr: 'Jour suivant',
    en: 'Next day',
    es: 'Día siguiente',
    de: 'Nächster Tag',
    it: 'Giorno successivo',
  );
  String get pickDate => t(
    fr: 'Choisir une date',
    en: 'Pick a date',
    es: 'Elegir una fecha',
    de: 'Datum wählen',
    it: 'Scegli una data',
  );
  String get noNotesYet => t(
    fr: 'Aucune note pour l’instant',
    en: 'No notes yet',
    es: 'Ninguna nota por ahora',
    de: 'Noch keine Notiz',
    it: 'Nessuna nota per ora',
  );
  String get noNotesInTab => t(
    fr: 'Aucune note dans cet onglet',
    en: 'No notes in this tab',
    es: 'Ninguna nota en esta pestaña',
    de: 'Keine Notiz in diesem Register',
    it: 'Nessuna nota in questa scheda',
  );
  String get classify => t(
    fr: 'Classer…',
    en: 'File under…',
    es: 'Clasificar…',
    de: 'Einordnen…',
    it: 'Classifica…',
  );
  String get chooseNote => t(
    fr: 'Choisissez une note pour l’éditer',
    en: 'Choose a note to edit',
    es: 'Elige una nota para editarla',
    de: 'Wähle eine Notiz zum Bearbeiten',
    it: 'Scegli una nota da modificare',
  );
  String get saving => t(
    fr: 'Enregistrement…',
    en: 'Saving…',
    es: 'Guardando…',
    de: 'Speichern…',
    it: 'Salvataggio…',
  );
  String get modified => t(
    fr: 'Modification',
    en: 'Edited',
    es: 'Modificado',
    de: 'Geändert',
    it: 'Modifica',
  );
  String get saved => t(
    fr: 'Enregistré',
    en: 'Saved',
    es: 'Guardado',
    de: 'Gespeichert',
    it: 'Salvato',
  );
  String get allTabs =>
      t(fr: 'Tous', en: 'All', es: 'Todos', de: 'Alle', it: 'Tutti');
  String get newTab => t(
    fr: 'Nouvel onglet',
    en: 'New tab',
    es: 'Nueva pestaña',
    de: 'Neues Register',
    it: 'Nuova scheda',
  );
  String get editTab => t(
    fr: 'Modifier l’onglet',
    en: 'Edit tab',
    es: 'Editar pestaña',
    de: 'Register bearbeiten',
    it: 'Modifica scheda',
  );
  String get deleteTab => t(
    fr: 'Supprimer l’onglet',
    en: 'Delete tab',
    es: 'Eliminar pestaña',
    de: 'Register löschen',
    it: 'Elimina scheda',
  );
  String get deleteTabQuestion => t(
    fr: 'Supprimer cet onglet ?',
    en: 'Delete this tab?',
    es: '¿Eliminar esta pestaña?',
    de: 'Dieses Register löschen?',
    it: 'Eliminare questa scheda?',
  );
  String deleteTabBody(String name) => t(
    fr: 'Les notes restent. Elles ne seront plus classées dans « $name ».',
    en: 'Notes stay. They will no longer be filed under “$name”.',
    es: 'Las notas se quedan. Ya no estarán en « $name ».',
    de: 'Die Notizen bleiben. Sie sind nicht mehr unter „$name“ eingeordnet.',
    it: 'Le note restano. Non saranno più classificate in « $name ».',
  );
  String get classifyNote => t(
    fr: 'Classer la note',
    en: 'File the note',
    es: 'Clasificar la nota',
    de: 'Notiz einordnen',
    it: 'Classifica la nota',
  );
  String get noTab => t(
    fr: 'Sans onglet',
    en: 'No tab',
    es: 'Sin pestaña',
    de: 'Ohne Register',
    it: 'Senza scheda',
  );
  String get clickToEditTable => t(
    fr: 'Cliquer pour modifier le tableau',
    en: 'Click to edit the table',
    es: 'Clic para editar la tabla',
    de: 'Klicken, um die Tabelle zu bearbeiten',
    it: 'Clic per modificare la tabella',
  );
  String get editTable => t(
    fr: 'Modifier le tableau',
    en: 'Edit table',
    es: 'Editar tabla',
    de: 'Tabelle bearbeiten',
    it: 'Modifica tabella',
  );
  String get deleteTable => t(
    fr: 'Supprimer',
    en: 'Delete',
    es: 'Eliminar',
    de: 'Löschen',
    it: 'Elimina',
  );
  String get columnPlus => t(
    fr: 'Colonne +',
    en: 'Column +',
    es: 'Columna +',
    de: 'Spalte +',
    it: 'Colonna +',
  );
  String get rowPlus =>
      t(fr: 'Ligne +', en: 'Row +', es: 'Fila +', de: 'Zeile +', it: 'Riga +');
  String get columnMinus => t(
    fr: 'Colonne −',
    en: 'Column −',
    es: 'Columna −',
    de: 'Spalte −',
    it: 'Colonna −',
  );
  String get rowMinus =>
      t(fr: 'Ligne −', en: 'Row −', es: 'Fila −', de: 'Zeile −', it: 'Riga −');
  String columnName(int n) => t(
    fr: 'Colonne $n',
    en: 'Column $n',
    es: 'Columna $n',
    de: 'Spalte $n',
    it: 'Colonna $n',
  );
  String get insertTable => t(
    fr: 'Insérer un tableau',
    en: 'Insert a table',
    es: 'Insertar una tabla',
    de: 'Tabelle einfügen',
    it: 'Inserisci una tabella',
  );
  String get writeNote => t(
    fr: 'Écrivez votre note…',
    en: 'Write your note…',
    es: 'Escribe tu nota…',
    de: 'Schreibe deine Notiz…',
    it: 'Scrivi la tua nota…',
  );
  String get bold => t(
    fr: 'Gras (Ctrl+B)',
    en: 'Bold (Ctrl+B)',
    es: 'Negrita (Ctrl+B)',
    de: 'Fett (Strg+B)',
    it: 'Grassetto (Ctrl+B)',
  );
  String get italic => t(
    fr: 'Italique (Ctrl+I)',
    en: 'Italic (Ctrl+I)',
    es: 'Cursiva (Ctrl+I)',
    de: 'Kursiv (Strg+I)',
    it: 'Corsivo (Ctrl+I)',
  );
  String get underline => t(
    fr: 'Souligné',
    en: 'Underline',
    es: 'Subrayado',
    de: 'Unterstrichen',
    it: 'Sottolineato',
  );
  String get strike => t(
    fr: 'Barré',
    en: 'Strikethrough',
    es: 'Tachado',
    de: 'Durchgestrichen',
    it: 'Barrato',
  );
  String get inlineCode =>
      t(fr: 'Code', en: 'Code', es: 'Código', de: 'Code', it: 'Codice');
  String get heading => t(
    fr: 'Titre',
    en: 'Heading',
    es: 'Título',
    de: 'Überschrift',
    it: 'Titolo',
  );
  String get subheading => t(
    fr: 'Sous-titre',
    en: 'Subheading',
    es: 'Subtítulo',
    de: 'Untertitel',
    it: 'Sottotitolo',
  );
  String get bulletList =>
      t(fr: 'Liste', en: 'List', es: 'Lista', de: 'Liste', it: 'Elenco');
  String get numberedList => t(
    fr: 'Liste numérotée',
    en: 'Numbered list',
    es: 'Lista numerada',
    de: 'Nummerierte Liste',
    it: 'Elenco numerato',
  );
  String get checkbox => t(
    fr: 'Case à cocher',
    en: 'Checkbox',
    es: 'Casilla',
    de: 'Kontrollkästchen',
    it: 'Casella',
  );
  String get quote =>
      t(fr: 'Citation', en: 'Quote', es: 'Cita', de: 'Zitat', it: 'Citazione');
  String get link =>
      t(fr: 'Lien', en: 'Link', es: 'Enlace', de: 'Link', it: 'Link');
  String get table =>
      t(fr: 'Tableau', en: 'Table', es: 'Tabla', de: 'Tabelle', it: 'Tabella');
  String get textSize => t(
    fr: 'Taille du texte',
    en: 'Text size',
    es: 'Tamaño del texto',
    de: 'Textgröße',
    it: 'Dimensione del testo',
  );
  String get sizeSmall =>
      t(fr: 'Petit', en: 'Small', es: 'Pequeño', de: 'Klein', it: 'Piccolo');
  String get sizeSmallPlus => t(
    fr: 'Petit +',
    en: 'Small +',
    es: 'Pequeño +',
    de: 'Klein +',
    it: 'Piccolo +',
  );
  String get sizeNormal =>
      t(fr: 'Normal', en: 'Normal', es: 'Normal', de: 'Normal', it: 'Normale');
  String get sizeMedium =>
      t(fr: 'Moyen', en: 'Medium', es: 'Medio', de: 'Mittel', it: 'Medio');
  String get sizeLarge =>
      t(fr: 'Grand', en: 'Large', es: 'Grande', de: 'Groß', it: 'Grande');
  String get sizeHuge => t(
    fr: 'Très grand',
    en: 'Very large',
    es: 'Muy grande',
    de: 'Sehr groß',
    it: 'Molto grande',
  );
  String get sizeGiant =>
      t(fr: 'Énorme', en: 'Huge', es: 'Enorme', de: 'Riesig', it: 'Enorme');
  String get linkWord =>
      t(fr: 'lien', en: 'link', es: 'enlace', de: 'Link', it: 'link');

  String get assignedBoard => t(
    fr: 'Board assigné',
    en: 'Assigned board',
    es: 'Tablero asignado',
    de: 'Zugewiesenes Board',
    it: 'Bacheca assegnata',
  );
  String get noIssues => t(
    fr: 'Aucun ticket ouvert assigné sur ce board.',
    en: 'No open ticket assigned on this board.',
    es: 'Ningún ticket abierto asignado en este tablero.',
    de: 'Kein offenes Ticket auf diesem Board.',
    it: 'Nessun ticket aperto assegnato su questa bacheca.',
  );
  String get collapseColumn => t(
    fr: 'Réduire la colonne',
    en: 'Collapse column',
    es: 'Plegar columna',
    de: 'Spalte einklappen',
    it: 'Comprimi colonna',
  );
  String get jiraConnectTitle => t(
    fr: 'Connexion Jira',
    en: 'Jira connection',
    es: 'Conexión Jira',
    de: 'Jira-Verbindung',
    it: 'Connessione Jira',
  );
  String get jiraConnectBody => t(
    fr: 'Indique l’URL de ton espace Atlassian, l’e-mail du compte, et un jeton API. Routine n’utilise pas le mot de passe.',
    en: 'Enter your Atlassian site URL, the account email, and an API token. Routine does not use the password.',
    es: 'Indica la URL de tu sitio Atlassian, el correo de la cuenta y un token API. Routine no usa la contraseña.',
    de: 'Gib die URL deines Atlassian-Bereichs, die Konto-E-Mail und ein API-Token an. Routine nutzt nicht das Passwort.',
    it: 'Indica l’URL del sito Atlassian, l’e-mail dell’account e un token API. Routine non usa la password.',
  );
  String get createToken => t(
    fr: 'Créer un jeton API Atlassian',
    en: 'Create an Atlassian API token',
    es: 'Crear un token API de Atlassian',
    de: 'Atlassian-API-Token erstellen',
    it: 'Crea un token API Atlassian',
  );
  String get connect => t(
    fr: 'Connecter',
    en: 'Connect',
    es: 'Conectar',
    de: 'Verbinden',
    it: 'Connetti',
  );
  String get jiraSettings => t(
    fr: 'Paramètres',
    en: 'Settings',
    es: 'Ajustes',
    de: 'Einstellungen',
    it: 'Impostazioni',
  );
  String get connectionAndBoard => t(
    fr: 'Connexion et board',
    en: 'Connection and board',
    es: 'Conexión y tablero',
    de: 'Verbindung und Board',
    it: 'Connessione e bacheca',
  );
  String get board =>
      t(fr: 'Board', en: 'Board', es: 'Tablero', de: 'Board', it: 'Bacheca');
  String get atlassianEmail => t(
    fr: 'E-mail Atlassian',
    en: 'Atlassian email',
    es: 'Correo de Atlassian',
    de: 'Atlassian-E-Mail',
    it: 'E-mail Atlassian',
  );
  String get apiToken => t(
    fr: 'Jeton API',
    en: 'API token',
    es: 'Token API',
    de: 'API-Token',
    it: 'Token API',
  );
  String get keepToken => t(
    fr: 'Laisser vide pour garder le jeton',
    en: 'Leave empty to keep the token',
    es: 'Déjalo vacío para conservar el token',
    de: 'Leer lassen, um das Token zu behalten',
    it: 'Lascia vuoto per tenere il token',
  );
  String get others =>
      t(fr: 'Autres', en: 'Other', es: 'Otros', de: 'Andere', it: 'Altri');
  String get noDescription => t(
    fr: 'Pas de description.',
    en: 'No description.',
    es: 'Sin descripción.',
    de: 'Keine Beschreibung.',
    it: 'Nessuna descrizione.',
  );
  String get time =>
      t(fr: 'Temps', en: 'Time', es: 'Tiempo', de: 'Zeit', it: 'Tempo');
  String get estimated => t(
    fr: 'Estimé',
    en: 'Estimated',
    es: 'Estimado',
    de: 'Geschätzt',
    it: 'Stimato',
  );
  String get spent => t(
    fr: 'Passé',
    en: 'Spent',
    es: 'Dedicado',
    de: 'Gebucht',
    it: 'Impiegato',
  );
  String get remaining => t(
    fr: 'Reste',
    en: 'Remaining',
    es: 'Restante',
    de: 'Rest',
    it: 'Rimanente',
  );
  String get logTime => t(
    fr: 'Logger du temps',
    en: 'Log time',
    es: 'Registrar tiempo',
    de: 'Zeit buchen',
    it: 'Registra tempo',
  );
  String get editEntry => t(
    fr: 'Modifier l’entrée',
    en: 'Edit entry',
    es: 'Editar entrada',
    de: 'Eintrag bearbeiten',
    it: 'Modifica voce',
  );
  String get durationHelp => t(
    fr: 'Durée au format Jira : 15m, 1h, 1h 30m, 1j…',
    en: 'Jira duration: 15m, 1h, 1h 30m, 1d…',
    es: 'Duración Jira: 15m, 1h, 1h 30m, 1d…',
    de: 'Jira-Dauer: 15m, 1h, 1h 30m, 1d…',
    it: 'Durata Jira: 15m, 1h, 1h 30m, 1d…',
  );
  String get duration =>
      t(fr: 'Durée', en: 'Duration', es: 'Duración', de: 'Dauer', it: 'Durata');
  String get newRemaining => t(
    fr: 'Nouveau reste',
    en: 'New remaining',
    es: 'Nuevo restante',
    de: 'Neuer Rest',
    it: 'Nuovo rimanente',
  );
  String get comment => t(
    fr: 'Commentaire',
    en: 'Comment',
    es: 'Comentario',
    de: 'Kommentar',
    it: 'Commento',
  );
  String get whatYouDid => t(
    fr: 'Ce que tu as fait',
    en: 'What you did',
    es: 'Lo que hiciste',
    de: 'Was du gemacht hast',
    it: 'Che cosa hai fatto',
  );
  String get sending => t(
    fr: 'Envoi…',
    en: 'Sending…',
    es: 'Enviando…',
    de: 'Senden…',
    it: 'Invio…',
  );
  String get saveTime => t(
    fr: 'Enregistrer le temps',
    en: 'Save time',
    es: 'Guardar tiempo',
    de: 'Zeit speichern',
    it: 'Salva tempo',
  );
  String get updateEntry => t(
    fr: 'Mettre à jour',
    en: 'Update',
    es: 'Actualizar',
    de: 'Aktualisieren',
    it: 'Aggiorna',
  );
  String get worklog => t(
    fr: 'Journal',
    en: 'Work log',
    es: 'Registro',
    de: 'Zeitprotokoll',
    it: 'Registro',
  );
  String get comments => t(
    fr: 'Commentaires',
    en: 'Comments',
    es: 'Comentarios',
    de: 'Kommentare',
    it: 'Commenti',
  );
  String get empty => t(
    fr: '(vide)',
    en: '(empty)',
    es: '(vacío)',
    de: '(leer)',
    it: '(vuoto)',
  );
  String get tracking => t(
    fr: 'Suivi',
    en: 'Tracking',
    es: 'Seguimiento',
    de: 'Verfolgung',
    it: 'Monitoraggio',
  );
  String reportedBy(String name) => t(
    fr: 'Rapporté par $name',
    en: 'Reported by $name',
    es: 'Informado por $name',
    de: 'Gemeldet von $name',
    it: 'Segnalato da $name',
  );
  String createdOn(String date) => t(
    fr: 'créé $date',
    en: 'created $date',
    es: 'creado $date',
    de: 'erstellt $date',
    it: 'creato $date',
  );
  String modifiedOn(String date) => t(
    fr: 'modifié $date',
    en: 'updated $date',
    es: 'modificado $date',
    de: 'geändert $date',
    it: 'modificato $date',
  );
  String parentOf(String key) => t(
    fr: 'Parent $key',
    en: 'Parent $key',
    es: 'Padre $key',
    de: 'Übergeordnet $key',
    it: 'Genitore $key',
  );
  String get noEstimate => t(
    fr: 'Pas d’estimation ni de temps saisi.',
    en: 'No estimate and no time logged.',
    es: 'Sin estimación ni tiempo registrado.',
    de: 'Keine Schätzung und keine gebuchte Zeit.',
    it: 'Nessuna stima né tempo registrato.',
  );
  String spentOnly(String spent) => t(
    fr: 'Passé $spent · pas d’estimation',
    en: 'Spent $spent · no estimate',
    es: 'Dedicado $spent · sin estimación',
    de: 'Gebucht $spent · keine Schätzung',
    it: 'Impiegato $spent · nessuna stima',
  );
  String spentOf(String spent, String original) => t(
    fr: 'Passé $spent / $original',
    en: 'Spent $spent / $original',
    es: 'Dedicado $spent / $original',
    de: 'Gebucht $spent / $original',
    it: 'Impiegato $spent / $original',
  );
  String spentOverflow(String spent, String original, String extra) => t(
    fr: 'Passé $spent / $original · dépassement $extra',
    en: 'Spent $spent / $original · over by $extra',
    es: 'Dedicado $spent / $original · exceso $extra',
    de: 'Gebucht $spent / $original · Überzug $extra',
    it: 'Impiegato $spent / $original · superato di $extra',
  );
  String get deleteEntry => t(
    fr: 'Supprimer cette entrée ?',
    en: 'Delete this entry?',
    es: '¿Eliminar esta entrada?',
    de: 'Diesen Eintrag löschen?',
    it: 'Eliminare questa voce?',
  );
  String get timeSaved => t(
    fr: 'Temps enregistré',
    en: 'Time saved',
    es: 'Tiempo guardado',
    de: 'Zeit gespeichert',
    it: 'Tempo salvato',
  );
  String get badDuration => t(
    fr: 'Indique une durée Jira, par exemple 15m ou 1h 30m.',
    en: 'Enter a Jira duration, for example 15m or 1h 30m.',
    es: 'Indica una duración Jira, por ejemplo 15m o 1h 30m.',
    de: 'Gib eine Jira-Dauer an, zum Beispiel 15m oder 1h 30m.',
    it: 'Indica una durata Jira, per esempio 15m o 1h 30m.',
  );
  String get invalidDuration => t(
    fr: 'Durée invalide. Exemple : 15m, 1h, 1h 30m, 1j.',
    en: 'Invalid duration. Example: 15m, 1h, 1h 30m, 1d.',
    es: 'Duración no válida. Ejemplo: 15m, 1h, 1h 30m, 1d.',
    de: 'Ungültige Dauer. Beispiel: 15m, 1h, 1h 30m, 1d.',
    it: 'Durata non valida. Esempio: 15m, 1h, 1h 30m, 1d.',
  );
  String get jiraRejectsTime => t(
    fr: 'Jira refuse cette saisie de temps. Vérifie la durée (ex. 1h 30m).',
    en: 'Jira rejected this time entry. Check the duration (e.g. 1h 30m).',
    es: 'Jira rechaza este tiempo. Revisa la duración (ej. 1h 30m).',
    de: 'Jira lehnt diese Zeit ab. Prüfe die Dauer (z. B. 1h 30m).',
    it: 'Jira rifiuta questo tempo. Controlla la durata (es. 1h 30m).',
  );
  String get jiraRejectsEdit => t(
    fr: 'Jira refuse cette modification. Vérifie la durée (ex. 1h 30m).',
    en: 'Jira rejected this change. Check the duration (e.g. 1h 30m).',
    es: 'Jira rechaza este cambio. Revisa la duración (ej. 1h 30m).',
    de: 'Jira lehnt diese Änderung ab. Prüfe die Dauer (z. B. 1h 30m).',
    it: 'Jira rifiuta questa modifica. Controlla la durata (es. 1h 30m).',
  );
  String get worklogMissing => t(
    fr: 'Entrée de temps introuvable.',
    en: 'Time entry not found.',
    es: 'Entrada de tiempo no encontrada.',
    de: 'Zeiteintrag nicht gefunden.',
    it: 'Voce di tempo non trovata.',
  );
  String get missingCredentials => t(
    fr: 'Renseigne l’URL, l’e-mail et le jeton API.',
    en: 'Enter the URL, email, and API token.',
    es: 'Indica la URL, el correo y el token API.',
    de: 'Gib URL, E-Mail und API-Token an.',
    it: 'Indica URL, e-mail e token API.',
  );
  String noTransition(String column, String key) => t(
    fr: 'Aucun passage de workflow vers « $column » pour $key.',
    en: 'No workflow transition to “$column” for $key.',
    es: 'No hay transición de workflow hacia « $column » para $key.',
    de: 'Kein Workflow-Übergang zu „$column“ für $key.',
    it: 'Nessuna transizione di workflow verso « $column » per $key.',
  );
  String get jiraDesktopOnly => t(
    fr: 'Jira n’est disponible que dans routine.exe (pas en preview web).',
    en: 'Jira is only available in routine.exe (not in the web preview).',
    es: 'Jira solo está disponible en routine.exe (no en la vista web).',
    de: 'Jira gibt es nur in routine.exe (nicht in der Webvorschau).',
    it: 'Jira è disponibile solo in routine.exe (non nell’anteprima web).',
  );
  String get jiraUrlRequired => t(
    fr: 'L’URL Jira est obligatoire.',
    en: 'The Jira URL is required.',
    es: 'La URL de Jira es obligatoria.',
    de: 'Die Jira-URL ist erforderlich.',
    it: 'L’URL Jira è obbligatoria.',
  );
  String jiraHttp(int code) => t(
    fr: 'Jira a répondu $code.',
    en: 'Jira responded $code.',
    es: 'Jira respondió $code.',
    de: 'Jira hat mit $code geantwortet.',
    it: 'Jira ha risposto $code.',
  );
  String get jiraBadMove => t(
    fr: 'Jira refuse ce déplacement (champs obligatoires ou workflow).',
    en: 'Jira rejected this move (required fields or workflow).',
    es: 'Jira rechaza este movimiento (campos obligatorios o workflow).',
    de: 'Jira lehnt diese Verschiebung ab (Pflichtfelder oder Workflow).',
    it: 'Jira rifiuta questo spostamento (campi obbligatori o workflow).',
  );
  String get jiraBadAuth => t(
    fr: 'Identifiants refusés. Vérifie l’e-mail et le jeton API.',
    en: 'Credentials rejected. Check the email and API token.',
    es: 'Credenciales rechazadas. Revisa el correo y el token API.',
    de: 'Zugangsdaten abgelehnt. Prüfe E-Mail und API-Token.',
    it: 'Credenziali rifiutate. Controlla e-mail e token API.',
  );
  String get jiraNotFound => t(
    fr: 'Élément Jira introuvable. Vérifie l’URL ou le board.',
    en: 'Jira item not found. Check the URL or the board.',
    es: 'Elemento Jira no encontrado. Revisa la URL o el tablero.',
    de: 'Jira-Element nicht gefunden. Prüfe URL oder Board.',
    it: 'Elemento Jira non trovato. Controlla URL o bacheca.',
  );
  String get jiraRateLimit => t(
    fr: 'Jira a limité les appels. Réessaie dans un moment.',
    en: 'Jira is rate-limiting requests. Try again in a moment.',
    es: 'Jira ha limitado las llamadas. Reintenta en un momento.',
    de: 'Jira begrenzt die Aufrufe. Versuche es gleich noch einmal.',
    it: 'Jira ha limitato le chiamate. Riprova tra un momento.',
  );
  String get noteMissing => t(
    fr: 'Le fichier de la note est introuvable.',
    en: 'The note file cannot be found.',
    es: 'No se encuentra el archivo de la nota.',
    de: 'Die Notizdatei wurde nicht gefunden.',
    it: 'Il file della nota non si trova.',
  );
  String get titleRequired => t(
    fr: 'Le titre est obligatoire.',
    en: 'The title is required.',
    es: 'El título es obligatorio.',
    de: 'Der Titel ist erforderlich.',
    it: 'Il titolo è obbligatorio.',
  );
  String get commandRequired => t(
    fr: 'La commande ou le chemin est obligatoire.',
    en: 'The command or path is required.',
    es: 'El comando o la ruta es obligatorio.',
    de: 'Befehl oder Pfad ist erforderlich.',
    it: 'Il comando o il percorso è obbligatorio.',
  );
  String get stepRequired => t(
    fr: 'Ajoutez au moins une étape.',
    en: 'Add at least one step.',
    es: 'Añade al menos un paso.',
    de: 'Füge mindestens einen Schritt hinzu.',
    it: 'Aggiungi almeno un passaggio.',
  );
  String get stepNeedsButton => t(
    fr: 'Chaque étape doit viser un bouton.',
    en: 'Each step must target a button.',
    es: 'Cada paso debe apuntar a un botón.',
    de: 'Jeder Schritt braucht eine Schaltfläche.',
    it: 'Ogni passaggio deve puntare a un pulsante.',
  );
  String get noGithubRelease => t(
    fr: 'Aucune release GitHub publiée.',
    en: 'No GitHub release published.',
    es: 'No hay ninguna release de GitHub.',
    de: 'Kein GitHub-Release veröffentlicht.',
    it: 'Nessuna release GitHub pubblicata.',
  );
  String githubStatus(int code) => t(
    fr: 'GitHub a répondu $code.',
    en: 'GitHub responded $code.',
    es: 'GitHub respondió $code.',
    de: 'GitHub hat mit $code geantwortet.',
    it: 'GitHub ha risposto $code.',
  );
  String get updateWindowsOnly => t(
    fr: 'L’installation auto n’est disponible que sur Windows.',
    en: 'Automatic install is only available on Windows.',
    es: 'La instalación automática solo está en Windows.',
    de: 'Die automatische Installation gibt es nur unter Windows.',
    it: 'L’installazione automatica è solo su Windows.',
  );
  String get noWindowsZip => t(
    fr: 'Cette release n’a pas de zip Windows.',
    en: 'This release has no Windows zip.',
    es: 'Esta release no tiene zip de Windows.',
    de: 'Dieses Release hat kein Windows-Zip.',
    it: 'Questa release non ha uno zip Windows.',
  );
  String downloadFailed(int code) => t(
    fr: 'Téléchargement impossible ($code).',
    en: 'Download failed ($code).',
    es: 'Descarga imposible ($code).',
    de: 'Download fehlgeschlagen ($code).',
    it: 'Download impossibile ($code).',
  );
  String zipMissingExe(String name) => t(
    fr: 'Le zip ne contient pas $name.',
    en: 'The zip does not contain $name.',
    es: 'El zip no contiene $name.',
    de: 'Das Zip enthält $name nicht.',
    it: 'Lo zip non contiene $name.',
  );
  String get installFromExe => t(
    fr: 'Installez la mise à jour depuis routine.exe.',
    en: 'Install the update from routine.exe.',
    es: 'Instala la actualización desde routine.exe.',
    de: 'Installiere das Update über routine.exe.',
    it: 'Installa l’aggiornamento da routine.exe.',
  );
  String get explorerDesktopOnly => t(
    fr: 'L’explorateur n’est disponible que dans routine.exe.',
    en: 'Explorer is only available in routine.exe.',
    es: 'El explorador solo está en routine.exe.',
    de: 'Der Explorer gibt es nur in routine.exe.',
    it: 'Esplora file è disponibile solo in routine.exe.',
  );
  String cannotOpenLocation(String title) => t(
    fr: 'Impossible d’ouvrir l’emplacement de « $title ».',
    en: 'Cannot open the location of “$title”.',
    es: 'No se puede abrir la ubicación de « $title ».',
    de: 'Speicherort von „$title“ kann nicht geöffnet werden.',
    it: 'Impossibile aprire il percorso di « $title ».',
  );
  String get waiting => t(
    fr: 'En attente',
    en: 'Waiting',
    es: 'En espera',
    de: 'Wartet',
    it: 'In attesa',
  );
  String get logKicker => t(
    fr: 'JOURNAL',
    en: 'LOG',
    es: 'REGISTRO',
    de: 'PROTOKOLL',
    it: 'REGISTRO',
  );
  String get nativeInputUnavailable => t(
    fr: 'La saisie prédéfinie n’est pas disponible dans un terminal Windows natif.',
    en: 'Preset input is not available in a native Windows terminal.',
    es: 'La entrada predefinida no está disponible en un terminal nativo de Windows.',
    de: 'Vorgegebene Eingaben gibt es nicht im nativen Windows-Terminal.',
    it: 'L’input predefinito non è disponibile in un terminale Windows nativo.',
  );
  String argsFor(String title) => t(
    fr: 'Arguments — $title',
    en: 'Arguments — $title',
    es: 'Argumentos — $title',
    de: 'Argumente — $title',
    it: 'Argomenti — $title',
  );
  String get extraArgs => t(
    fr: 'Arguments supplémentaires',
    en: 'Extra arguments',
    es: 'Argumentos extra',
    de: 'Zusätzliche Argumente',
    it: 'Argomenti extra',
  );
  String choiceN(int n) => t(
    fr: 'Choix $n',
    en: 'Choice $n',
    es: 'Opción $n',
    de: 'Auswahl $n',
    it: 'Scelta $n',
  );
}

class SScope extends InheritedWidget {
  const SScope({super.key, required this.strings, required super.child});

  final S strings;

  @override
  bool updateShouldNotify(SScope oldWidget) =>
      oldWidget.strings.code != strings.code;
}
