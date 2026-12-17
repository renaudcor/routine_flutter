import 'package:uuid/uuid.dart';

import '../l10n/app_strings.dart';
import '../models/action_sequence.dart';

class SequenceRules {
  static const _uuid = Uuid();

  static ActionSequence sanitize(ActionSequence input, {String? existingId}) {
    final title = input.title.trim();
    if (title.isEmpty) {
      throw StateError(S.active.titleRequired);
    }
    if (input.steps.isEmpty) {
      throw StateError(S.active.stepRequired);
    }
    for (final step in input.steps) {
      if (step.buttonId.trim().isEmpty) {
        throw StateError(S.active.stepNeedsButton);
      }
    }
    const allowed = {'always', 'success', 'failure', 'exitCode'};
    final color = input.color.trim().isEmpty ? '#7eb8da' : input.color.trim();
    return ActionSequence(
      id: existingId ?? _uuid.v4(),
      title: title,
      description: input.description.trim(),
      color: color,
      confirm: input.confirm,
      steps: [
        for (var i = 0; i < input.steps.length; i++)
          SequenceStep(
            id: input.steps[i].id.trim().isEmpty
                ? _uuid.v4()
                : input.steps[i].id,
            buttonId: input.steps[i].buttonId,
            when: i == 0
                ? 'always'
                : (allowed.contains(input.steps[i].when)
                      ? input.steps[i].when
                      : 'always'),
            exitCode: input.steps[i].exitCode,
          ),
      ],
    );
  }
}
