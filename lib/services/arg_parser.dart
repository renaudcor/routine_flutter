class ArgParser {
  static final _token = RegExp(r'''"([^"]*)"|'([^']*)'|(\S+)''');

  static List<String> parse(String? value) {
    if (value == null || value.trim().isEmpty) return [];
    return _token.allMatches(value).map((match) {
      if (match.group(1) != null) return match.group(1)!;
      if (match.group(2) != null) return match.group(2)!;
      return match.group(3)!;
    }).toList();
  }

  static String quoteIfNeeded(String value) {
    if (value.isEmpty) return value;
    return RegExp(r'[\s&<>|^()]').hasMatch(value)
        ? '"${value.replaceAll('"', r'\"')}"'
        : value;
  }
}

class SpawnSpec {
  const SpawnSpec({
    required this.fileName,
    required this.arguments,
    this.workingDirectory,
    this.openAssociated = false,
  });

  final String fileName;
  final List<String> arguments;
  final String? workingDirectory;

  /// Ouvre via l’association Windows (`start`), pas comme une commande cmd.
  final bool openAssociated;
}
