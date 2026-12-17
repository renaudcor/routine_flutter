class RevealPath {
  static String unquote(String raw) {
    var s = raw.trim();
    if (s.length >= 2 &&
        ((s.startsWith('"') && s.endsWith('"')) ||
            (s.startsWith("'") && s.endsWith("'")))) {
      s = s.substring(1, s.length - 1).trim();
    }
    return s;
  }

  static bool looksLikePath(String value) {
    final s = unquote(value);
    if (s.isEmpty) return false;
    if (s.contains('/') || s.contains('\\')) return true;
    if (RegExp(r'^[a-zA-Z]:').hasMatch(s)) return true;
    return s.endsWith('.lnk') ||
        s.endsWith('.exe') ||
        s.endsWith('.bat') ||
        s.endsWith('.cmd');
  }
}
