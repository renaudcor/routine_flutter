import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/action_sequence.dart';

void main() {
  test('succès uniquement si code 0', () {
    const step = SequenceStep(id: '1', buttonId: 'a', when: 'success');
    expect(step.matches(0), isTrue);
    expect(step.matches(1), isFalse);
  });

  test('échec si code différent de 0', () {
    const step = SequenceStep(id: '1', buttonId: 'a', when: 'failure');
    expect(step.matches(0), isFalse);
    expect(step.matches(2), isTrue);
  });

  test('code de sortie exact', () {
    const step = SequenceStep(
      id: '1',
      buttonId: 'a',
      when: 'exitCode',
      exitCode: 3,
    );
    expect(step.matches(3), isTrue);
    expect(step.matches(0), isFalse);
  });
}
