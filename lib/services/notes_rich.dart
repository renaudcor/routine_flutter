import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';
import 'package:html/dom.dart' as html_dom;
import 'package:html/parser.dart' as html_parser;
import 'package:markdown/markdown.dart' as md;

import 'note_table.dart';

const _blankLineToken = '&nbsp;';
const _nbsp = '\u00A0';
const _tableMark = '%%NOTE_TABLE_';

Document documentFromMarkdown(String markdown) {
  if (markdown.trim().isEmpty) {
    return Document();
  }
  try {
    final tables = <Map<String, dynamic>>[];
    final html = _extractHtmlTables(
      _normalizeTaskListHtml(
        md.markdownToHtml(
          _markdownParagraphs(
            _preserveExtraBlankLines(
              markdown.replaceAll('\t', noteTabChar * noteTabSize),
            ),
          ),
          extensionSet: md.ExtensionSet.gitHubFlavored,
          encodeHtml: false,
        ),
      ),
      tables,
    );
    final delta = HtmlToDelta(
      shouldInsertANewLine: (name) =>
          name == 'p' || name == 'div' || name == 'br',
    ).convert(html);
    final json = _restoreTableEmbeds(_emptyNbspLines(delta.toJson()), tables);
    if (json.isEmpty) {
      return Document();
    }
    return Document.fromJson(json);
  } catch (_) {
    final fallback = Document();
    fallback.insert(0, markdown);
    return fallback;
  }
}

/// Markdown treats a single newline as a space. Quill stores one line per `\n`,
/// so adjacent plain lines become paragraphs (except inside fenced code).
String _markdownParagraphs(String markdown) {
  final lines = markdown.split('\n');
  final out = StringBuffer();
  var inFence = false;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final fence = line.trimLeft().startsWith('```');
    if (fence) inFence = !inFence;
    out.writeln(line);
    if (inFence || fence || line.trim().isEmpty || _isMarkdownBlockLine(line)) {
      continue;
    }
    final next = i + 1 < lines.length ? lines[i + 1] : '';
    if (next.trim().isNotEmpty &&
        !_isMarkdownBlockLine(next) &&
        !next.trimLeft().startsWith('```')) {
      out.writeln();
    }
  }
  return out.toString();
}

/// Markdown collapses 3+ newlines into a single paragraph break.
/// Extra empty lines become `&nbsp;` paragraphs so they survive the round-trip.
String _preserveExtraBlankLines(String markdown) {
  final lines = markdown.split('\n');
  final out = StringBuffer();
  var inFence = false;
  var blankRun = 0;

  void flushBlanks() {
    if (blankRun <= 0) return;
    out.writeln();
    for (var i = 1; i < blankRun; i++) {
      out.writeln(_blankLineToken);
      out.writeln();
    }
    blankRun = 0;
  }

  for (final line in lines) {
    final fence = line.trimLeft().startsWith('```');
    if (fence) inFence = !inFence;
    if (!inFence && !fence && line.trim().isEmpty && !_isBlankLineToken(line)) {
      blankRun++;
      continue;
    }
    flushBlanks();
    out.writeln(line);
  }
  flushBlanks();
  return out.toString();
}

bool _isBlankLineToken(String line) {
  final trimmed = line.trim();
  return trimmed == _blankLineToken || trimmed == _nbsp;
}

List<dynamic> _emptyNbspLines(List<dynamic> ops) {
  return [
    for (final op in ops)
      if (op is Map && op['insert'] is String)
        {
          ...Map<String, dynamic>.from(op),
          'insert': _nbspOnlyToEmpty(op['insert'] as String),
        }
      else
        op,
  ];
}

String _nbspOnlyToEmpty(String insert) {
  return insert
      .split('\n')
      .map((part) {
        final withoutNbsp = part.replaceAll(_nbsp, '').replaceAll('&nbsp;', '');
        if (withoutNbsp.trim().isNotEmpty) return part;
        final nbspCount =
            _nbsp.allMatches(part).length + '&nbsp;'.allMatches(part).length;
        if (nbspCount > 1) return part;
        return '';
      })
      .join('\n');
}

String _extractHtmlTables(String html, List<Map<String, dynamic>> tables) {
  final document = html_parser.parse(html);
  for (final table in document.querySelectorAll('table')) {
    final parsed = NoteTableData.fromHtmlTable(table);
    if (parsed == null) {
      table.remove();
      continue;
    }
    final marker = '$_tableMark${tables.length}%%';
    tables.add(parsed.toEmbed());
    final placeholder = html_dom.Element.tag('p')..text = marker;
    table.replaceWith(placeholder);
  }
  return document.body?.innerHtml ?? html;
}

List<dynamic> _restoreTableEmbeds(
  List<dynamic> ops,
  List<Map<String, dynamic>> tables,
) {
  if (tables.isEmpty) return ops;
  final out = <dynamic>[];
  final marker = RegExp('$_tableMark(\\d+)%%');
  for (final op in ops) {
    if (op is! Map || op['insert'] is! String) {
      out.add(op);
      continue;
    }
    final insert = op['insert'] as String;
    if (!insert.contains(_tableMark)) {
      out.add(op);
      continue;
    }
    var start = 0;
    for (final match in marker.allMatches(insert)) {
      final before = insert.substring(start, match.start);
      if (before.isNotEmpty) {
        out.add({'insert': before});
      }
      final index = int.tryParse(match.group(1) ?? '');
      if (index != null && index >= 0 && index < tables.length) {
        out.add({
          'insert': {'table': tables[index]},
        });
        out.add({'insert': '\n'});
      }
      start = match.end;
    }
    final after = insert.substring(start);
    if (after.isNotEmpty) {
      out.add({...Map<String, dynamic>.from(op), 'insert': after});
    }
  }
  return out;
}

