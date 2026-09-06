import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/launcher_button.dart';
import 'package:routine/services/spawn_resolver.dart';

void main() {
  test('parse les arguments avec quotes', () {
    expect(ArgParser.parse('--verbose "un dossier"'), ['--verbose', 'un dossier']);
  });

  test('détecte un exécutable en mode auto', () {
    const button = LauncherButton(
      id: '1',
      title: 'Notepad',
      command: 'notepad.exe',
      mode: 'auto',
    );
    final spec = SpawnResolver.resolve(button, '');
    expect(spec.fileName, 'notepad.exe');
    expect(spec.arguments, isEmpty);
  });

  test('lance un script PowerShell via powershell.exe', () {
    const button = LauncherButton(
      id: '2',
      title: 'Script',
      command: r'C:\scripts\job.ps1',
      mode: 'auto',
    );
    final spec = SpawnResolver.resolve(button, 'alpha');
    expect(spec.fileName, 'powershell.exe');
    expect(spec.arguments, contains('-File'));
    expect(spec.arguments.last, 'alpha');
  });
}
