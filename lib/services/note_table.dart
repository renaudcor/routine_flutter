import 'package:html/dom.dart' as html_dom;

import '../l10n/app_strings.dart';

const noteTabSize = 4;
const noteTabChar = '\u00A0';

String noteTabSnippet(String linePrefix) {
  var col = 0;
  for (final unit in linePrefix.runes) {
    if (unit == 9) {
      col += noteTabSize - (col % noteTabSize);
    } else {
      col += 1;
    }
  }
  return noteTabChar * (noteTabSize - (col % noteTabSize));
}

class NoteTableData {
  const NoteTableData({required this.headers, required this.rows, String? id})
    : id = id ?? '';

  final String id;
  final List<String> headers;
  final List<List<String>> rows;

  static int _nextId = 0;
  static String newId() =>
      't-${++_nextId}-${DateTime.now().microsecondsSinceEpoch}';

  int get columnCount {
    var count = headers.length;
    for (final row in rows) {
      if (row.length > count) count = row.length;
    }
    return count == 0 ? 1 : count;
  }

  List<String> padded(List<String> cells) {
    final width = columnCount;
    if (cells.length >= width) return cells.take(width).toList();
    return [...cells, ...List.filled(width - cells.length, '')];
  }

  Map<String, dynamic> toEmbed() {
    final width = columnCount;
    return {
      if (id.isNotEmpty) 'id': id,
      'headers': {
        for (var i = 0; i < width; i++)
          '$i': i < headers.length ? headers[i] : '',
      },
      'rows': {for (var r = 0; r < rows.length; r++) '$r': padded(rows[r])},
    };
  }

  String toMarkdown() {
    final width = columnCount;
    String cell(String value) =>
        value.replaceAll('|', '\\|').replaceAll('\n', ' ').trim();
    final head = padded(headers);
    final buffer = StringBuffer()
      ..writeln(
        '| ${[for (var i = 0; i < width; i++) cell(head[i])].join(' | ')} |',
      )
      ..writeln('| ${List.filled(width, '---').join(' | ')} |');
    for (final row in rows) {
      final cells = padded(row);
      buffer.writeln(
        '| ${[for (var i = 0; i < width; i++) cell(cells[i])].join(' | ')} |',
      );
    }
    return buffer.toString();
  }

  static NoteTableData empty({int columns = 3, int rows = 2}) {
    final cols = columns.clamp(1, 12);
    final count = rows.clamp(1, 30);
    return NoteTableData(
      id: newId(),
      headers: [for (var i = 0; i < cols; i++) S.active.columnName(i + 1)],
      rows: [for (var i = 0; i < count; i++) List.filled(cols, '')],
    );
  }

  static NoteTableData? fromEmbed(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final id = '${map['id'] ?? ''}';
    final headerMap = map['headers'];
    final rowMap = map['rows'];
    final headers = <String>[];
    if (headerMap is Map) {
      final keys =
          headerMap.keys
              .map((k) => int.tryParse('$k') ?? -1)
              .where((k) => k >= 0)
              .toList()
            ..sort();
      for (final key in keys) {
        headers.add('${headerMap['$key'] ?? ''}');
      }
    }
    final rows = <List<String>>[];
    if (rowMap is Map) {
      final keys =
          rowMap.keys
              .map((k) => int.tryParse('$k') ?? -1)
              .where((k) => k >= 0)
              .toList()
            ..sort();
      for (final key in keys) {
        final value = rowMap['$key'];
        if (value is List) {
          rows.add([for (final cell in value) '$cell']);
        } else if (value is String) {
          rows.add([value]);
        }
      }
    } else if (rowMap is List) {
      for (final value in rowMap) {
        if (value is List) {
          rows.add([for (final cell in value) '$cell']);
        }
      }
    }
    if (headers.isEmpty && rows.isEmpty) return null;
    if (headers.isEmpty && rows.isNotEmpty) {
      return NoteTableData(
        id: id.isEmpty ? newId() : id,
        headers: List.filled(rows.first.length, ''),
        rows: rows,
      );
    }
    return NoteTableData(
      id: id.isEmpty ? newId() : id,
      headers: headers,
      rows: rows,
    );
  }

  static NoteTableData? fromHtmlTable(html_dom.Element table) {
    final rows = <List<String>>[];
    var headerCount = 0;
    for (final tr in table.querySelectorAll('tr')) {
      final headerCells = tr.querySelectorAll('th');
      final dataCells = tr.querySelectorAll('td');
      final cells = [
        ...headerCells.map((cell) => cell.text.trim()),
        ...dataCells.map((cell) => cell.text.trim()),
      ];
      if (cells.isEmpty) continue;
      if (headerCells.isNotEmpty && dataCells.isEmpty) headerCount++;
      rows.add(cells);
    }
    if (rows.isEmpty) return null;
    if (headerCount > 0) {
      return NoteTableData(
        id: newId(),
        headers: rows.first,
        rows: rows.skip(1).toList(),
      );
    }
    return NoteTableData(
      id: newId(),
      headers: List.filled(rows.first.length, ''),
      rows: rows,
    );
  }

  NoteTableData copyWith({
    List<String>? headers,
    List<List<String>>? rows,
    String? id,
  }) {
    return NoteTableData(
      id: id ?? this.id,
      headers: headers ?? this.headers,
      rows: rows ?? this.rows,
    );
  }
}