bool _isMarkdownBlockLine(String line) {
  final text = line.trimLeft();
  if (text.startsWith('#')) return true;
  if (text.startsWith('>')) return true;
  if (text.startsWith('|')) return true;
  if (text.startsWith('- ') || text.startsWith('* ') || text.startsWith('+ ')) {
    return true;
  }
  if (RegExp(r'^\d+\. ').hasMatch(text)) return true;
  return false;
}

String _normalizeTaskListHtml(String html) {
  final document = html_parser.parse(html);
  for (final li in document.querySelectorAll('li')) {
    final input = li.querySelector('input[type="checkbox"]');
    if (input == null) continue;
    final checked = input.attributes.containsKey('checked');
    li.attributes['data-checked'] = checked ? 'true' : 'false';
    input.remove();
  }
  return document.body?.innerHtml ?? html;
}

String markdownFromDocument(Document document) {
  return deltaJsonToMarkdown(document.toDelta().toJson());
}

String deltaJsonToMarkdown(List<dynamic> ops) {
  final out = StringBuffer();
  var line = StringBuffer();
  var orderedIndex = 1;
  var inCodeBlock = false;

  void flushLine(Map<String, dynamic> blockAttrs) {
    final text = line.toString();
    line = StringBuffer();
    final header = blockAttrs['header'];
    final list = blockAttrs['list'];
    final quote = blockAttrs['blockquote'] == true;
    final codeBlock = blockAttrs['code-block'] == true;

    if (codeBlock) {
      if (!inCodeBlock) {
        if (out.isNotEmpty && !out.toString().endsWith('\n')) {
          out.writeln();
        }
        out.writeln('```');
        inCodeBlock = true;
      }
      out.writeln(text);
      orderedIndex = 1;
      return;
    }
    if (inCodeBlock) {
      out.writeln('```');
      inCodeBlock = false;
    }

    if (header is int) {
      out.writeln('${'#' * header.clamp(1, 6)} $text');
      orderedIndex = 1;
      return;
    }
    if (list == 'bullet') {
      out.writeln('- $text');
      orderedIndex = 1;
      return;
    }
    if (list == 'ordered') {
      out.writeln('$orderedIndex. $text');
      orderedIndex += 1;
      return;
    }
    if (list == 'checked') {
      out.writeln('- [x] $text');
      orderedIndex = 1;
      return;
    }
    if (list == 'unchecked') {
      out.writeln('- [ ] $text');
      orderedIndex = 1;
      return;
    }
    if (quote) {
      out.writeln('> $text');
      orderedIndex = 1;
      return;
    }
    if (text.isEmpty) {
      out.writeln(_blankLineToken);
      out.writeln();
    } else {
      out.writeln(text);
      out.writeln();
    }
    orderedIndex = 1;
  }

  for (final raw in ops) {
    if (raw is! Map) continue;
    final insert = raw['insert'];
    final attrs = <String, dynamic>{};
    final rawAttrs = raw['attributes'];
    if (rawAttrs is Map) {
      rawAttrs.forEach((key, value) => attrs['$key'] = value);
    }
    if (insert is Map) {
      final table = NoteTableData.fromEmbed(insert['table']);
      if (table != null) {
        if (line.isNotEmpty) flushLine(const {});
        if (inCodeBlock) {
          out.writeln('```');
          inCodeBlock = false;
        }
        if (out.isNotEmpty && !out.toString().endsWith('\n')) {
          out.writeln();
        }
        out.write(table.toMarkdown());
        if (!out.toString().endsWith('\n')) out.writeln();
        out.writeln();
        orderedIndex = 1;
      }
      continue;
    }
    if (insert is! String) continue;
    final parts = insert.split('\n');
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isNotEmpty) {
        line.write(_wrapInline(parts[i], attrs));
      }
      if (i < parts.length - 1) {
        flushLine(attrs);
      }
    }
  }

  if (line.isNotEmpty) {
    flushLine(const {});
  }
  if (inCodeBlock) {
    out.writeln('```');
  }

  var markdown = out.toString();
  while (markdown.endsWith('\n\n')) {
    markdown = markdown.substring(0, markdown.length - 1);
  }
  return markdown;
}

String _wrapInline(String text, Map<String, dynamic> attrs) {
  var wrapped = text;
  if (attrs['code'] == true) {
    wrapped = '`$wrapped`';
  } else {
    if (attrs['bold'] == true) {
      wrapped = '**$wrapped**';
    }
    if (attrs['italic'] == true) {
      wrapped = '*$wrapped*';
    }
    if (attrs['strike'] == true) {
      wrapped = '~~$wrapped~~';
    }
    if (attrs['underline'] == true) {
      wrapped = '<u>$wrapped</u>';
    }
  }
  final size = _sizeCss(attrs['size']);
  if (size != null) {
    wrapped = '<span style="font-size:$size">$wrapped</span>';
  }
  final link = attrs['link'];
  if (link is String && link.isNotEmpty) {
    wrapped = '[$wrapped]($link)';
  }
  return wrapped;
}

String? _sizeCss(dynamic size) {
  if (size == null || size == 0 || size == '0' || size == '16') {
    return null;
  }
  switch ('$size') {
    case 'small':
      return '10px';
    case 'large':
      return '18px';
    case 'huge':
      return '22px';
    default:
      final numeric = '$size'.replaceAll('px', '');
      return '${numeric}px';
  }
}

bool isNoteTableLeaf(Leaf? leaf) {
  return leaf is Embed && leaf.value.type == 'table';
}

Embed? noteTableLeafAt(Document document, int offset) {
  if (offset < 0) return null;
  final leaf = document.querySegmentLeafNode(offset).leaf;
  return isNoteTableLeaf(leaf) ? leaf as Embed : null;
}
