import 'package:flutter_test/flutter_test.dart';
import 'package:routine/l10n/app_strings.dart';
import 'package:routine/models/app_settings.dart';

void main() {
  test('la langue est conservée dans les réglages', () {
    final settings = const AppSettings(language: 'de');
    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.language, 'de');
    expect(AppSettings.fromJson({}).language, 'fr');
  });

  test('les textes suivent la langue choisie', () {
    expect(S('fr').navOptions, 'Options');
    expect(S('en').navOptions, 'Settings');
    expect(S('es').notes, 'Notas');
    expect(S('de').journal, 'Tagebuch');
    expect(S('it').today, 'Oggi');
    expect(S('??').cancel, 'Annuler');
    expect(
      S('en').dateLine(DateTime(2026, 11, 21)).toLowerCase(),
      contains('saturday'),
    );
  });
}
