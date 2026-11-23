class AppSettings {
  const AppSettings({
    this.lavaLamp = true,
    this.lavaColor = '#c4d35a',
    this.notesFolder = '',
  });

  final bool lavaLamp;
  final String lavaColor;

  /// Dossier des fichiers de notes. Vide = dossier par défaut de l’app.
  final String notesFolder;

  AppSettings copyWith({
    bool? lavaLamp,
    String? lavaColor,
    String? notesFolder,
  }) {
    return AppSettings(
      lavaLamp: lavaLamp ?? this.lavaLamp,
      lavaColor: lavaColor ?? this.lavaColor,
      notesFolder: notesFolder ?? this.notesFolder,
    );
  }

  Map<String, dynamic> toJson() => {
        'lavaLamp': lavaLamp,
        'lavaColor': lavaColor,
        'notesFolder': notesFolder,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      lavaLamp: json['lavaLamp'] as bool? ?? true,
      lavaColor: (json['lavaColor'] as String? ?? '#c4d35a').trim(),
      notesFolder: (json['notesFolder'] as String? ?? '').trim(),
    );
  }
}
