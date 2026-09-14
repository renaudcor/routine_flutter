class AppSettings {
  const AppSettings({
    this.lavaLamp = true,
    this.lavaColor = '#c4d35a',
  });

  final bool lavaLamp;
  final String lavaColor;

  AppSettings copyWith({
    bool? lavaLamp,
    String? lavaColor,
  }) {
    return AppSettings(
      lavaLamp: lavaLamp ?? this.lavaLamp,
      lavaColor: lavaColor ?? this.lavaColor,
    );
  }

  Map<String, dynamic> toJson() => {
        'lavaLamp': lavaLamp,
        'lavaColor': lavaColor,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      lavaLamp: json['lavaLamp'] as bool? ?? true,
      lavaColor: (json['lavaColor'] as String? ?? '#c4d35a').trim(),
    );
  }
}
