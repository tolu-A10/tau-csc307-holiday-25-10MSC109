
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:offline_notes_manager/main.dart';

Future<void> scrollToSaveButton(WidgetTester tester) async {
  final currentScreen = find.byType(Scaffold).last;

  final scrollable = find.descendant(
    of: currentScreen,
    matching: find.byType(Scrollable),
  ).first;

  await tester.scrollUntilVisible(
    find.text('Save Item'),
    300,
    scrollable: scrollable,
  );

  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Notes App Home Screen Tests', () {
    testWidgets('Displays the notes dashboard',
            (WidgetTester tester) async {
          await tester.pumpWidget(const NotesApp());
          await tester.pumpAndSettle();

          expect(find.text('My Notes'), findsOneWidget);
          expect(find.text('Your workspace'), findsOneWidget);
          expect(find.text('Stay organised'), findsOneWidget);
          expect(find.text('Your items'), findsOneWidget);
          expect(find.text('Add Item'), findsOneWidget);
        });

    testWidgets('Displays empty notes message',
            (WidgetTester tester) async {
          await tester.pumpWidget(const NotesApp());
          await tester.pumpAndSettle();

          expect(find.text('Nothing here yet'), findsOneWidget);
        });
  });

  group('Note Creation Tests', () {
    testWidgets('Opens the new item screen',
            (WidgetTester tester) async {
          await tester.pumpWidget(const NotesApp());
          await tester.pumpAndSettle();

          await tester.tap(find.text('Add Item'));
          await tester.pumpAndSettle();

          expect(find.text('New Item'), findsOneWidget);
          expect(
            find.text('What would you like to save?'),
            findsOneWidget,
          );

          await scrollToSaveButton(tester);

          expect(find.text('Save Item'), findsOneWidget);
        });

    testWidgets('Validates empty note fields',
            (WidgetTester tester) async {
          await tester.pumpWidget(const NotesApp());
          await tester.pumpAndSettle();

          await tester.tap(find.text('Add Item'));
          await tester.pumpAndSettle();

          await scrollToSaveButton(tester);

          await tester.tap(find.text('Save Item'));
          await tester.pumpAndSettle();

          expect(
            find.text('Please enter a title'),
            findsOneWidget,
          );

          expect(
            find.text('Please enter some content'),
            findsOneWidget,
          );
        });

    testWidgets('Successfully creates a new note',
            (WidgetTester tester) async {
          await tester.pumpWidget(const NotesApp());
          await tester.pumpAndSettle();

          await tester.tap(find.text('Add Item'));
          await tester.pumpAndSettle();

          final fields = find.byType(TextFormField);

          await tester.enterText(fields.at(0), 'Shopping List');
          await tester.enterText(
            fields.at(1),
            'Buy groceries for the week',
          );

          await scrollToSaveButton(tester);

          await tester.tap(find.text('Save Item'));
          await tester.pumpAndSettle();

          expect(find.text('Shopping List'), findsOneWidget);
        });
  });

  group('Task Creation Tests', () {
    testWidgets('Successfully creates a task',
            (WidgetTester tester) async {
          await tester.pumpWidget(const NotesApp());
          await tester.pumpAndSettle();

          await tester.tap(find.text('Add Item'));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Task'));
          await tester.pumpAndSettle();

          final fields = find.byType(TextFormField);

          await tester.enterText(
            fields.at(0),
            'Complete Assignment',
          );

          await tester.enterText(
            fields.at(1),
            'Finish the Flutter coursework',
          );

          await scrollToSaveButton(tester);

          await tester.tap(find.text('Save Item'));
          await tester.pumpAndSettle();

          expect(
            find.text('Complete Assignment'),
            findsOneWidget,
          );
        });
  });
}
