import 'package:flutter_test/flutter_test.dart';
import 'package:routine/services/app_version.dart';
import 'package:routine/services/github_release.dart';
import 'package:routine/services/updater_script.dart';

void main() {
  test('lit un tag semver GitHub', () {
    expect(AppVersion.tryParse('v1.3.0')?.toString(), '1.3.0');
    expect(AppVersion.tryParse('1.2.1+4')?.toString(), '1.2.1+4');
  });

  test('lit encore l’ancien nom de zip', () {
    expect(AppVersion.tryParse('Routine_1_2_1.zip')?.toString(), '1.2.1');
  });

  test('une release est plus récente sur X.Y.Z, pas sur +build', () {
    expect(
      const AppVersion(1, 3, 0).isNewerThan(const AppVersion(1, 2, 1)),
      isTrue,
    );
    expect(
      const AppVersion(1, 3, 0).isNewerThan(const AppVersion(1, 3, 0, 8)),
      isFalse,
    );
    expect(
      const AppVersion(1, 3, 1).isNewerThan(const AppVersion(1, 3, 0, 9)),
      isTrue,
    );
  });

  test('parse une release taguée v1.3.0', () {
    final release = parseGithubRelease({
      'tag_name': 'v1.3.0',
      'name': 'Routine 1.3.0',
      'html_url':
          'https://github.com/renaudcor/routine_flutter/releases/tag/v1.3.0',
      'body': 'Notes et mise à jour.',
      'assets': [
        {
          'name': 'Routine-1.3.0-windows.zip',
          'browser_download_url': 'https://github.com/renaudcor/routine_flutter/releases/download/v1.3.0/Routine-1.3.0-windows.zip',
        },
      ],
    });
    expect(release.version?.toString(), '1.3.0');
    expect(release.assetName, 'Routine-1.3.0-windows.zip');
    expect(release.assetUrl, contains('Routine-1.3.0-windows.zip'));
  });

  test('parse encore l’ancien tag jira_board via le nom', () {
    final release = parseGithubRelease({
      'tag_name': 'jira_board',
      'name': 'Routine 1.2.1',
      'html_url': 'https://github.com/renaudcor/routine_flutter/releases/tag/jira_board',
      'assets': [
        {
          'name': 'Routine_1_2_1.zip',
          'browser_download_url': 'https://github.com/renaudcor/routine_flutter/releases/download/jira_board/Routine_1_2_1.zip',
        },
      ],
    });
    expect(release.version?.toString(), '1.2.1');
  });

  test('le script Windows tue le PID puis copie sans bloquer sur find', () {
    final batch = windowsUpdateBatch(
      pid: 4242,
      sourceDir: r'C:\Temp\payload',
      destDir: r'C:\Apps\Routine',
      exePath: r'C:\Apps\Routine\routine.exe',
    );
    expect(batch, contains('taskkill /F /PID 4242 /T'));
    expect(batch, contains('robocopy'));
    expect(batch, contains('if errorlevel 8'));
    expect(batch, isNot(contains('find')));
    expect(batch.toLowerCase(), isNot(contains('xcopy')));
  });

  test('le lanceur VBS cache la fenêtre cmd', () {
    final vbs = windowsHiddenCmdLauncher(r'C:\Temp\routine-apply-update.cmd');
    expect(vbs, contains('Wscript.Shell'));
    expect(vbs, contains(', 0, False'));
  });
}
