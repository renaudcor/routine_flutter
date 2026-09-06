import '../models/action_sequence.dart';
import 'sequence_rules.dart';

class SequenceStore {
  SequenceStore();

  List<ActionSequence> _memory = [];

  static SequenceStore create() => SequenceStore();

  Future<List<ActionSequence>> read() async => _memory;

  Future<void> write(List<ActionSequence> sequences) async {
    _memory = sequences;
  }

  static ActionSequence sanitize(ActionSequence input, {String? existingId}) {
    return SequenceRules.sanitize(input, existingId: existingId);
  }
}
