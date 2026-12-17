import 'package:flutter_test/flutter_test.dart';
import 'package:routine/models/launcher_button.dart';
import 'package:routine/services/reveal_path.dart';
import 'package:routine/services/spawn_resolver.dart';

void main() {
  test('parse les arguments avec quotes', () {
    expect(ArgParser.parse('--verbose "un dossier"'), [
      '--verbose',
      'un dossier',
    ]);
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

  test('enlève les guillemets d’un chemin de raccourci', () {
    expect(RevealPath.unquote(r'"C:\Apps\outil.exe"'), r'C:\Apps\outil.exe');
    expect(RevealPath.looksLikePath(r'C:\Apps\outil.exe'), isTrue);
    expect(RevealPath.looksLikePath('python'), isFalse);
  });

  test('ouvre un document via l’association Windows', () {
    const button = LauncherButton(
      id: '3',
      title: 'Doc',
      command: r'C:\Notes\compte-rendu.pdf',
    );
    final spec = SpawnResolver.resolve(button, '');
    expect(spec.openAssociated, isTrue);
    expect(spec.fileName, 'explorer.exe');
    expect(spec.arguments, [r'C:\Notes\compte-rendu.pdf']);
  });

  test('ouvre une URL via start', () {
    const button = LauncherButton(
      id: '4',
      title: 'Web',
      command: 'https://example.com/app',
    );
    final spec = SpawnResolver.resolve(button, '');
    expect(spec.openAssociated, isTrue);
    expect(spec.arguments, contains('https://example.com/app'));
    expect(spec.arguments, isNot(contains('""')));
  });

  test('retire les quotes d’un exe avant de le lancer', () {
    const button = LauncherButton(
      id: '5',
      title: 'App',
      command: r'"C:\Program Files\App\tool.exe"',
    );
    final spec = SpawnResolver.resolve(button, '');
    expect(spec.openAssociated, isFalse);
    expect(spec.fileName, r'C:\Program Files\App\tool.exe');
  });
}
