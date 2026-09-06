class LauncherButton {
  const LauncherButton({
    required this.id,
    required this.title,
    this.description = '',
    this.color = '#c4d35a',
    required this.command,
    this.args = '',
    this.cwd = '',
    this.mode = 'auto',
    this.confirm = false,
    this.askArgs = false,
  });

  final String id;
  final String title;
  final String description;
  final String color;
  final String command;
  final String args;
  final String cwd;
  final String mode;
  final bool confirm;
  final bool askArgs;

  LauncherButton copyWith({
    String? id,
    String? title,
    String? description,
    String? color,
    String? command,
    String? args,
    String? cwd,
    String? mode,
    bool? confirm,
    bool? askArgs,
  }) {
    return LauncherButton(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      color: color ?? this.color,
      command: command ?? this.command,
      args: args ?? this.args,
      cwd: cwd ?? this.cwd,
      mode: mode ?? this.mode,
      confirm: confirm ?? this.confirm,
      askArgs: askArgs ?? this.askArgs,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'color': color,
        'command': command,
        'args': args,
        'cwd': cwd,
        'mode': mode,
        'confirm': confirm,
        'askArgs': askArgs,
      };

  factory LauncherButton.fromJson(Map<String, dynamic> json) {
    return LauncherButton(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      color: json['color'] as String? ?? '#c4d35a',
      command: json['command'] as String? ?? '',
      args: json['args'] as String? ?? '',
      cwd: json['cwd'] as String? ?? '',
      mode: json['mode'] as String? ?? 'auto',
      confirm: json['confirm'] as bool? ?? false,
      askArgs: json['askArgs'] as bool? ?? false,
    );
  }
}
