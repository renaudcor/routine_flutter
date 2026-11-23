import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/launcher_button.dart';
import 'package:routine/services/arg_slots.dart';
import 'package:routine/services/button_rules.dart';

void main() {
  test('joinValues ignore les vides et quote les espaces', () {
    expect(
      ArgSlots.joinValues(['-France', '  ', 'skipRun', 'un dossier']),
      '-France skipRun "un dossier"',
    );
  });

  test('defaultExtra prend la valeur par défaut de chaque créneau', () {
    const button = LauncherButton(
      id: '1',
      title: 'Script',
      command: r'C:\job.ps1',
      argSlots: [
        ArgSlot(
          id: 'pays',
          label: 'Pays',
          defaultIndex: 1,
          choices: [
            ArgChoice(label: 'France', value: '-France'),
            ArgChoice(label: 'US', value: '-US'),
          ],
        ),
        ArgSlot(
          id: 'mode',
          label: 'Mode',
          choices: [
            ArgChoice(label: 'Recompile', value: 'Recompile'),
            ArgChoice(label: 'Skip', value: 'skipRun'),
          ],
        ),
        ArgSlot(id: 'libre', allowCustom: true),
      ],
    );
    expect(ArgSlots.defaultExtra(button), '-US Recompile');
  });

  test('JSON round-trip conserve argSlots et stdinPresets', () {
    const original = LauncherButton(
      id: 'btn',
      title: 'Deploy',
      command: 'deploy.ps1',
      askArgs: true,
      argSlots: [
        ArgSlot(
          id: 'region',
          label: 'Région',
          allowCustom: true,
          defaultIndex: 0,
          choices: [ArgChoice(label: 'Canada', value: '-Canada')],
        ),
      ],
      stdinPresets: [
        StdinPreset(label: 'Oui', value: 'y'),
        StdinPreset(label: 'Non', value: 'n'),
      ],
    );
    final restored = LauncherButton.fromJson(original.toJson());
    expect(restored.askArgs, isTrue);
    expect(restored.argSlots, hasLength(1));
    expect(restored.argSlots.first.label, 'Région');
    expect(restored.argSlots.first.choices.single.value, '-Canada');
    expect(restored.stdinPresets.map((p) => p.value), ['y', 'n']);
  });

  test('anciens JSON sans créneaux restent valides', () {
    final button = LauncherButton.fromJson({
      'id': 'old',
      'title': 'Notepad',
      'command': 'notepad.exe',
    });
    expect(button.argSlots, isEmpty);
    expect(button.stdinPresets, isEmpty);
  });

  test('sanitize retire les options vides et garde un id', () {
    final saved = ButtonRules.sanitize(
      const LauncherButton(
        id: 'x',
        title: 'Job',
        command: 'job.ps1',
        argSlots: [
          ArgSlot(
            id: '',
            label: ' Pays ',
            choices: [
              ArgChoice(label: 'US', value: '-US'),
              ArgChoice(),
            ],
          ),
        ],
        stdinPresets: [
          StdinPreset(label: 'Oui', value: 'y'),
          StdinPreset(),
        ],
      ),
      existingId: 'x',
    );
    expect(saved.argSlots, hasLength(1));
    expect(saved.argSlots.first.id, isNotEmpty);
    expect(saved.argSlots.first.label, 'Pays');
    expect(saved.argSlots.first.choices, hasLength(1));
    expect(saved.stdinPresets, hasLength(1));
  });
}
