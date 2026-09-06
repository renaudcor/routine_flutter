import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/action_sequence.dart';
import 'sequence_rules.dart';

class SequenceStore {
  SequenceStore(this.file);

  final File file;

  static SequenceStore create() => SequenceStore(defaultFile());

  static File defaultFile() {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    return File(p.join(exeDir, 'data', 'sequences.json'));
  }

  Future<void> ensureSeeded() async {
    if (await file.exists()) return;
    await file.parent.create(recursive: true);
    await file.writeAsString('[]');
  }

  Future<List<ActionSequence>> read() async {
    await ensureSeeded();
    final json = jsonDecode(await file.readAsString());
    if (json is! List) return [];
    return json
        .whereType<Map>()
        .map((e) => ActionSequence.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> write(List<ActionSequence> sequences) async {
    await file.parent.create(recursive: true);
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(
      encoder.convert(sequences.map((s) => s.toJson()).toList()),
    );
  }

  static ActionSequence sanitize(ActionSequence input, {String? existingId}) {
    return SequenceRules.sanitize(input, existingId: existingId);
  }
}
