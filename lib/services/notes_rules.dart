class NoteEdit {
  const NoteEdit({
    required this.text,
    required this.start,
    required this.end,
  });

  final String text;
  final int start;
  final int end;

  NoteEdit get normalized {
    var a = start;
    var b = end;
    if (a < 0) a = 0;
    if (b < 0) b = 0;
    if (a > text.length) a = text.length;
    if (b > text.length) b = text.length;
    if (a > b) {
      final t = a;
      a = b;
      b = t;
    }
    return NoteEdit(text: text, start: a, end: b);
  }

  String get selected => normalized.text.substring(normalized.start, normalized.end);
}

class NotesRules {
  static const extension = '.md';
  static final _journalFile = RegExp(
    r'^journal-(\d{4}-\d{2}-\d{2})\.md$',
    caseSensitive: false,
  );
  static const _weekdays = [
    'lundi',
    'mardi',
    'mercredi',
    'jeudi',
    'vendredi',
    'samedi',
    'dimanche',
  ];
  static const _months = [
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
  ];

  static bool isJournalFile(String fileName) => _journalFile.hasMatch(fileName);

  static String journalFileName(DateTime date) {
    return 'journal-${_ymd(date)}$extension';
  }

  static DateTime? journalDateOf(String fileName) {
    final match = _journalFile.firstMatch(fileName);
    if (match == null) return null;
    final parts = match.group(1)!.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static String journalTitle(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return 'Journal · $weekday ${date.day} $month ${date.year}';
  }

  static bool journalHasBody(String content) {
    var body = content.trim();
    if (body.startsWith('# ')) {
      final newline = body.indexOf('\n');
      body = newline < 0 ? '' : body.substring(newline).trim();
    }
    return body.isNotEmpty;
  }

  static String _ymd(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String fileStem(String title) {
    var s = title.trim();
    s = s.replaceAll(RegExp(r'[<>:"/\\|?*]'), ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s == '.' || s == '..') s = 'note';
    if (s.isEmpty) s = 'note';
    if (s.length > 80) s = s.substring(0, 80).trim();
    return s;
  }

  static String fileNameFor(String title) => '${fileStem(title)}$extension';

  static String uniqueFileName(String preferred, Iterable<String> existing) {
    final taken = {
      for (final name in existing) name.toLowerCase(),
    };
    final stem = preferred.toLowerCase().endsWith(extension)
        ? preferred.substring(0, preferred.length - extension.length)
        : preferred;
    var candidate = '$stem$extension';
    var i = 2;
    while (taken.contains(candidate.toLowerCase())) {
      candidate = '$stem-$i$extension';
      i++;
    }
    return candidate;
  }

  static String seedContent(String title) => '# ${title.trim()}\n\n';

  static String replaceTitleHeading(String content, String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return content;
    final lines = content.split('\n');
    final index = lines.indexWhere((line) => line.trimLeft().startsWith('# '));
    if (index >= 0) {
      lines[index] = '# $trimmed';
      return lines.join('\n');
    }
    if (content.trim().isEmpty) return seedContent(trimmed);
    return '# $trimmed\n\n$content';
  }

  static String titleFromContent(String content, {required String fallback}) {
    for (final raw in content.split('\n')) {
      final line = raw.trim();
      if (line.startsWith('# ')) {
        final title = line.substring(2).trim();
        if (title.isNotEmpty) return title;
      }
    }
    final stem = fallback.endsWith(extension)
        ? fallback.substring(0, fallback.length - extension.length)
        : fallback;
    return stem;
  }

  static NoteEdit toggleWrap(NoteEdit edit, String left, String right) {
    final n = edit.normalized;
    final text = n.text;
    final start = n.start;
    final end = n.end;

    if (start == end) {
      final inserted = '$left$right';
      final next = text.replaceRange(start, start, inserted);
      final cursor = start + left.length;
      return NoteEdit(text: next, start: cursor, end: cursor);
    }

    final selected = text.substring(start, end);
    if (selected.startsWith(left) &&
        selected.endsWith(right) &&
        selected.length >= left.length + right.length) {
      final inner = selected.substring(left.length, selected.length - right.length);
      final next = text.replaceRange(start, end, inner);
      return NoteEdit(text: next, start: start, end: start + inner.length);
    }

    if (start >= left.length && end + right.length <= text.length) {
      final aroundLeft = text.substring(start - left.length, start);
      final aroundRight = text.substring(end, end + right.length);
      if (aroundLeft == left && aroundRight == right) {
        final next = text.replaceRange(start - left.length, end + right.length, selected);
        final from = start - left.length;
        return NoteEdit(text: next, start: from, end: from + selected.length);
      }
    }

    final wrapped = '$left$selected$right';
    final next = text.replaceRange(start, end, wrapped);
    return NoteEdit(
      text: next,
      start: start + left.length,
      end: start + left.length + selected.length,
    );
  }

  static NoteEdit applyHeading(NoteEdit edit, int level) {
    final prefix = '${'#' * level.clamp(1, 6)} ';
    return _mapSelectedLines(
      edit,
      (line) {
        final body = line.replaceFirst(RegExp(r'^#{1,6} '), '');
        return '$prefix$body';
      },
      allMatch: (line) => line.startsWith(prefix),
      whenAllMatch: (line) => line.replaceFirst(RegExp(r'^#{1,6} '), ''),
    );
  }

  static NoteEdit toggleBulletList(NoteEdit edit) {
    return _mapSelectedLines(
      edit,
      (line) {
        if (line.startsWith('- ')) return line.substring(2);
        final numbered = RegExp(r'^\d+\. ');
        if (numbered.hasMatch(line)) return line.replaceFirst(numbered, '- ');
        return '- $line';
      },
      allMatch: (line) => line.startsWith('- '),
    );
  }

  static NoteEdit toggleNumberedList(NoteEdit edit) {
    var index = 1;
    return _mapSelectedLines(
      edit,
      (line) {
        final stripped = line.replaceFirst(RegExp(r'^\d+\. '), '');
        final body = stripped.startsWith('- ') ? stripped.substring(2) : stripped;
        return '${index++}. $body';
      },
      allMatch: (line) => RegExp(r'^\d+\. ').hasMatch(line),
      whenAllMatch: (line) => line.replaceFirst(RegExp(r'^\d+\. '), ''),
    );
  }

  static NoteEdit toggleQuote(NoteEdit edit) {
    return _mapSelectedLines(
      edit,
      (line) {
        if (line.startsWith('> ')) return line.substring(2);
        return '> $line';
      },
      allMatch: (line) => line.startsWith('> '),
    );
  }

  static ({int start, int end}) _lineBounds(NoteEdit n) {
    final text = n.text;
    var lineStart = n.start == 0 ? 0 : text.lastIndexOf('\n', n.start - 1) + 1;
    var lineEnd = text.indexOf('\n', n.end);
    if (n.end > n.start && n.end > 0 && text[n.end - 1] == '\n') {
      lineEnd = n.end - 1;
    }
    if (lineEnd < 0) lineEnd = text.length;
    if (lineStart > lineEnd) lineStart = lineEnd;
    return (start: lineStart, end: lineEnd);
  }

  static NoteEdit _mapSelectedLines(
    NoteEdit edit,
    String Function(String line) transform, {
    required bool Function(String line) allMatch,
    String Function(String line)? whenAllMatch,
  }) {
    final n = edit.normalized;
    final bounds = _lineBounds(n);
    final block = n.text.substring(bounds.start, bounds.end);
    final lines = block.split('\n');
    final matched = lines.isNotEmpty && lines.every(allMatch);
    final nextLines = matched
        ? lines.map(whenAllMatch ?? transform).toList()
        : lines.map(transform).toList();
    final nextBlock = nextLines.join('\n');
    final next = n.text.replaceRange(bounds.start, bounds.end, nextBlock);
    return NoteEdit(
      text: next,
      start: bounds.start,
      end: bounds.start + nextBlock.length,
    );
  }
}
