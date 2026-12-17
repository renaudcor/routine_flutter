import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:routine/services/note_table.dart';
import 'package:routine/widgets/note_table_embed.dart';

void main() {
  testWidgets('on peut changer le titre d’une colonne et une cellule', (
    tester,
  ) async {
    NoteTableData? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              saved = await showDialog<NoteTableData>(
                context: context,
                builder: (context) => NoteTableEditorDialog(
                  initial: NoteTableData.empty(columns: 2, rows: 1),
                ),
              );
            },
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(4));

    await tester.enterText(fields.at(0), 'Nom');
    await tester.enterText(fields.at(1), 'Ville');
    await tester.enterText(fields.at(2), 'Ada');
    await tester.enterText(fields.at(3), 'Paris');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.headers, ['Nom', 'Ville']);
    expect(saved!.rows, [
      ['Ada', 'Paris'],
    ]);
  });

  testWidgets('espace et retour arrière restent dans la cellule', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: NoteTableEditorDialog(
          initial: NoteTableData(
            headers: ['A'],
            rows: [
              [''],
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final field = find.byType(TextField).first;
    await tester.tap(field);
    await tester.enterText(field, 'hello world');
    expect(find.text('hello world'), findsOneWidget);

    await tester.enterText(field, 'hello');
    expect(find.text('hello'), findsOneWidget);
    expect(find.text('hello world'), findsNothing);
  });

  testWidgets(
    'retour arrière en début de cellule ne touche pas la cellule précédente',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: NoteTableEditorDialog(
            initial: NoteTableData(
              headers: const ['Nom', 'Ville'],
              rows: const [
                ['Ada', 'Paris'],
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.tap(fields.at(1));
      await tester.pump();
      final ville = tester.state<EditableTextState>(
        find.descendant(of: fields.at(1), matching: find.byType(EditableText)),
      );
      ville.widget.controller!.selection = const TextSelection.collapsed(
        offset: 0,
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();

      expect(ville.widget.controller!.text, 'Ville');
      expect(
        tester
            .state<EditableTextState>(
              find.descendant(
                of: fields.at(0),
                matching: find.byType(EditableText),
              ),
            )
            .widget
            .controller!
            .text,
        'Nom',
      );
    },
  );
}
