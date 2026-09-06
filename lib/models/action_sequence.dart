class SequenceStep {
  const SequenceStep({
    required this.id,
    required this.buttonId,
    this.when = 'always',
    this.exitCode,
  });

  final String id;
  final String buttonId;
  /// always | success | failure | exitCode
  final String when;
  final int? exitCode;

  bool matches(int? previousExitCode) {
    switch (when) {
      case 'success':
        return previousExitCode == 0;
      case 'failure':
        return previousExitCode != null && previousExitCode != 0;
      case 'exitCode':
        return previousExitCode != null && previousExitCode == (exitCode ?? 0);
      default:
        return true;
    }
  }

  String get whenLabel {
    return switch (when) {
      'success' => 'si succès',
      'failure' => 'si échec',
      'exitCode' => 'si code ${exitCode ?? 0}',
      _ => 'toujours',
    };
  }

  SequenceStep copyWith({
    String? id,
    String? buttonId,
    String? when,
    int? exitCode,
  }) {
    return SequenceStep(
      id: id ?? this.id,
      buttonId: buttonId ?? this.buttonId,
      when: when ?? this.when,
      exitCode: exitCode ?? this.exitCode,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'buttonId': buttonId,
        'when': when,
        if (exitCode != null) 'exitCode': exitCode,
      };

  factory SequenceStep.fromJson(Map<String, dynamic> json) {
    return SequenceStep(
      id: json['id'] as String? ?? '',
      buttonId: json['buttonId'] as String? ?? '',
      when: json['when'] as String? ?? 'always',
      exitCode: json['exitCode'] as int?,
    );
  }
}

class ActionSequence {
  const ActionSequence({
    required this.id,
    required this.title,
    this.description = '',
    this.color = '#7eb8da',
    this.confirm = false,
    this.steps = const [],
  });

  final String id;
  final String title;
  final String description;
  final String color;
  final bool confirm;
  final List<SequenceStep> steps;

  ActionSequence copyWith({
    String? id,
    String? title,
    String? description,
    String? color,
    bool? confirm,
    List<SequenceStep>? steps,
  }) {
    return ActionSequence(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      color: color ?? this.color,
      confirm: confirm ?? this.confirm,
      steps: steps ?? this.steps,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'color': color,
        'confirm': confirm,
        'steps': steps.map((s) => s.toJson()).toList(),
      };

  factory ActionSequence.fromJson(Map<String, dynamic> json) {
    final rawSteps = json['steps'];
    return ActionSequence(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      color: json['color'] as String? ?? '#7eb8da',
      confirm: json['confirm'] as bool? ?? false,
      steps: rawSteps is List
          ? rawSteps
              .whereType<Map>()
              .map((e) => SequenceStep.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}
