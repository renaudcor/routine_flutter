class ArgChoice {
  const ArgChoice({this.label = '', this.value = ''});

  final String label;
  final String value;

  String get display {
    final name = label.trim();
    return name.isEmpty ? value : name;
  }

  ArgChoice copyWith({String? label, String? value}) {
    return ArgChoice(label: label ?? this.label, value: value ?? this.value);
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
      };

  factory ArgChoice.fromJson(Map<String, dynamic> json) {
    return ArgChoice(
      label: json['label'] as String? ?? '',
      value: json['value'] as String? ?? '',
    );
  }
}

class ArgSlot {
  const ArgSlot({
    required this.id,
    this.label = '',
    this.choices = const [],
    this.allowCustom = false,
    this.defaultIndex = 0,
  });

  final String id;
  final String label;
  final List<ArgChoice> choices;
  final bool allowCustom;
  final int defaultIndex;

  String get defaultValue {
    if (choices.isEmpty) return '';
    final index = defaultIndex.clamp(0, choices.length - 1);
    return choices[index].value;
  }

  ArgSlot copyWith({
    String? id,
    String? label,
    List<ArgChoice>? choices,
    bool? allowCustom,
    int? defaultIndex,
  }) {
    return ArgSlot(
      id: id ?? this.id,
      label: label ?? this.label,
      choices: choices ?? this.choices,
      allowCustom: allowCustom ?? this.allowCustom,
      defaultIndex: defaultIndex ?? this.defaultIndex,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'choices': [for (final choice in choices) choice.toJson()],
        'allowCustom': allowCustom,
        'defaultIndex': defaultIndex,
      };

  factory ArgSlot.fromJson(Map<String, dynamic> json) {
    final rawChoices = json['choices'];
    return ArgSlot(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      choices: rawChoices is List
          ? [
              for (final item in rawChoices)
                if (item is Map)
                  ArgChoice.fromJson(Map<String, dynamic>.from(item)),
            ]
          : const [],
      allowCustom: json['allowCustom'] as bool? ?? false,
      defaultIndex: json['defaultIndex'] as int? ?? 0,
    );
  }
}

class StdinPreset {
  const StdinPreset({this.label = '', this.value = ''});

  final String label;
  final String value;

  String get display {
    final name = label.trim();
    return name.isEmpty ? value : name;
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
      };

  factory StdinPreset.fromJson(Map<String, dynamic> json) {
    return StdinPreset(
      label: json['label'] as String? ?? '',
      value: json['value'] as String? ?? '',
    );
  }
}
