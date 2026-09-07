class ButtonSection {
  const ButtonSection({
    required this.id,
    required this.title,
    this.collapsed = false,
  });

  static const generalId = 'general';

  final String id;
  final String title;
  final bool collapsed;

  static const general = ButtonSection(id: generalId, title: 'Général');

  ButtonSection copyWith({String? id, String? title, bool? collapsed}) {
    return ButtonSection(
      id: id ?? this.id,
      title: title ?? this.title,
      collapsed: collapsed ?? this.collapsed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'collapsed': collapsed,
      };

  factory ButtonSection.fromJson(Map<String, dynamic> json) {
    return ButtonSection(
      id: json['id'] as String? ?? ButtonSection.generalId,
      title: json['title'] as String? ?? 'Général',
      collapsed: json['collapsed'] as bool? ?? false,
    );
  }
}
