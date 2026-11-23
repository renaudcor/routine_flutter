import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';
import 'package:markdown/markdown.dart' as md;

Document documentFromMarkdown(String markdown) {
  if (markdown.trim().isEmpty) {
    return Document();
  }
  try {
    final html = md.markdownToHtml(
      markdown,
      extensionSet: md.ExtensionSet.gitHubFlavored,
      encodeHtml: false,
    );
    final delta = HtmlToDelta().convert(html);
    final json = delta.toJson();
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
    out.writeln(text);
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
